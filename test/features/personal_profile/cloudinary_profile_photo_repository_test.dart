import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:smart_gebere/features/personal_profile/cloudinary_profile_photo_repository.dart';
import 'package:smart_gebere/features/personal_profile/personal_profile.dart';
import 'package:smart_gebere/features/personal_profile/profile_photo.dart';

class FakeFirebaseAuth extends Fake implements FirebaseAuth {}

class RecordingHttpClient extends http.BaseClient {
  RecordingHttpClient(this.responses, {this.sendOverride});

  final List<http.StreamedResponse> responses;
  final Future<http.StreamedResponse> Function(http.BaseRequest request)?
      sendOverride;
  final List<http.BaseRequest> requests = [];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests.add(request);
    final override = sendOverride;
    if (override != null) return override(request);
    if (responses.isEmpty) throw StateError('No test response configured.');
    return responses.removeAt(0);
  }
}

class FakeLegacyPhotoGateway implements ProfilePhotoGateway {
  int removals = 0;
  String? removedPath;

  @override
  Future<String> replaceCurrent({
    required ProfilePhotoSelection photo,
    String? previousPhotoPath,
  }) async =>
      'users/user-a/profile/legacy.jpg';

  @override
  Future<bool> removeCurrent({
    String? photoPath,
    CloudinaryProfileImage? profileImage,
  }) async {
    removals++;
    removedPath = photoPath;
    return true;
  }
}

http.StreamedResponse response(int status, Object? body) =>
    http.StreamedResponse(
      Stream<Uint8List>.value(
        Uint8List.fromList(utf8.encode(body == null ? '' : jsonEncode(body))),
      ),
      status,
      headers: {'content-type': 'application/json'},
    );

const _uploadId = '12345678-1234-4234-8234-123456789abc';
const _publicId = 'profile/12345678-1234-4234-8234-123456789abc';
final _authorizationTimestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
final _png = Uint8List.fromList([
  0x89,
  0x50,
  0x4e,
  0x47,
  0x0d,
  0x0a,
  0x1a,
  0x0a,
  0x00,
]);

Map<String, Object> signatureResponse({int? expiresAt}) => {
      'cloudName': 'approved-cloud',
      'apiKey': 'public-key',
      'timestamp': _authorizationTimestamp,
      'signature': List<String>.filled(40, 'a').join(),
      'uploadPreset': 'greenplan_profile',
      'assetFolder': 'greenplan/profile_images',
      'publicId': _publicId,
      'resourceType': 'image',
      'allowedFormats': ['jpg', 'png', 'webp'],
      'maxFileSize': ProfilePhotoValidator.maxBytes,
      'uploadId': _uploadId,
      'expiresAt': expiresAt ?? (_authorizationTimestamp + 5 * 60) * 1000,
    };

Map<String, Object> committedResponse() => {
      'profileImage': {
        'provider': 'cloudinary',
        'secureUrl':
            'https://res.cloudinary.com/approved-cloud/image/upload/profile/a.png',
        'publicId': _publicId,
        'assetId': 'verified-asset-id',
        'updatedAt': 1793350000000,
      },
    };

