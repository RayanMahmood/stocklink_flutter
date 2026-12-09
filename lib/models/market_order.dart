class MarketOrder {
  const MarketOrder({
    required this.id,
    required this.buyerId,
    required this.sellerId,
    required this.status,
    required this.total,
    required this.createdAt,
    required this.items,
    this.fulfillment = 'pickup',
    this.pickupAddress = '',
    this.pickupCity = '',
    this.deliveryAddress = '',
    this.deliveryCity = 'Islamabad',
    this.deliveryLatitude = 0.0,
    this.deliveryLongitude = 0.0,
    this.subtotal = 0.0,
    this.deliveryCharge = 0.0,
    this.buyerName = '',
    this.buyerPhone = '',
    this.buyerBusinessName = '',
    this.sellerName = '',
    this.transporterId = '',
    this.transporterName = '',
    this.transporterCity = '',
    this.assignedAt,
    this.updatedAt,
  });

  final String id;
  final String buyerId;
  final String sellerId;
  final String status;
  final double total;
  final DateTime createdAt;
  final List<Map<String, dynamic>> items;
  final String fulfillment;
  final String pickupAddress;
  final String pickupCity;
  final String deliveryAddress;
  final String deliveryCity;
  final double deliveryLatitude;
  final double deliveryLongitude;
  final double subtotal;
  final double deliveryCharge;
  final String buyerName;
  final String buyerPhone;
  final String buyerBusinessName;
  final String sellerName;
  final String transporterId;
  final String transporterName;
  final String transporterCity;
  final DateTime? assignedAt;
  final DateTime? updatedAt;

  bool get isPending => status == 'pending';
  bool get isConfirmed => status == 'confirmed';
  bool get isDispatched => status == 'dispatched';
  bool get isDelivered => status == 'delivered';
  bool get isCancelled => status == 'cancelled';

  factory MarketOrder.fromMap(String id, Map<String, dynamic> map) =>
      MarketOrder(
        id: id,
        buyerId: map['buyerId'] as String? ?? '',
        sellerId: map['sellerId'] as String? ?? '',
        status: map['status'] as String? ?? 'pending',
        total: (map['total'] as num? ?? 0).toDouble(),
        subtotal: (map['subtotal'] as num? ?? 0).toDouble(),
        deliveryCharge: (map['deliveryCharge'] as num? ?? 0).toDouble(),
        createdAt: (map['createdAt'] as dynamic)?.toDate() ?? DateTime.now(),
        updatedAt: (map['updatedAt'] as dynamic)?.toDate(),
        assignedAt: (map['assignedAt'] as dynamic)?.toDate(),
        items: (map['items'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .toList(),
        fulfillment: map['fulfillment'] as String? ?? 'pickup',
        pickupAddress: map['pickupAddress'] as String? ?? '',
        pickupCity: map['pickupCity'] as String? ?? '',
        deliveryAddress: map['deliveryAddress'] as String? ?? '',
        deliveryCity: map['deliveryCity'] as String? ?? 'Islamabad',
        deliveryLatitude: (map['deliveryLatitude'] as num? ??
                map['deliveryLat'] as num? ??
                map['latitude'] as num? ??
                0.0)
            .toDouble(),
        deliveryLongitude: (map['deliveryLongitude'] as num? ??
                map['deliveryLng'] as num? ??
                map['longitude'] as num? ??
                0.0)
            .toDouble(),
        buyerName: map['buyerName'] as String? ?? '',
        buyerPhone: map['buyerPhone'] as String? ?? '',
        buyerBusinessName: map['buyerBusinessName'] as String? ?? '',
        sellerName: map['sellerName'] as String? ?? '',
        transporterId: map['transporterId'] as String? ?? '',
        transporterName: map['transporterName'] as String? ?? '',
        transporterCity: map['transporterCity'] as String? ?? '',
      );

  Map<String, dynamic> toMap() => {
        'buyerId': buyerId,
        'sellerId': sellerId,
        'status': status,
        'subtotal': subtotal,
        'deliveryCharge': deliveryCharge,
        'total': total,
        'fulfillment': fulfillment,
        'pickupAddress': pickupAddress,
        'pickupCity': pickupCity,
        'deliveryAddress': deliveryAddress,
        'deliveryCity': deliveryCity,
        'deliveryLatitude': deliveryLatitude,
        'deliveryLongitude': deliveryLongitude,
        'items': items,
        'buyerName': buyerName,
        'buyerPhone': buyerPhone,
        'buyerBusinessName': buyerBusinessName,
        'sellerName': sellerName,
        'transporterId': transporterId,
        'transporterName': transporterName,
        'transporterCity': transporterCity,
        'assignedAt': assignedAt,
        'createdAt': createdAt,
        'updatedAt': updatedAt,
      };
}
