import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import 'personal_profile.dart';
import 'profile_photo.dart';

typedef ProfileIdTokenProvider = Future<String?> Function();

class CloudinaryProfilePhotoRepository implements ProfilePhotoGateway {
  CloudinaryProfilePhotoRepository({
    FirebaseAuth? auth,
    http.Client? client,
    String? apiBaseUrl,
    ProfileIdTokenProvider? getIdToken,
    ProfilePhotoGateway? legacyGateway,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _client = client ?? http.Client(),
        _ownsClient = client == null,
        _apiBaseUrl = apiBaseUrl ??
            const String.fromEnvironment('PROFILE_IMAGE_API_BASE_URL'),
        _getIdToken = getIdToken,
        _legacyGateway = legacyGateway ?? FirebaseProfilePhotoRepository();

  final FirebaseAuth _auth;
  final http.Client _client;
  final bool _ownsClient;
  final String _apiBaseUrl;
  final ProfileIdTokenProvider? _getIdToken;
  final ProfilePhotoGateway _legacyGateway;

  @visibleForTesting
  void close() {
    if (_ownsClient) _client.close();
  }

  Future<String> _requireIdToken() async {
    final provider = _getIdToken;
    final user = provider == null ? _auth.currentUser : null;
    if (provider == null && user == null) {
      throw const ProfilePhotoException(
        'Please sign in again before changing your profile photo.',
      );
    }
    final token = await (provider?.call() ?? user!.getIdToken());
    if (token == null || token.isEmpty) {
      throw const ProfilePhotoException(
        'Your sign-in has expired. Please sign in again.',
      );
    }
    return token;
  }

  Uri _endpoint(String path) {
    final base = _apiBaseUrl.trim();
    final uri = Uri.tryParse(base);
    final localHost = uri?.host == 'localhost' ||
        uri?.host == '127.0.0.1' ||
        uri?.host == '10.0.2.2';
    if (uri == null ||
        uri.host.isEmpty ||
        (uri.scheme != 'https' && !(localHost && uri.scheme == 'http')) ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw const ProfilePhotoException(
        'Profile photo service is not configured for this build.',
      );
    }
    return uri.replace(
      path: '${uri.path.replaceFirst(RegExp(r'/$'), '')}/$path',
    );
  }

  String _apiErrorMessage(http.Response response) {
    String? code;
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map && decoded['error'] is String) {
        code = decoded['error'] as String;
      }
    } on FormatException {
      code = null;
    }
    return switch ((response.statusCode, code)) {
      (401, _) || (_, 'unauthenticated') =>
        'Your sign-in has expired. Please sign in again.',
      (409, 'profile_conflict') =>
        'Your profile changed elsewhere. Reload it and try again.',
      (410, 'upload_expired') =>
        'The upload expired. Select the photo again and retry.',
      (422, 'asset_invalid') || (422, 'asset_not_found') =>
        'The image could not be verified. Choose another photo.',
      (429, _) =>
        'Too many photo requests. Wait a moment and try again.',
      (403, _) =>
        'This app environment is not allowed to use profile photo storage.',
      (503, _) =>
        'Profile photo storage is not configured or is temporarily unavailable.',
      _ => 'Could not save your profile photo. Check your connection and try again.',
    };
  }

  Future<http.Response> _sendAuthed(
    String method,
    Uri uri,
    String token, {
    String? body,
  }) async {
    final request = http.Request(method, uri)
      ..headers['authorization'] = 'Bearer $token'
      ..headers['accept'] = 'application/json';
    if (body != null) {
      request.headers['content-type'] = 'application/json';
      request.body = body;
    }
    try {
      return await http.Response.fromStream(await _client.send(request));
    } on Object {
      throw const ProfilePhotoException(
        'Could not reach profile photo storage. Check your connection and try again.',
      );
    }
  }

