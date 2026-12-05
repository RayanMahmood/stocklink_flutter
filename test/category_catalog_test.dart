import 'package:flutter_test/flutter_test.dart';
import 'package:stocklink/models/category_model.dart';
import 'package:stocklink/models/product.dart';

void main() {
  group('CategoryRepository Tests', () {
    test('Verify exactly 40 main product categories', () {
      expect(CategoryRepository.categories.length, equals(40));
      expect(CategoryRepository.totalCategories, equals(40));
    });

    test('Verify total subcategories count is 601', () {
      expect(CategoryRepository.totalSubcategories, equals(601));
    });

    test('Verify category IDs, names, and subcategory IDs are unique', () {
      final categoryIds = <String>{};
      final categoryNames = <String>{};
      final subcategoryIds = <String>{};

      for (final category in CategoryRepository.categories) {
        expect(categoryIds.add(category.id), isTrue,
            reason: 'Duplicate category ID: ${category.id}');
        expect(categoryNames.add(category.name.toLowerCase()), isTrue,
            reason: 'Duplicate category Name: ${category.name}');

        for (final sub in category.subcategories) {
          expect(subcategoryIds.add(sub.id), isTrue,
              reason: 'Duplicate subcategory ID: ${sub.id}');
          expect(sub.categoryId, equals(category.id));
          expect(sub.categoryName, equals(category.name));
        }
      }

      expect(categoryIds.length, equals(40));
      expect(subcategoryIds.length, equals(601));
    });

    test('Verify every main category has subcategories', () {
      for (final category in CategoryRepository.categories) {
        expect(category.id.isNotEmpty, isTrue,
            reason: 'Category ${category.name} missing ID');
        expect(category.name.isNotEmpty, isTrue);
        expect(category.subcategories.isNotEmpty, isTrue,
            reason: 'Category ${category.name} has no subcategories');

        for (final sub in category.subcategories) {
          expect(sub.id.isNotEmpty, isTrue);
          expect(sub.name.isNotEmpty, isTrue);
          expect(sub.categoryId, equals(category.id));
          expect(sub.categoryName, equals(category.name));
        }
      }
    });

    test('Lookup category by ID and Name', () {
      final consumerCat = CategoryRepository.getCategoryById('cat_01');
      expect(consumerCat, isNotNull);
      expect(consumerCat!.name, equals('Consumer Electronics'));

      final computersCat =
          CategoryRepository.getCategoryByName('Computers & Laptops');
      expect(computersCat, isNotNull);
      expect(computersCat!.id, equals('cat_02'));
    });

    test('Lookup subcategories for category', () {
      final subs = CategoryRepository.getSubcategoriesForCategory(
          'Consumer Electronics');
      expect(subs.length, equals(9));
      expect(
          subs.first.name, equals('Televisions (LED, OLED, QLED, Smart TV)'));
    });
  });

  group('Product Category Serialization Tests', () {
    test('Product toMap and fromMap preserve category details', () {
      const product = Product(
        id: 'p_101',
        title: 'NVidia RTX 4080 GPU',
        supplierName: 'National Hardware',
        price: 320000.0,
        stockCount: 50,
        categoryId: 'cat_16',
        categoryName: 'Computer Hardware & Internal Components',
        subcategoryId: 'sub_16_03',
        subcategoryName: 'Graphics Cards (GPU)',
        brand: 'NVidia',
        modelNumber: 'RTX 4080 Super',
        description: 'Commercial GPU',
        isAvailable: true,
      );

      final map = product.toMap();
      expect(map['categoryName'],
          equals('Computer Hardware & Internal Components'));
      expect(map['subcategoryId'], equals('sub_16_03'));
      expect(map['subcategoryName'], equals('Graphics Cards (GPU)'));
      expect(map['brand'], equals('NVidia'));
      expect(map['isAvailable'], isTrue);

      final deserialized = Product.fromMap('p_101', map);
      expect(deserialized.id, equals('p_101'));
      expect(deserialized.title, equals('NVidia RTX 4080 GPU'));
      expect(deserialized.categoryName,
          equals('Computer Hardware & Internal Components'));
      expect(deserialized.subcategoryId, equals('sub_16_03'));
      expect(deserialized.subcategoryName, equals('Graphics Cards (GPU)'));
      expect(deserialized.brand, equals('NVidia'));
      expect(deserialized.modelNumber, equals('RTX 4080 Super'));
      expect(deserialized.isAvailable, isTrue);
    });

    test('Backward compatibility for legacy product maps', () {
      final legacyMap = {
        'name': 'Legacy Speaker',
        'sellerName': 'Old Supplier',
        'price': 1500,
        'stock': 10,
        'category': 'Consumer Electronics',
        'description': 'Old stock item',
        'isActive': true,
      };

      final product = Product.fromMap('legacy_01', legacyMap);
      expect(product.title, equals('Legacy Speaker'));
      expect(product.categoryName, equals('Consumer Electronics'));
      expect(product.isAvailable, isTrue);
      expect(product.supplierName, equals('Old Supplier'));
    });
  });
}
