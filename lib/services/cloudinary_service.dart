import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../core/app_constants.dart';

/// Callback for tracking upload progress percentages.
typedef OnUploadProgress = void Function(int bytesSent, int totalBytes);

/// Cancellation token to cancel an in-flight Cloudinary upload request.
class CloudinaryCancellationToken {
  bool _isCancelled = false;
  http.Client? _httpClient;

  bool get isCancelled => _isCancelled;

  void cancel() {
    _isCancelled = true;
    _httpClient?.close();
  }

  void attachClient(http.Client client) {
    _httpClient = client;
  }
}

/// Result returned from a Cloudinary upload operation.
class CloudinaryResponse {
  final bool isSuccess;
  final String? secureUrl;
  final String? url;
  final String? publicId;
  final String? format;
  final int? width;
  final int? height;
  final int? bytes;
  final String? errorMessage;

  CloudinaryResponse({
    required this.isSuccess,
    this.secureUrl,
    this.url,
    this.publicId,
    this.format,
    this.width,
    this.height,
    this.bytes,
    this.errorMessage,
  });

  factory CloudinaryResponse.fromJson(Map<String, dynamic> json) {
    return CloudinaryResponse(
      isSuccess: true,
      secureUrl: json['secure_url'] as String?,
      url: json['url'] as String?,
      publicId: json['public_id'] as String?,
      format: json['format'] as String?,
      width: json['width'] as int?,
      height: json['height'] as int?,
      bytes: json['bytes'] as int?,
    );
  }

  factory CloudinaryResponse.error(String message) {
    return CloudinaryResponse(
      isSuccess: false,
      errorMessage: message,
    );
  }

  String get downloadUrl => secureUrl ?? url ?? '';
}

/// Service to handle cloud image & media uploads to Cloudinary securely using Unsigned Presets.
class CloudinaryService {
  static final CloudinaryService _instance = CloudinaryService._internal();
  factory CloudinaryService() => _instance;
  CloudinaryService._internal();

  static CloudinaryService get instance => _instance;

  String _cloudName = AppConstants.cloudinaryCloudName;
  String _uploadPreset = AppConstants.cloudinaryUploadPreset;
  String _defaultFolder = AppConstants.cloudinaryFolder;

  /// Configure custom Cloudinary credentials dynamically if needed.
  /// NOTE: Only Unsigned Upload Presets are accepted for client safety. API Secrets must NEVER be used on client apps.
  void configure({
    required String cloudName,
    required String uploadPreset,
    String? defaultFolder,
  }) {
    _cloudName = cloudName;
    _uploadPreset = uploadPreset;
    if (defaultFolder != null) _defaultFolder = defaultFolder;
  }

  /// Whether Cloudinary is properly configured with credentials.
  bool get isConfigured =>
      _cloudName.isNotEmpty &&
      _uploadPreset.isNotEmpty &&
      _cloudName != 'demo';

  /// Validates an image file by checking payload size and file extension.
  String? validateImage(Uint8List bytes, String fileName) {
    if (bytes.isEmpty) {
      return 'Image file is empty.';
    }

    if (bytes.length > AppConstants.maxImageSizeBytes) {
      final sizeMB = (bytes.length / (1024 * 1024)).toStringAsFixed(1);
      return 'Image file size ($sizeMB MB) exceeds maximum allowed size of 10 MB.';
    }

    final ext = fileName.contains('.')
        ? fileName.split('.').last.toLowerCase()
        : '';
    if (ext.isNotEmpty && !AppConstants.allowedImageExtensions.contains(ext)) {
      return 'Invalid file extension ($ext). Allowed extensions: ${AppConstants.allowedImageExtensions.join(', ')}.';
    }

    return null; // Valid
  }