void main() {
  test('requests authorization, uploads, and commits server-verified metadata',
      () async {
    final client = RecordingHttpClient([
      response(200, signatureResponse()),
      response(200, {'secure_url': 'https://untrusted.example/photo.png'}),
      response(200, committedResponse()),
    ]);
    final legacy = FakeLegacyPhotoGateway();
    final repository = CloudinaryProfilePhotoRepository(
      auth: FakeFirebaseAuth(),
      client: client,
      apiBaseUrl: 'https://approved-worker.example',
      getIdToken: () async => 'firebase-id-token',
      legacyGateway: legacy,
    );

    final savedUrl = await repository.replaceCurrent(
      photo: ProfilePhotoSelection(bytes: _png, contentType: 'image/png'),
      previousPhotoPath: 'users/user-a/profile/old.jpg',
    );

    expect(
      savedUrl,
      'https://res.cloudinary.com/approved-cloud/image/upload/profile/a.png',
    );
    expect(client.requests, hasLength(3));
    final signatureRequest = client.requests[0] as http.Request;
    expect(signatureRequest.method, 'POST');
    expect(
      signatureRequest.url.path,
      '/v1/profile-image/upload-signature',
    );
    expect(
      signatureRequest.headers['authorization'],
      'Bearer firebase-id-token',
    );

    final uploadRequest = client.requests[1] as http.MultipartRequest;
    expect(uploadRequest.url.host, 'api.cloudinary.com');
    expect(uploadRequest.url.path, '/v1_1/approved-cloud/image/upload');
    expect(uploadRequest.fields['public_id'], _publicId);
    expect(uploadRequest.fields['asset_folder'], 'greenplan/profile_images');
    expect(uploadRequest.fields.containsKey('allowed_formats'), isFalse);
    expect(uploadRequest.fields.containsKey('api_secret'), isFalse);
    expect(uploadRequest.files.single.contentType.mimeType, 'image/png');
    expect(uploadRequest.files.single.filename, 'profile.png');

    final commitRequest = client.requests[2] as http.Request;
    expect(commitRequest.url.path, '/v1/profile-image/commit');
    expect(commitRequest.headers['authorization'], 'Bearer firebase-id-token');
    expect(jsonDecode(commitRequest.body), {'uploadId': _uploadId});
    expect(legacy.removals, 0);
    repository.close();
  });

  test('does not upload when the worker rejects authorization', () async {
    final client = RecordingHttpClient([
      response(503, {'error': 'service_unavailable'}),
    ]);
    final repository = CloudinaryProfilePhotoRepository(
      auth: FakeFirebaseAuth(),
      client: client,
      apiBaseUrl: 'https://approved-worker.example',
      getIdToken: () async => 'firebase-id-token',
      legacyGateway: FakeLegacyPhotoGateway(),
    );

    await expectLater(
      repository.replaceCurrent(
        photo: ProfilePhotoSelection(bytes: _png, contentType: 'image/png'),
      ),
      throwsA(
        isA<ProfilePhotoException>().having(
          (error) => error.message,
          'message',
          contains('not configured'),
        ),
      ),
    );
    expect(client.requests, hasLength(1));
    repository.close();
  });

  test('rejects an expired upload authorization without uploading', () async {
    final client = RecordingHttpClient([
      response(
        200,
        signatureResponse(
          expiresAt: DateTime.now().millisecondsSinceEpoch - 1,
        ),
      ),
    ]);
    final repository = CloudinaryProfilePhotoRepository(
      auth: FakeFirebaseAuth(),
      client: client,
      apiBaseUrl: 'https://approved-worker.example',
      getIdToken: () async => 'firebase-id-token',
      legacyGateway: FakeLegacyPhotoGateway(),
    );

    await expectLater(
      repository.replaceCurrent(
        photo: ProfilePhotoSelection(bytes: _png, contentType: 'image/png'),
      ),
      throwsA(isA<ProfilePhotoException>()),
    );
    expect(client.requests, hasLength(1));
    repository.close();
  });

  test('fails clearly when the API URL or authenticated session is missing',
      () async {
    final client = RecordingHttpClient([]);
    final unconfigured = CloudinaryProfilePhotoRepository(
      auth: FakeFirebaseAuth(),
      client: client,
      apiBaseUrl: '',
      getIdToken: () async => 'firebase-id-token',
      legacyGateway: FakeLegacyPhotoGateway(),
    );
    await expectLater(
      unconfigured.replaceCurrent(
        photo: ProfilePhotoSelection(bytes: _png, contentType: 'image/png'),
      ),
      throwsA(
        isA<ProfilePhotoException>().having(
          (error) => error.message,
          'message',
          contains('PROFILE_IMAGE_API_BASE_URL'),
        ),
      ),
    );
    expect(client.requests, isEmpty);

    final signedOut = CloudinaryProfilePhotoRepository(
      auth: FakeFirebaseAuth(),
      client: client,
      apiBaseUrl: 'https://approved-worker.example',
      getIdToken: () async => null,
      legacyGateway: FakeLegacyPhotoGateway(),
    );
    await expectLater(
      signedOut.replaceCurrent(
        photo: ProfilePhotoSelection(bytes: _png, contentType: 'image/png'),
      ),
      throwsA(isA<ProfilePhotoException>()),
    );
    expect(client.requests, isEmpty);
    unconfigured.close();
    signedOut.close();
  });

  for (final (status, message) in <(int, String)>[
    (401, 'sign-in has expired'),
    (403, 'not allowed'),
    (503, 'not configured'),
  ]) {
    test('surfaces Worker HTTP $status without uploading', () async {
      final client = RecordingHttpClient([
        response(status, {'error': 'service_unavailable'}),
      ]);
      final repository = CloudinaryProfilePhotoRepository(
        auth: FakeFirebaseAuth(),
        client: client,
        apiBaseUrl: 'https://approved-worker.example',
        getIdToken: () async => 'firebase-id-token',
        legacyGateway: FakeLegacyPhotoGateway(),
      );

      await expectLater(
        repository.replaceCurrent(
          photo: ProfilePhotoSelection(bytes: _png, contentType: 'image/png'),
        ),
        throwsA(
          isA<ProfilePhotoException>().having(
            (error) => error.message.toLowerCase(),
            'message',
            contains(message),
          ),
        ),
      );
      expect(client.requests, hasLength(1));
      repository.close();
    });
  }

  test('surfaces CORS/network failures instead of waiting indefinitely',
      () async {
    final client = RecordingHttpClient(
      [],
      sendOverride: (_) => Future.error(
        http.ClientException('CORS policy blocked the request.'),
      ),
    );
    final repository = CloudinaryProfilePhotoRepository(
      auth: FakeFirebaseAuth(),
      client: client,
      apiBaseUrl: 'https://approved-worker.example',
      getIdToken: () async => 'firebase-id-token',
      legacyGateway: FakeLegacyPhotoGateway(),
    );

    await expectLater(
      repository.replaceCurrent(
        photo: ProfilePhotoSelection(bytes: _png, contentType: 'image/png'),
      ),
      throwsA(
        isA<ProfilePhotoException>().having(
          (error) => error.message,
          'message',
          contains('Could not reach'),
        ),
      ),
    );
    repository.close();
  });

  test('terminates Cloudinary upload timeout without retrying the upload',
      () async {
    var sends = 0;
    final client = RecordingHttpClient(
      [],
      sendOverride: (request) {
        sends++;
        if (sends == 1) return Future.value(response(200, signatureResponse()));
        return Completer<http.StreamedResponse>().future;
      },
    );
    final repository = CloudinaryProfilePhotoRepository(
      auth: FakeFirebaseAuth(),
      client: client,
      apiBaseUrl: 'https://approved-worker.example',
      getIdToken: () async => 'firebase-id-token',
      legacyGateway: FakeLegacyPhotoGateway(),
      uploadTimeout: const Duration(milliseconds: 1),
    );

    await expectLater(
      repository.replaceCurrent(
        photo: ProfilePhotoSelection(bytes: _png, contentType: 'image/png'),
      ),
      throwsA(isA<ProfilePhotoTimeoutException>()),
    );
    expect(sends, 2);
    repository.close();
  });

  test('reconciles an uncertain commit from authoritative profile metadata',
      () async {
    var sends = 0;
    final client = RecordingHttpClient(
      [],
      sendOverride: (request) {
        sends++;
        if (sends == 1) return Future.value(response(200, signatureResponse()));
        if (sends == 2) {
          return Future.value(
            response(200, {
              'secure_url':
                  'https://res.cloudinary.com/approved-cloud/photo.png',
            }),
          );
        }
        return Completer<http.StreamedResponse>().future;
      },
    );
    final repository = CloudinaryProfilePhotoRepository(
      auth: FakeFirebaseAuth(),
      client: client,
      apiBaseUrl: 'https://approved-worker.example',
      getIdToken: () async => 'firebase-id-token',
      readCurrentProfileImage: () async => CloudinaryProfileImage.parse(
        committedResponse()['profileImage'],
      ),
      legacyGateway: FakeLegacyPhotoGateway(),
      requestTimeout: const Duration(milliseconds: 1),
    );

    expect(
      await repository.replaceCurrent(
        photo: ProfilePhotoSelection(bytes: _png, contentType: 'image/png'),
      ),
      'https://res.cloudinary.com/approved-cloud/image/upload/profile/a.png',
    );
    expect(sends, 3);
    repository.close();
  });

  test('removes Cloudinary through the Worker and preserves legacy dispatch',
      () async {
    final client = RecordingHttpClient([response(204, null)]);
    final legacy = FakeLegacyPhotoGateway();
    final repository = CloudinaryProfilePhotoRepository(
      auth: FakeFirebaseAuth(),
      client: client,
      apiBaseUrl: 'https://approved-worker.example',
      getIdToken: () async => 'firebase-id-token',
      legacyGateway: legacy,
    );
    const image = CloudinaryProfileImage(
      secureUrl:
          'https://res.cloudinary.com/approved-cloud/image/upload/profile/a.png',
      publicId: _publicId,
      assetId: 'verified-asset-id',
      updatedAt: 1793350000000,
    );

    expect(
      await repository.removeCurrent(
        photoPath: 'users/user-a/profile/legacy.jpg',
        profileImage: image,
      ),
      isTrue,
    );
    expect((client.requests.single as http.Request).method, 'DELETE');
    expect(legacy.removals, 1);
    expect(legacy.removedPath, 'users/user-a/profile/legacy.jpg');

    final legacyOnly = CloudinaryProfilePhotoRepository(
      auth: FakeFirebaseAuth(),
      client: client,
      apiBaseUrl: '',
      legacyGateway: legacy,
    );
    expect(
      await legacyOnly.removeCurrent(
        photoPath: 'users/user-a/profile/legacy.jpg',
      ),
      isTrue,
    );
    expect(client.requests, hasLength(1));
    expect(legacy.removals, 2);
    repository.close();
    legacyOnly.close();
  });
}
