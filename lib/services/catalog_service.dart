import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../core/app_constants.dart';
import '../models/product.dart';
import 'cloudinary_service.dart';

class CatalogService {
  CatalogService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    FirebaseStorage? storage,
    ImagePicker? imagePicker,
    CloudinaryService? cloudinary,
  })  : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _storage = storage ?? FirebaseStorage.instance,
        _imagePicker = imagePicker ?? ImagePicker(),
        _cloudinary = cloudinary ?? CloudinaryService.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;
  final FirebaseStorage _storage;
  final ImagePicker _imagePicker;
  final CloudinaryService _cloudinary;

  // Get all active products across the marketplace.
  Stream<List<Product>> watchProducts() {
    return _db
        .collection('products')
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Product.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Future<Product?> loadActiveProduct(String productId) async {
    final snapshot = await _db.collection('products').doc(productId).get();
    final data = snapshot.data();
    if (data == null || data['isActive'] != true) return null;
    return Product.fromMap(snapshot.id, data);
  }

  // Watch products published by a specific seller (company or wholesaler).
  Stream<List<Product>> watchSellerProducts(String sellerId) {
    return _db
        .collection('products')
        .where('sellerId', isEqualTo: sellerId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Product.fromMap(doc.id, doc.data()))
              .where((p) => p.stock >= 0)
              .toList(),
        );
  }

  // Open the device gallery and select a product image.
  Future<XFile?> pickProductImage() async {
    return _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
  }

  // Upload the selected image to Cloudinary (Primary) or Firebase Storage (Fallback).
  Future<String> uploadProductImage(XFile image) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please sign in before uploading an image.');
    }

    final profile = await _db.collection('users').doc(user.uid).get();
    final role = profile.data()?['role'];
    final approvalStatus = profile.data()?['approvalStatus'];

    if (!profile.exists ||
        (role != 'company' && role != 'wholesaler' && role != 'admin') ||
        (role != 'admin' && approvalStatus != 'approved')) {
      throw Exception(
        'Only approved seller accounts can upload product images.',
      );
    }

    final Uint8List imageBytes = await image.readAsBytes();

    if (imageBytes.isEmpty) {
      throw Exception('The selected image is empty.');
    }

    // Try Cloudinary if set as primary
    if (AppConstants.useCloudinaryAsPrimary && _cloudinary.isConfigured) {
      try {
        final cloudinaryResponse = await _cloudinary.uploadXFile(
          image,
          folder: '${AppConstants.cloudinaryFolder}/products/${user.uid}',
        );
        if (cloudinaryResponse.isSuccess &&
            cloudinaryResponse.downloadUrl.isNotEmpty) {
          debugPrint(
              'Successfully uploaded product image to Cloudinary: ${cloudinaryResponse.downloadUrl}');
          return cloudinaryResponse.downloadUrl;
        } else {
          debugPrint(
              'Cloudinary upload warning: ${cloudinaryResponse.errorMessage}. Falling back to Firebase Storage.');
        }
      } catch (e) {
        debugPrint(
            'Cloudinary exception: $e. Falling back to Firebase Storage.');
      }
    }

    // Fallback to Firebase Storage
    final extension = image.name.contains('.')
        ? image.name.split('.').last.toLowerCase()
        : 'jpg';

    final contentType = switch (extension) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      'gif' => 'image/gif',
      _ => 'image/jpeg',
    };

    final fileName = '${DateTime.now().millisecondsSinceEpoch}.$extension';

    final storageRef =
        _storage.ref().child('product_images/${user.uid}/$fileName');

    await storageRef.putData(
      imageBytes,
      SettableMetadata(contentType: contentType),
    );

    return storageRef.getDownloadURL();
  }

  // Create a product in Firestore with secure image upload handling.
  Future<String> createProduct(
    Product product, {
    XFile? image,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please sign in before adding a product.');
    }

    final profile = await _db.collection('users').doc(user.uid).get();
    final role = profile.data()?['role'] as String? ?? '';
    final approvalStatus = profile.data()?['approvalStatus'] as String? ?? '';
    final companyLogoUrl = profile.data()?['companyLogoUrl'] as String? ?? '';

    if (!profile.exists ||
        (role != 'company' && role != 'wholesaler' && role != 'admin') ||
        (role != 'admin' && approvalStatus != 'approved')) {
      throw Exception(
        'Only approved seller accounts can add products.',
      );
    }

    if (product.name.trim().isEmpty) {
      throw ArgumentError('Product name is required.');
    }

    if (!product.price.isFinite ||
        product.price < 0 ||
        product.stock < 0 ||
        product.minimumQuantity < 1) {
      throw ArgumentError('Please enter valid product values.');
    }

    String imageUrl =
        product.imageUrl.isNotEmpty ? product.imageUrl : product.emoji;

    if (image != null) {
      try {
        imageUrl = await uploadProductImage(image);
      } catch (e) {
        debugPrint(
            'Firebase Storage notice: Could not upload remote image ($e). Defaulting to category icon.');
        imageUrl = product.emoji;
      }
    }

    final productData = {
      ...product.toMap(),
      'imageUrl': imageUrl,
      'sellerId': user.uid,
      'sellerName': product.supplierName.isNotEmpty
          ? product.supplierName
          : (profile.data()?['businessName'] as String? ?? 'Seller'),
      'sellerRole': role,
      'sellerLogoUrl': companyLogoUrl,
      'isActive': product.isAvailable,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    final docRef = await _db.collection('products').add(productData);

    return docRef.id;
  }

  // Update an existing product in Firestore.
  Future<void> updateProduct(
    Product product, {
    XFile? image,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please sign in first.');
    }

    final profile = await _db.collection('users').doc(user.uid).get();
    final companyLogoUrl = profile.data()?['companyLogoUrl'] as String? ?? '';

    String imageUrl = product.imageUrl;
    if (image != null) {
      try {
        imageUrl = await uploadProductImage(image);
      } catch (e) {
        debugPrint(
            'Firebase Storage notice: Could not upload remote image ($e). Keeping current image.');
      }
    }

    await _db.collection('products').doc(product.id).update({
      'name': product.name,
      'title': product.title,
      'category': product.categoryName,
      'categoryId': product.categoryId,
      'categoryName': product.categoryName,
      'subcategoryId': product.subcategoryId,
      'subcategoryName': product.subcategoryName,
      'brand': product.brand,
      'modelNumber': product.modelNumber,
      'description': product.description,
      'price': product.price,
      'stock': product.stock,
      'stockCount': product.stockCount,
      'minimumQuantity': product.minimumQuantity,
      'unit': product.unit,
      'isAvailable': product.isAvailable,
      'isActive': product.isAvailable,
      'imageUrl': imageUrl,
      'sellerLogoUrl': companyLogoUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Delete product permanently from Firestore.
  Future<void> deleteProduct(String productId) async {
    await _db.collection('products').doc(productId).delete();
  }

  // Update the stock of an existing product.
  Future<void> updateStock(String productId, int stock) async {
    if (stock < 0) {
      throw ArgumentError('Stock cannot be negative.');
    }

    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Please sign in first.');
    }

    await _db.collection('products').doc(productId).update({
      'stock': stock,
      'stockCount': stock,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
