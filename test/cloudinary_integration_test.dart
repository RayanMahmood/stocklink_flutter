import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:stocklink/core/app_constants.dart';
import 'package:stocklink/services/cloudinary_service.dart';

void main() {
  group('Live Cloudinary Upload Integration Test', () {
    test(
        'Upload a sample image to r9mtsbrz cloud with stocklink_unsigned preset',
        () async {
      final service = CloudinaryService.instance;
      service.configure(
        cloudName: AppConstants.cloudinaryCloudName,
        uploadPreset: AppConstants.cloudinaryUploadPreset,
        defaultFolder: AppConstants.cloudinaryFolder,
      );

      // Create a 1x1 transparent PNG byte array
      final samplePngBytes = Uint8List.fromList([
        137,
        80,
        78,
        71,
        13,
        10,
        26,
        10,
        0,
        0,
        0,
        13,
        73,
        72,
        68,
        82,
        0,
        0,
        0,
        1,
        0,
        0,
        0,
        1,
        8,
        6,
        0,
        0,
        0,
        31,
        213,
        196,
        203,
        0,
        0,
        0,
        13,
        73,
        68,
        65,
        84,
        120,
        156,
        99,
        96,
        248,
        15,
        0,
        1,
        5,
        1,
        2,
        88,
        160,
        142,
        78,
        0,
        0,
        0,
        0,
        73,
        69,
        78,
        68,
        174,
        66,
        96,
        130
      ]);

      final response = await service.uploadImageBytes(
        samplePngBytes,
        folder: '${AppConstants.cloudinaryFolder}/test',
        fileName: 'test_product_sample.png',
      );

      expect(response.isSuccess, isTrue, reason: response.errorMessage);
      expect(response.downloadUrl, contains(AppConstants.cloudinaryCloudName));
      expect(response.secureUrl, startsWith('https://'));
    }, skip: !const bool.fromEnvironment('RUN_LIVE_UPLOAD'));
  });
}
