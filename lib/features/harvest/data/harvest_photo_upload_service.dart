import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/config/cloudinary_config.dart';

class HarvestPhotoUpload {
  const HarvestPhotoUpload({
    required this.secureUrl,
    required this.publicId,
  });

  final String secureUrl;
  final String publicId;
}

class HarvestPhotoUploadException implements Exception {
  const HarvestPhotoUploadException(this.message);

  final String message;

  @override
  String toString() => message;
}

class HarvestPhotoUploadService {
  HarvestPhotoUploadService({http.Client? client})
      : _client = client ?? http.Client();

  static const int maxFileSizeBytes = 5 * 1024 * 1024;
  static const Duration _timeout = Duration(seconds: 30);

  final http.Client _client;

  Future<HarvestPhotoUpload> upload(XFile file) async {
    final bytes = await file.readAsBytes();
    if (bytes.isEmpty || bytes.lengthInBytes > maxFileSizeBytes) {
      throw const HarvestPhotoUploadException(
        'Choose an image that is 5 MB or smaller.',
      );
    }

    final uri = Uri.https(
      'api.cloudinary.com',
      '/v1_1/$cloudinaryCloudName/image/upload',
    );
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final request = http.MultipartRequest('POST', uri)
          ..fields['upload_preset'] = cloudinaryUploadPreset
          ..files.add(
            http.MultipartFile.fromBytes(
              'file',
              bytes,
              filename: file.name,
              contentType: _contentType(file),
            ),
          );
        final response = await _send(request).timeout(_timeout);
        if (response.statusCode != 200) {
          throw HarvestPhotoUploadException(
            _errorMessage(response.body, response.statusCode),
          );
        }

        final payload = _decodeResponse(response.body);
        final secureUrl = payload['secure_url'];
        final publicId = payload['public_id'];
        if (secureUrl is! String || publicId is! String) {
          throw const HarvestPhotoUploadException(
            'Cloudinary returned an incomplete upload response.',
          );
        }
        return HarvestPhotoUpload(
          secureUrl: secureUrl,
          publicId: publicId,
        );
      } on TimeoutException {
        if (attempt == 1) {
          throw const HarvestPhotoUploadException(
            'Cloudinary upload timed out after 30 seconds.',
          );
        }
      } on http.ClientException catch (error) {
        if (attempt == 1) {
          throw HarvestPhotoUploadException(
            'Cloudinary network error: ${error.message}',
          );
        }
      }
    }

    throw const HarvestPhotoUploadException('Cloudinary upload failed.');
  }

  Future<http.Response> _send(http.MultipartRequest request) async {
    final streamedResponse = await _client.send(request);
    return http.Response.fromStream(streamedResponse);
  }

  MediaType _contentType(XFile file) {
    final mimeType = file.mimeType;
    if (mimeType != null && mimeType.startsWith('image/')) {
      return MediaType.parse(mimeType);
    }
    final extension = file.name.split('.').last.toLowerCase();
    return switch (extension) {
      'png' => MediaType('image', 'png'),
      'webp' => MediaType('image', 'webp'),
      'gif' => MediaType('image', 'gif'),
      'heic' => MediaType('image', 'heic'),
      'heif' => MediaType('image', 'heif'),
      _ => MediaType('image', 'jpeg'),
    };
  }

  String _errorMessage(String body, int statusCode) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final error = decoded['error'];
        final message = error is Map ? error['message'] : null;
        if (message is String && message.isNotEmpty) return message;
      }
    } on FormatException {
      // Include a non-JSON response in the failure message.
    }
    final responseText = body.trim();
    return responseText.isEmpty
        ? 'Cloudinary upload failed with status $statusCode.'
        : 'Cloudinary upload failed with status $statusCode: $responseText';
  }

  Map<String, dynamic> _decodeResponse(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
    } on FormatException {
      throw const HarvestPhotoUploadException(
        'Cloudinary returned an invalid response.',
      );
    }
    throw const HarvestPhotoUploadException(
      'Cloudinary returned an invalid response.',
    );
  }
}
