import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:smart_gebere/core/services/ai_client.dart';

void main() {
  test('low latency preserves payload and enables minimal thinking', () async {
    late Map<String, dynamic> sent;
    final client = AIClient(
      lowLatency: true,
      inner: MockClient((request) async {
        sent = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response('{}', 200);
      }),
    );
    addTearDown(client.close);
    await client.post(
      Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.1-flash-lite:streamGenerateContent?alt=sse',
      ),
      body: jsonEncode({
        'contents': <Object>[],
        'generationConfig': {'maxOutputTokens': 1024},
      }),
    );
    expect(sent['contents'], isEmpty);
    expect(sent['generationConfig']['maxOutputTokens'], 1024);
    expect(
      sent['generationConfig']['thinkingConfig']['thinkingLevel'],
      'minimal',
    );
  });
  test('retries overload and preserves request when switching models',
      () async {
    final requests = <http.Request>[];
    final client = AIClient(
      inner: MockClient((request) async {
        requests.add(request);
        return http.Response('{}', requests.length < 3 ? 503 : 200);
      }),
    );
    addTearDown(client.close);
    final response = await client.post(
      Uri.parse(
        'https://generativelanguage.googleapis.com/v1beta/models/busy:generateContent',
      ),
      headers: {'x-goog-api-key': 'test-key'},
      body: '{"contents":[]}',
    );
    expect(response.statusCode, 200);
    expect(requests, hasLength(3));
    expect(
      requests.last.url.path,
      contains('gemini-3-flash-preview:generateContent'),
    );
    expect(requests.last.body, '{"contents":[]}');
    expect(requests.last.headers['x-goog-api-key'], 'test-key');
  });

  test('does not retry authentication or quota failures', () async {
    for (final status in [400, 401, 403, 429]) {
      var count = 0;
      final client = AIClient(
        inner: MockClient((request) async {
          count++;
          return http.Response('{}', status);
        }),
      );
      final response = await client.get(Uri.parse('https://example.com'));
      expect(response.statusCode, status);
      expect(count, 1);
      client.close();
    }
  });

  test('returns the last server failure after bounded retries', () async {
    var count = 0;
    final client = AIClient(
      inner: MockClient((request) async {
        count++;
        return http.Response('{"error":"unavailable"}', 503);
      }),
    );
    addTearDown(client.close);
    final response = await client.get(Uri.parse('https://example.com'));
    expect(count, 3);
    expect(response.statusCode, 503);
    expect(response.body, contains('unavailable'));
  });
}
