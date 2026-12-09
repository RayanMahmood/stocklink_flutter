import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/delivery_location.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/app_user.dart';
import '../models/cart_item.dart';
import '../models/market_order.dart';

class OrderService {
  OrderService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;
  final _uuid = const Uuid();

  Future<List<AppUser>> getEligibleTransporters(MarketOrder order) async {
    if (order.sellerId.isEmpty) return [];
    final seller = await _db.collection('users').doc(order.sellerId).get();
    final pickup = (seller.data()?['city'] as String? ?? '').trim().toLowerCase();
    final destination = order.deliveryCity.trim().toLowerCase();
    final cities = {pickup, destination}..remove('');
    final snapshot = await _db
        .collection('users')
        .where('role', isEqualTo: 'transporter')
        .where('approvalStatus', isEqualTo: 'approved')
        .get();

    final transporters = snapshot.docs
        .map((doc) => AppUser.fromMap(doc.id, doc.data()))
        .where((u) => cities.contains(u.city.trim().toLowerCase()))
        .toList();

    return [
      ...transporters.where((driver) => driver.city.trim().toLowerCase() == pickup),
      ...transporters.where((driver) => driver.city.trim().toLowerCase() != pickup),
    ];
  }

  /// Assign a transporter to an order with city matching validation.
  Future<void> assignTransporterToOrder({
    required String orderId,
    required AppUser transporter,
  }) async {
    final sellerUid = FirebaseAuth.instance.currentUser?.uid;
    if (sellerUid == null) throw StateError('Sign in to assign a transporter.');
    final orderRef = _db.collection('orders').doc(orderId);
    final driverRef = _db.collection('users').doc(transporter.uid);
    await _db.runTransaction((transaction) async {
      final orderDoc = await transaction.get(orderRef);
      final order = orderDoc.data();
      if (order == null || order['sellerId'] != sellerUid ||
          order['fulfillment'] != 'delivery') {
        throw StateError('This order is unavailable for transporter assignment.');
      }
      if (order['status'] == 'dispatched' && order['transporterId'] == transporter.uid) return;
      if (order['status'] != 'confirmed' ||
          (order['transporterId'] as String? ?? '').isNotEmpty) {
        throw StateError('Only confirmed, unassigned deliveries can be assigned.');
      }

      final driverDoc = await transaction.get(driverRef);
      final sellerDoc = await transaction.get(_db.collection('users').doc(sellerUid));
      final seller = sellerDoc.data();
      final pickupCity = (seller?['city'] as String? ?? '').trim();
      final profile = driverDoc.data();
      final orderCity = (order['deliveryCity'] as String? ?? '').trim().toLowerCase();
      final driverCity = (profile?['city'] as String? ?? '').trim();
      final normalizedDriverCity = driverCity.toLowerCase();
      if (profile?['role'] != 'transporter' ||
          profile?['approvalStatus'] != 'approved' ||
          orderCity.isEmpty ||
          driverCity.isEmpty ||
          (orderCity != normalizedDriverCity &&
              pickupCity.toLowerCase() != normalizedDriverCity)) {
        throw StateError(
          'Select an approved transporter from the pickup or delivery city.',
        );
      }

      transaction.update(orderRef, {
        'pickupCity': pickupCity,
        'pickupAddress': (seller?['address'] as String? ?? '').trim(),
        'transporterId': transporter.uid,
        'transporterName': profile?['displayName'] as String? ?? transporter.displayName,
        'transporterCity': driverCity,
        'assignedAt': FieldValue.serverTimestamp(),
        'status': 'dispatched',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Future<AppUser?> autoAssignTransporter(MarketOrder order) async {
    final eligible = await getEligibleTransporters(order);
    if (eligible.isEmpty) return null;

    final transporter = eligible.first;
    await assignTransporterToOrder(
      orderId: order.id,
      transporter: transporter,
    );
    return transporter;
  }

  /// Create an order for a list of items from a single seller with robust error logging.
  Future<String> createOrder({
    AppUser? buyer,
    String? buyerId,
    required String sellerId,
    String sellerName = 'Seller',
    required List<CartItem> items,
    required String fulfillment,
    required double deliveryCharge,
    String deliveryAddress = '',
    String deliveryCity = 'Islamabad',
    double? deliveryLatitude,
    double? deliveryLongitude,
  }) async {
    if (items.isEmpty) throw StateError('Your cart is empty.');
    for (final item in items) {
      if (item.quantity < item.product.minimumQuantity) {
        throw StateError(
          '${item.product.name} minimum quantity is ${item.product.minimumQuantity}.',
        );
      }
      if (item.quantity > item.product.stock) {
        throw StateError('Not enough stock for ${item.product.name}. Available: ${item.product.stock}');
      }
    }

    try {
      final authUser = FirebaseAuth.instance.currentUser;
      if (authUser == null) {
        throw Exception('Please sign in before placing an order.');
      }

      final effectiveBuyerId = authUser.uid;
      final effectiveBuyerName =
          buyer?.displayName ?? authUser.displayName ?? 'Buyer';
      final effectiveBuyerPhone = buyer?.phone ?? '';
      final effectiveBuyerBusiness = buyer?.businessName ?? '';

      final savedAddress = buyer?.address.trim() ?? '';
      final matchesProfile = savedAddress.isNotEmpty &&
          deliveryAddress.trim().toLowerCase() == savedAddress.toLowerCase() &&
          deliveryCity.trim().toLowerCase() == buyer!.city.trim().toLowerCase();
      final point = fulfillment == 'delivery'
          ? deliveryPoint(deliveryLatitude, deliveryLongitude) ??
              (matchesProfile ? deliveryPoint(buyer.latitude, buyer.longitude) : null)
          : null;

      final orderId = _uuid.v4();
      final itemsSubtotal =
          items.fold<double>(0, (totalSum, item) => totalSum + item.subtotal);
      final total = itemsSubtotal + deliveryCharge;

      // 1. Create order document in Firestore
      final orderRef = _db.collection('orders').doc(orderId);
      await orderRef.set({
        'buyerId': effectiveBuyerId,
        'buyerName': effectiveBuyerName,
        'buyerPhone': effectiveBuyerPhone,
        'buyerBusinessName': effectiveBuyerBusiness,
        'sellerId': sellerId,
        'sellerName': sellerName.isNotEmpty ? sellerName : 'Seller',
        'items': items
            .map((item) => {
                  'productId': item.product.id,
                  'name': item.product.name,
                  'unitPrice': item.product.price,
                  'quantity': item.quantity,
                  'subtotal': item.subtotal,
                  'unit': item.product.unit,
                })
            .toList(),
        'subtotal': itemsSubtotal,
        'deliveryCharge': deliveryCharge,
        'total': total,
        'fulfillment': fulfillment,
        'transporterId': '',
        'deliveryAddress': deliveryAddress.trim(),
        'deliveryCity':
            deliveryCity.trim().isEmpty ? 'Islamabad' : deliveryCity.trim(),
        'deliveryLatitude': point?.latitude ?? 0.0,
        'deliveryLongitude': point?.longitude ?? 0.0,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // 2. Reduce product stock in database safely
      for (final item in items) {
        try {
          final productRef = _db.collection('products').doc(item.product.id);
          final newStock = (item.product.stock - item.quantity).clamp(0, 999999);
          await productRef.update({
            'stock': newStock,
            'stockCount': newStock,
            'lastOrderId': orderId,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        } catch (e) {
          debugPrint('Stock update notice for item ${item.product.id}: $e');
        }
      }

      return orderId;
    } on FirebaseException catch (e, stackTrace) {
      debugPrint('FIREBASE ERROR CODE: ${e.code}');
      debugPrint('FIREBASE ERROR MESSAGE: ${e.message}');
      debugPrint('FIREBASE ERROR STACK: $stackTrace');
      throw Exception('Firebase [${e.code}]: ${e.message ?? e.toString()}');
    } catch (e, stackTrace) {
      String errCode = '';
      String errMsg = '';
      try {
        errCode = (e as dynamic).code?.toString() ?? '';
        errMsg = (e as dynamic).message?.toString() ?? '';
      } catch (_) {}

      debugPrint('ORDER PLACEMENT ERROR TYPE: ${e.runtimeType}');
      debugPrint('ORDER PLACEMENT ERROR CODE: $errCode');
      debugPrint('ORDER PLACEMENT ERROR MESSAGE: $errMsg');
      debugPrint('ORDER PLACEMENT ERROR RAW: $e');
      debugPrint('ORDER PLACEMENT STACK: $stackTrace');
      rethrow;
    }
  }

  /// Create orders for cart items, grouping by seller automatically if multi-seller.
  Future<List<String>> createOrdersForCart({
    required AppUser buyer,
    required List<CartItem> items,
    required String fulfillment,
    required double deliveryChargePerOrder,
    String deliveryAddress = '',
    String deliveryCity = 'Islamabad',
    double? deliveryLatitude,
    double? deliveryLongitude,
  }) async {
    if (items.isEmpty) throw StateError('Your cart is empty.');

    // Group items by sellerId
    final sellerMap = <String, List<CartItem>>{};
    final sellerNameMap = <String, String>{};

    for (final item in items) {
      final sId = item.product.sellerId;
      sellerMap.putIfAbsent(sId, () => []).add(item);
      sellerNameMap[sId] = item.product.sellerName;
    }

    final createdOrderIds = <String>[];

    for (final entry in sellerMap.entries) {
      final sellerId = entry.key;
      final sellerItems = entry.value;
      final sellerName = sellerNameMap[sellerId] ?? 'Seller';

      final orderId = await createOrder(
        buyer: buyer,
        sellerId: sellerId,
        sellerName: sellerName,
        items: sellerItems,
        fulfillment: fulfillment,
        deliveryCharge:
            fulfillment == 'delivery' ? deliveryChargePerOrder : 0.0,
        deliveryAddress: deliveryAddress,
        deliveryCity: deliveryCity,
        deliveryLatitude: deliveryLatitude,
        deliveryLongitude: deliveryLongitude,
      );
      createdOrderIds.add(orderId);
    }

    return createdOrderIds;
  }

  /// Watch orders relevant to a specific user based on their role.
  Stream<List<MarketOrder>> watchOrdersForUser(AppUser user) {
    Query<Map<String, dynamic>> query = _db.collection('orders');

    if (user.role == 'admin') {
      // Admin sees all orders
    } else if (user.role == 'transporter') {
      query = query.where('transporterId', isEqualTo: user.uid);
    } else if (user.role == 'company' || user.role == 'wholesaler') {
      // Sellers see orders where sellerId is their UID
      query = query.where('sellerId', isEqualTo: user.uid);
    } else {
      // Shopkeepers / buyers see orders where buyerId is their UID
      query = query.where('buyerId', isEqualTo: user.uid);
    }

    return query.snapshots().map((snapshot) {
      final orders = snapshot.docs
          .map((doc) => MarketOrder.fromMap(doc.id, doc.data()))
          .toList();
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return orders;
    });
  }

  Stream<MarketOrder?> watchOrder(String orderId) =>
      _db.collection('orders').doc(orderId).snapshots().map((snapshot) {
        final data = snapshot.data();
        return data == null ? null : MarketOrder.fromMap(snapshot.id, data);
      });

  /// Watch purchase orders specifically for wholesaler/company when buying from others.
  Stream<List<MarketOrder>> watchPurchaseOrders(String buyerId) {
    return _db
        .collection('orders')
        .where('buyerId', isEqualTo: buyerId)
        .snapshots()
        .map((snapshot) {
      final orders = snapshot.docs
          .map((doc) => MarketOrder.fromMap(doc.id, doc.data()))
          .toList();
      orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return orders;
    });
  }

  /// Delete/remove an order permanently from Firestore.
  Future<void> deleteOrder(String orderId) async {
    final docRef = _db.collection('orders').doc(orderId);
    await docRef.delete();
  }

  Future<void> completeTransporterDelivery(String orderId, String uid) async {
    final ref = _db.collection('orders').doc(orderId);
    await _db.runTransaction((tx) async {
      final data = (await tx.get(ref)).data();
      if (data == null || data['fulfillment'] != 'delivery' ||
          data['transporterId'] != uid || uid.isEmpty) {
        throw StateError('This delivery is no longer assigned to you.');
      }
      if (data['status'] == 'delivered') return;
      if (data['status'] != 'dispatched') {
        throw StateError('Only dispatched orders can be completed.');
      }
      tx.update(ref, {
        'status': 'delivered',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Update the status of an order using an atomic transaction.
  Future<void> updateOrderStatus(
    String orderId,
    String newStatus, {
    String? transporterId,
    String? expectedStatus,
  }) async {
    final docRef = _db.collection('orders').doc(orderId);

    await _db.runTransaction((transaction) async {
      // 1. READ PHASE (Strictly all reads before writes)
      final doc = await transaction.get(docRef);
      if (!doc.exists) {
        throw Exception('Order $orderId not found.');
      }

      final data = doc.data()!;
      final currentStatus = data['status'] as String? ?? 'pending';
      if (expectedStatus != null && currentStatus != expectedStatus) {
        throw StateError('The order changed. Open its current details and try again.');
      }

      final isRestorationStatus = (newStatus == 'cancelled' || newStatus == 'rejected') &&
          currentStatus != 'cancelled' &&
          currentStatus != 'rejected';

      final items = (data['items'] as List<dynamic>? ?? [])
          .whereType<Map<String, dynamic>>()
          .toList();

      final productDataMap = <String, Map<String, dynamic>>{};

      if (isRestorationStatus) {
        for (final item in items) {
          final productId = item['productId'] as String?;
          if (productId != null && productId.isNotEmpty) {
            final productRef = _db.collection('products').doc(productId);
            final productDoc = await transaction.get(productRef);
            if (productDoc.exists) {
              productDataMap[productId] = productDoc.data()!;
            }
          }
        }
      }

      // 2. WRITE PHASE (Strictly after all reads)
      final updateData = <String, dynamic>{
        'status': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (transporterId != null && transporterId.isNotEmpty) {
        updateData['transporterId'] = transporterId;
      }

      transaction.update(docRef, updateData);

      if (isRestorationStatus) {
        for (final item in items) {
          final productId = item['productId'] as String?;
          final quantity = (item['quantity'] as num? ?? 0).toInt();

          if (productId != null && productId.isNotEmpty && quantity > 0) {
            if (productDataMap.containsKey(productId)) {
              final productRef = _db.collection('products').doc(productId);
              final pData = productDataMap[productId]!;
              final currentStock = (pData['stockCount'] as num? ?? pData['stock'] as num? ?? 0).toInt();
              final restoredStock = currentStock + quantity;

              transaction.update(productRef, {
                'stock': restoredStock,
                'stockCount': restoredStock,
                'updatedAt': FieldValue.serverTimestamp(),
              });

              final logRef = productRef.collection('inventory_logs').doc();
              transaction.set(logRef, {
                'productId': productId,
                'orderId': orderId,
                'previousStock': currentStock,
                'newStock': restoredStock,
                'change': quantity,
                'type': newStatus == 'cancelled' ? 'ORDER_CANCELLED' : 'ORDER_REJECTED',
                'createdAt': FieldValue.serverTimestamp(),
              });
            }
          }
        }
      }
    });
  }
}