  Map<String, Object> _signatureFields(
    Object? payload,
    ProfilePhotoSelection photo,
  ) {
    if (payload is! Map) {
      throw const ProfilePhotoException(
        'Profile photo service returned an invalid upload authorization.',
      );
    }
    final cloudName = payload['cloudName'];
    final apiKey = payload['apiKey'];
    final signature = payload['signature'];
    final uploadPreset = payload['uploadPreset'];
    final assetFolder = payload['assetFolder'];
    final publicId = payload['publicId'];
    final uploadId = payload['uploadId'];
    final resourceType = payload['resourceType'];
    final timestamp = payload['timestamp'];
    final expiresAt = payload['expiresAt'];
    final maxFileSize = payload['maxFileSize'];
    final allowedFormats = payload['allowedFormats'];
    if (cloudName is! String ||
        !RegExp(r'^[a-zA-Z0-9-]+$').hasMatch(cloudName) ||
        apiKey is! String ||
        apiKey.isEmpty ||
        signature is! String ||
        !RegExp(r'^[a-f0-9]{40}$').hasMatch(signature) ||
        uploadPreset != 'greenplan_profile' ||
        assetFolder != 'greenplan/profile_images' ||
        publicId is! String ||
        !RegExp(r'^profile/[0-9a-f-]{36}$').hasMatch(publicId) ||
        uploadId is! String ||
        !RegExp(r'^[0-9a-f-]{36}$').hasMatch(uploadId) ||
        publicId != 'profile/$uploadId' ||
        resourceType != 'image' ||
        timestamp is! int ||
        timestamp <= 0 ||
        expiresAt is! int ||
        expiresAt <= DateTime.now().millisecondsSinceEpoch ||
        expiresAt > timestamp * 1000 + 10 * 60 * 1000 ||
        maxFileSize is! int ||
        maxFileSize < 1 ||
        maxFileSize > ProfilePhotoValidator.maxBytes ||
        allowedFormats is! List ||
        allowedFormats.length != 3 ||
        !allowedFormats.toSet().containsAll({'jpg', 'png', 'webp'}) ||
        photo.bytes.lengthInBytes > maxFileSize) {
      throw const ProfilePhotoException(
        'Profile photo service returned an invalid upload authorization.',
      );
    }
    final contentType =
        ProfilePhotoValidator.normalizeContentType(photo.contentType);
    final extension = switch (contentType) {
      'image/jpeg' => 'jpg',
      'image/png' => 'png',
      'image/webp' => 'webp',
      _ => throw const ProfilePhotoException(
          'Choose a valid JPEG, PNG, or WebP image.',
        ),
    };
    if (!allowedFormats.contains(extension)) {
      throw const ProfilePhotoException(
        'This image format is not supported by profile photo storage.',
      );
    }
    return {
      'cloudName': cloudName,
      'apiKey': apiKey,
      'signature': signature,
      'uploadPreset': uploadPreset as String,
      'assetFolder': assetFolder as String,
      'publicId': publicId,
      'uploadId': uploadId,
      'timestamp': timestamp,
      'extension': extension,
      'contentType': contentType,
    };
  }

  @override
  Future<String> replaceCurrent({
    required ProfilePhotoSelection photo,
    String? previousPhotoPath,
  }) async {
    ProfilePhotoValidator.validate(photo);
    final token = await _requireIdToken();
    final signatureResponse = await _sendAuthed(
      'POST',
      _endpoint('v1/profile-image/upload-signature'),
      token,
    );
    if (signatureResponse.statusCode != 200) {
      throw ProfilePhotoException(_apiErrorMessage(signatureResponse));
    }

    final Map<String, Object> fields;
    try {
      fields = _signatureFields(
        jsonDecode(signatureResponse.body),
        photo,
      );
    } on FormatException {
      throw const ProfilePhotoException(
        'Profile photo service returned an invalid upload authorization.',
      );
    }
    final uploadUri = Uri.https(
      'api.cloudinary.com',
      '/v1_1/${fields['cloudName']}/image/upload',
    );
    final upload = http.MultipartRequest('POST', uploadUri)
      ..fields.addAll({
        'api_key': fields['apiKey']! as String,
        'timestamp': '${fields['timestamp']}',
        'signature': fields['signature']! as String,
        'upload_preset': fields['uploadPreset']! as String,
        'asset_folder': fields['assetFolder']! as String,
        'public_id': fields['publicId']! as String,
      })
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          photo.bytes,
          filename: 'profile.${fields['extension']}',
          contentType: MediaType.parse(fields['contentType']! as String),
        ),
      );
    final http.Response uploaded;
    try {
      uploaded = await http.Response.fromStream(await _client.send(upload));
    } on Object {
      throw const ProfilePhotoException(
        'Could not upload the photo. Check your connection and try again.',
      );
    }
    if (uploaded.statusCode < 200 || uploaded.statusCode >= 300) {
      throw ProfilePhotoException(
        uploaded.statusCode == 429
            ? 'Photo upload is temporarily rate limited. Try again shortly.'
            : 'Could not upload the photo. Choose another image or try again.',
      );
    }

    final committed = await _sendAuthed(
      'POST',
      _endpoint('v1/profile-image/commit'),
      token,
      body: jsonEncode({'uploadId': fields['uploadId']}),
    );
    if (committed.statusCode != 200) {
      throw ProfilePhotoException(_apiErrorMessage(committed));
    }
    final Object? responseBody;
    try {
      responseBody = jsonDecode(committed.body);
    } on FormatException {
      throw const ProfilePhotoException(
        'Profile photo service returned an invalid saved image.',
      );
    }
    final image = responseBody is Map
        ? CloudinaryProfileImage.parse(responseBody['profileImage'])
        : null;
    if (image == null) {
      throw const ProfilePhotoException(
        'Profile photo service returned an invalid saved image.',
      );
    }
    return image.secureUrl;
  }

  @override
  Future<bool> removeCurrent({
    String? photoPath,
    CloudinaryProfileImage? profileImage,
  }) async {
    if (profileImage == null) {
      if (photoPath == null || photoPath.isEmpty) return true;
      return _legacyGateway.removeCurrent(photoPath: photoPath);
    }

    final token = await _requireIdToken();
    final response = await _sendAuthed(
      'DELETE',
      _endpoint('v1/profile-image'),
      token,
    );
    if (response.statusCode != 204) {
      throw ProfilePhotoException(_apiErrorMessage(response));
    }
    if (photoPath == null || photoPath.isEmpty) return true;
    return _legacyGateway.removeCurrent(photoPath: photoPath);
  }
}
