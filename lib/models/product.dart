class Product {
  final String id;
  final String title;
  final String supplierName;
  final double price;
  final int stockCount;
  final String category; // Legacy / Display fallback category name
  final String categoryId;
  final String categoryName;
  final String subcategoryId;
  final String subcategoryName;
  final String brand;
  final String modelNumber;
  final bool isAvailable;
  final String emoji;
  final String imageUrl;
  final String description;
  final String sellerId;
  final String sellerRole;
  final String sellerLogoUrl;
  final int minimumQuantity;
  final String unit;
  final String lastOrderId;

  // Compatibility getters for existing codebase
  String get name => title;
  int get stock => stockCount;
  String get sellerName => supplierName;

  const Product({
    required this.id,
    String? title,
    String? name,
    String? supplierName,
    String? sellerName,
    required this.price,
    int? stockCount,
    int? stock,
    String? category,
    String? categoryId,
    String? categoryName,
    String? subcategoryId,
    String? subcategoryName,
    String? brand,
    String? modelNumber,
    bool? isAvailable,
    String? emoji,
    String? imageUrl,
    required this.description,
    this.sellerId = 'supplier_default',
    this.sellerRole = 'wholesaler',
    this.sellerLogoUrl = '',
    this.minimumQuantity = 1,
    this.unit = 'piece',
    this.lastOrderId = '',
  })  : title = title ?? name ?? '',
        supplierName = supplierName ?? sellerName ?? 'Supplier',
        stockCount = stockCount ?? stock ?? 0,
        categoryId = categoryId ?? '',
        categoryName = categoryName ?? category ?? 'Consumer Electronics',
        subcategoryId = subcategoryId ?? '',
        subcategoryName = subcategoryName ?? '',
        brand = brand ?? '',
        modelNumber = modelNumber ?? '',
        isAvailable = isAvailable ?? true,
        category = categoryName ?? category ?? 'Consumer Electronics',
        emoji = emoji ?? '📦',
        imageUrl = imageUrl ?? '';

  factory Product.fromMap(String id, Map<String, dynamic> map) {
    final catName = map['categoryName'] as String? ??
        map['category'] as String? ??
        'Consumer Electronics';

    return Product(
      id: id,
      title: map['title'] as String? ?? map['name'] as String? ?? '',
      supplierName:
          map['supplierName'] as String? ?? map['sellerName'] as String? ?? '',
      price: (map['price'] as num? ?? 0).toDouble(),
      stockCount:
          (map['stockCount'] as num? ?? map['stock'] as num? ?? 0).toInt(),
      category: catName,
      categoryId: map['categoryId'] as String? ?? '',
      categoryName: catName,
      subcategoryId: map['subcategoryId'] as String? ?? '',
      subcategoryName: map['subcategoryName'] as String? ?? '',
      brand: map['brand'] as String? ?? '',
      modelNumber: map['modelNumber'] as String? ?? '',
      isAvailable: map['isAvailable'] as bool? ??
          map['isActive'] as bool? ??
          map['available'] as bool? ??
          true,
      emoji: map['emoji'] as String? ?? '📦',
      imageUrl: map['imageUrl'] as String? ?? '',
      description: map['description'] as String? ?? '',
      sellerId: map['sellerId'] as String? ?? 'supplier_default',
      sellerRole: map['sellerRole'] as String? ?? 'wholesaler',
      sellerLogoUrl: map['sellerLogoUrl'] as String? ?? '',
      minimumQuantity: (map['minimumQuantity'] as num? ?? 1).toInt(),
      unit: map['unit'] as String? ?? 'piece',
      lastOrderId: map['lastOrderId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'supplierName': supplierName,
        'price': price,
        'stockCount': stockCount,
        'category': categoryName,
        'categoryId': categoryId,
        'categoryName': categoryName,
        'subcategoryId': subcategoryId,
        'subcategoryName': subcategoryName,
        'brand': brand,
        'modelNumber': modelNumber,
        'isAvailable': isAvailable,
        'emoji': emoji,
        'imageUrl': imageUrl,
        'description': description,
        'name': title,
        'stock': stockCount,
        'sellerName': supplierName,
        'sellerId': sellerId,
        'sellerRole': sellerRole,
        'sellerLogoUrl': sellerLogoUrl,
        'minimumQuantity': minimumQuantity,
        'unit': unit,
        'lastOrderId': lastOrderId,
        'isActive': isAvailable,
      };
}
