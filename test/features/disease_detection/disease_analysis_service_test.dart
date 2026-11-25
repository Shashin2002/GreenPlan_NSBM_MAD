import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:smart_gebere/core/services/disease_analysis_service.dart';

final png = Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10]);
http.Response analysisResponse(String text) => http.Response(
      jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': text},
              ],
              'role': 'model',
            },
            'finishReason': 'STOP',
          }
        ],
      }),
      200,
    );

void main() {
  test('web sends PNG bytes to the web model with requested language',
      () async {
    final client = MockClient((request) async {
      expect(
        request.url.path,
        contains('gemini-3.5-flash-lite:generateContent'),
      );
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final parts = body['contents'][0]['parts'] as List<dynamic>;
      expect(parts[0]['text'], contains('Sinhala'));
      expect(parts[1]['inlineData']['mimeType'], 'image/png');
      expect(base64Decode(parts[1]['inlineData']['data'] as String), png);
      return analysisResponse('**Disease Name:** Possible leaf spot');
    });
    final service = DiseaseAnalysisService(
      apiKey: 'test',
      preferredModel: 'mobile-model',
      isWeb: true,
      httpClient: client,
    );
    expect(
      await service.analyze(png, 'Sinhala'),
      contains('Possible leaf spot'),
    );
  });

  test('mobile continues to use its configured model and JPEG MIME', () async {
    final service = DiseaseAnalysisService(
      apiKey: 'test',
      preferredModel: 'mobile-model',
      isWeb: false,
      httpClient: MockClient((request) async {
        expect(request.url.path, contains('mobile-model:generateContent'));
        expect(request.body, contains('image/jpeg'));
        return analysisResponse('The plant appears healthy');
      }),
    );
    expect(
      await service.analyze(
        Uint8List.fromList([255, 216, 255, 224]),
        'English',
      ),
      contains('healthy'),
    );
  });

  test('web retries unavailable model then uses fallback', () async {
    final models = <String>[];
    final service = DiseaseAnalysisService(
      apiKey: 'test',
      preferredModel: 'fallback-model',
      isWeb: true,
      retryDelay: Duration.zero,
      httpClient: MockClient((request) async {
        models.add(request.url.path);
        if (!request.url.path.contains('fallback-model')) {
          return http.Response(
            jsonEncode({
              'error': {
                'code': 503,
                'message': 'Service unavailable',
                'status': 'UNAVAILABLE',
              },
            }),
            503,
          );
        }
        return analysisResponse('Recovered analysis');
      }),
    );
    expect(await service.analyze(png, 'English'), 'Recovered analysis');
    expect(models.length, 3);
    expect(models.last, contains('fallback-model'));
  });

  test('authentication failure is not retried', () async {
    var requests = 0;
    final service = DiseaseAnalysisService(
      apiKey: 'test',
      preferredModel: 'mobile-model',
      isWeb: true,
      httpClient: MockClient((request) async {
        requests++;
        return http.Response(
          jsonEncode({
            'error': {
              'code': 403,
              'message': 'Permission denied',
              'status': 'PERMISSION_DENIED',
            },
          }),
          403,
        );
      }),
    );
    await expectLater(
      service.analyze(png, 'English'),
      throwsA(isA<Exception>()),
    );
    expect(requests, 1);
  });

  test('empty AI response cannot be saved as a successful diagnosis', () async {
    final service = DiseaseAnalysisService(
      apiKey: 'test',
      preferredModel: 'mobile-model',
      isWeb: true,
      httpClient: MockClient((_) async => analysisResponse('')),
    );
    await expectLater(service.analyze(png, 'English'), throwsStateError);
  });

  test('invalid image is rejected before sending a request', () async {
    var requests = 0;
    final service = DiseaseAnalysisService(
      apiKey: 'test',
      preferredModel: 'mobile-model',
      isWeb: true,
      httpClient: MockClient((_) async {
        requests++;
        return analysisResponse('unexpected');
      }),
    );
    await expectLater(
      service.analyze(Uint8List(0), 'English'),
      throwsFormatException,
    );
    expect(requests, 0);
  });
}
