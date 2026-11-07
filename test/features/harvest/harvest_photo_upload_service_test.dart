import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:smart_gebere/core/config/cloudinary_config.dart';
import 'package:smart_gebere/features/harvest/data/harvest_photo_upload_service.dart';

void main() {
  test('sends an unsigned multipart upload and returns Cloudinary fields',
      () async {
    http.MultipartRequest? capturedRequest;
    String? body;
    final service = HarvestPhotoUploadService(
      client: _TestClient((request) async {
        capturedRequest = request as http.MultipartRequest;
        body = utf8.decode(await request.finalize().toBytes());
        return _response(
          200,
          '{"secure_url":"https://res.cloudinary.com/test/harvest.jpg",'
          '"public_id":"greenplan/harvests/harvest"}',
        );
      }),
    );

    final result = await service.upload(_photo());

    expect(
      capturedRequest!.url.toString(),
      'https://api.cloudinary.com/v1_1/$cloudinaryCloudName/image/upload',
    );
    expect(capturedRequest!.fields, {'upload_preset': cloudinaryUploadPreset});
    expect(body, contains('filename="harvest.jpg"'));
    expect(body, contains('content-type: image/jpeg'));
    expect(body, isNot(contains('name="folder"')));
    expect(result.secureUrl, 'https://res.cloudinary.com/test/harvest.jpg');
    expect(result.publicId, 'greenplan/harvests/harvest');
  });

  test('retries once after a network failure', () async {
    var attempts = 0;
    final service = HarvestPhotoUploadService(
      client: _TestClient((_) async {
        attempts++;
        if (attempts == 1) throw http.ClientException('offline');
        return _response(
          200,
          '{"secure_url":"https://res.cloudinary.com/test/harvest.jpg",'
          '"public_id":"greenplan/harvests/harvest"}',
        );
      }),
    );

    await service.upload(_photo());

    expect(attempts, 2);
  });

  test('includes Cloudinary errors for rejected uploads', () async {
    final service = HarvestPhotoUploadService(
      client: _TestClient(
        (_) async => _response(
          400,
          '{"error":{"message":"Upload preset is invalid"}}',
        ),
      ),
    );

    await expectLater(
      service.upload(_photo()),
      throwsA(
        isA<HarvestPhotoUploadException>().having(
          (error) => error.message,
          'message',
          contains('Upload preset is invalid'),
        ),
      ),
    );
  });

  test('rejects files larger than 5 MB without sending a request', () async {
    var attempts = 0;
    final service = HarvestPhotoUploadService(
      client: _TestClient((_) async {
        attempts++;
        return _response(200, '{}');
      }),
    );

    await expectLater(
      service.upload(
        XFile.fromData(
          Uint8List(HarvestPhotoUploadService.maxFileSizeBytes + 1),
          name: 'large.jpg',
          path: 'large.jpg',
        ),
      ),
      throwsA(
        isA<HarvestPhotoUploadException>().having(
          (error) => error.message,
          'message',
          contains('5 MB'),
        ),
      ),
    );
    expect(attempts, 0);
  });
}

XFile _photo() => XFile.fromData(
      Uint8List.fromList([1, 2, 3]),
      name: 'harvest.jpg',
      mimeType: 'image/jpeg',
      path: 'harvest.jpg',
    );

class _TestClient extends http.BaseClient {
  _TestClient(this.onSend);

  final Future<http.StreamedResponse> Function(http.BaseRequest) onSend;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      onSend(request);
}

http.StreamedResponse _response(int statusCode, String body) =>
    http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(body)),
      statusCode,
    );