  /// Upload raw image bytes to Cloudinary with validation, progress, and cancellation support.
  Future<CloudinaryResponse> uploadImageBytes(
    Uint8List bytes, {
    String? folder,
    String? fileName,
    String? customUploadPreset,
    OnUploadProgress? onProgress,
    CloudinaryCancellationToken? cancellationToken,
    Map<String, String>? extraParams,
  }) async {
    final effectiveFileName = fileName ??
        'upload_${DateTime.now().millisecondsSinceEpoch}.jpg';

    final validationError = validateImage(bytes, effectiveFileName);
    if (validationError != null) {
      return CloudinaryResponse.error(validationError);
    }

    if (cancellationToken != null && cancellationToken.isCancelled) {
      return CloudinaryResponse.error('Upload cancelled before start.');
    }

    final cloud = _cloudName;
    final preset = customUploadPreset ?? _uploadPreset;
    final targetFolder = folder ?? _defaultFolder;

    final uri = Uri.parse('https://api.cloudinary.com/v1_1/$cloud/image/upload');

    final client = http.Client();
    cancellationToken?.attachClient(client);

    try {
      final request = http.MultipartRequest('POST', uri);

      request.fields['upload_preset'] = preset;
      if (targetFolder.isNotEmpty) {
        request.fields['folder'] = targetFolder;
      }
      if (fileName != null && fileName.isNotEmpty) {
        final nameWithoutExt = fileName.contains('.')
            ? fileName.substring(0, fileName.lastIndexOf('.'))
            : fileName;
        request.fields['public_id'] = nameWithoutExt;
      }

      if (extraParams != null) {
        request.fields.addAll(extraParams);
      }

      final multipartFile = http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: effectiveFileName,
      );
      request.files.add(multipartFile);

      if (onProgress != null) {
        onProgress(0, bytes.length);
      }

      final streamedResponse = await client.send(request);
      final responseBytes = <int>[];

      await for (final chunk in streamedResponse.stream) {
        if (cancellationToken != null && cancellationToken.isCancelled) {
          return CloudinaryResponse.error('Upload cancelled by user.');
        }
        responseBytes.addAll(chunk);
        if (onProgress != null) {
          onProgress(bytes.length, bytes.length);
        }
      }

      final responseBody = utf8.decode(responseBytes);

      if (streamedResponse.statusCode == 200 || streamedResponse.statusCode == 201) {
        final Map<String, dynamic> responseData = jsonDecode(responseBody);
        return CloudinaryResponse.fromJson(responseData);
      } else {
        String errorMsg = 'Cloudinary upload failed (HTTP ${streamedResponse.statusCode}).';
        try {
          final errJson = jsonDecode(responseBody);
          if (errJson is Map && errJson.containsKey('error')) {
            errorMsg = errJson['error']['message'] ?? errorMsg;
          }
        } catch (_) {}
        debugPrint('Cloudinary Upload Error: $errorMsg');
        return CloudinaryResponse.error(errorMsg);
      }
    } catch (e) {
      if (cancellationToken != null && cancellationToken.isCancelled) {
        return CloudinaryResponse.error('Upload cancelled.');
      }
      debugPrint('Cloudinary Exception: $e');
      return CloudinaryResponse.error(e.toString());
    } finally {
      client.close();
    }
  }

  /// Upload an XFile (from image_picker) to Cloudinary with validation and progress tracking.
  Future<CloudinaryResponse> uploadXFile(
    XFile file, {
    String? folder,
    String? fileName,
    String? customUploadPreset,
    OnUploadProgress? onProgress,
    CloudinaryCancellationToken? cancellationToken,
  }) async {
    final bytes = await file.readAsBytes();
    final name = fileName ?? file.name;
    return uploadImageBytes(
      bytes,
      folder: folder,
      fileName: name,
      customUploadPreset: customUploadPreset,
      onProgress: onProgress,
      cancellationToken: cancellationToken,
    );
  }

  /// Helper: Uploads an XFile or Uint8List and returns the HTTPS URL directly on success.
  Future<String> uploadAndGetUrl(
    dynamic imageInput, {
    String? folder,
    String? fileName,
    OnUploadProgress? onProgress,
    CloudinaryCancellationToken? cancellationToken,
  }) async {
    CloudinaryResponse res;
    if (imageInput is XFile) {
      res = await uploadXFile(
        imageInput,
        folder: folder,
        fileName: fileName,
        onProgress: onProgress,
        cancellationToken: cancellationToken,
      );
    } else if (imageInput is Uint8List) {
      res = await uploadImageBytes(
        imageInput,
        folder: folder,
        fileName: fileName,
        onProgress: onProgress,
        cancellationToken: cancellationToken,
      );
    } else {
      throw ArgumentError('Unsupported image input type: ${imageInput.runtimeType}');
    }

    if (res.isSuccess && res.downloadUrl.isNotEmpty) {
      return res.downloadUrl;
    } else {
      throw Exception(res.errorMessage ?? 'Cloudinary upload failed.');
    }
  }
}
