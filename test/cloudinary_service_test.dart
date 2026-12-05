import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:stocklink/core/app_constants.dart';
import 'package:stocklink/services/cloudinary_service.dart';

void main() {
  group('CloudinaryService Tests', () {
    test('Verify CloudinaryResponse parsing for successful JSON', () {
      final jsonMap = {
        'secure_url': 'https://res.cloudinary.com/stocklink/image/upload/v12345/product.jpg',
        'url': 'http://res.cloudinary.com/stocklink/image/upload/v12345/product.jpg',
        'public_id': 'stocklink/products/product',
        'format': 'jpg',
        'width': 800,
        'height': 600,
        'bytes': 150000,
      };

      final response = CloudinaryResponse.fromJson(jsonMap);

      expect(response.isSuccess, isTrue);
      expect(response.secureUrl, equals('https://res.cloudinary.com/stocklink/image/upload/v12345/product.jpg'));
      expect(response.downloadUrl, equals('https://res.cloudinary.com/stocklink/image/upload/v12345/product.jpg'));
      expect(response.publicId, equals('stocklink/products/product'));
      expect(response.width, equals(800));
      expect(response.height, equals(600));
      expect(response.bytes, equals(150000));
    });

    test('Verify CloudinaryResponse error factory', () {
      final response = CloudinaryResponse.error('Cloud name not found');

      expect(response.isSuccess, isFalse);
      expect(response.downloadUrl, isEmpty);
      expect(response.errorMessage, equals('Cloud name not found'));
    });

    test('Verify CloudinaryService configuration & constants binding', () {
      final service = CloudinaryService.instance;

      expect(AppConstants.useCloudinaryAsPrimary, isTrue);
      expect(AppConstants.cloudinaryCloudName, equals('r9mtsbrz'));
      expect(AppConstants.cloudinaryUploadPreset, equals('stocklink_unsigned'));

      service.configure(
        cloudName: 'r9mtsbrz',
        uploadPreset: 'stocklink_unsigned',
        defaultFolder: 'stocklink',
      );

      expect(service.isConfigured, isTrue);
    });

    test('Verify validateImage rejects empty payload', () {
      final service = CloudinaryService.instance;
      final err = service.validateImage(Uint8List(0), 'test.jpg');
      expect(err, isNotNull);
      expect(err, contains('empty'));
    });

    test('Verify validateImage rejects disallowed extension', () {
      final service = CloudinaryService.instance;
      final dummyBytes = Uint8List.fromList([1, 2, 3, 4]);
      final err = service.validateImage(dummyBytes, 'malicious_script.exe');
      expect(err, isNotNull);
      expect(err, contains('Invalid file extension'));
    });

    test('Verify validateImage accepts valid JPG/PNG payload', () {
      final service = CloudinaryService.instance;
      final dummyBytes = Uint8List.fromList([1, 2, 3, 4]);
      final err = service.validateImage(dummyBytes, 'valid_image.png');
      expect(err, isNull);
    });

    test('Verify cancellation token cancels before upload', () async {
      final service = CloudinaryService.instance;
      final dummyBytes = Uint8List.fromList([1, 2, 3, 4]);
      final token = CloudinaryCancellationToken()..cancel();

      final res = await service.uploadImageBytes(
        dummyBytes,
        fileName: 'test.jpg',
        cancellationToken: token,
      );

      expect(res.isSuccess, isFalse);
      expect(res.errorMessage, contains('cancelled'));
    });
  });
}
