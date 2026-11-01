import 'dart:convert';

import 'package:http/http.dart' as http;

/// Replays buffered Gemini requests on temporary server failures.
class AIClient extends http.BaseClient {
  AIClient({http.Client? inner, this.lowLatency = false})
      : _inner = inner ?? http.Client();

  final bool lowLatency;

  final http.Client _inner;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    var body = await request.finalize().toBytes();
    if (lowLatency &&
        request.url.host == 'generativelanguage.googleapis.com' &&
        RegExp(r'/models/gemini-3(?:\.1)?-flash(?:-lite)?(?:-preview)?:')
            .hasMatch(request.url.path)) {
      final data = jsonDecode(utf8.decode(body)) as Map<String, dynamic>;
      final config = Map<String, dynamic>.from(
        data['generationConfig'] as Map? ?? const {},
      );
      config['thinkingConfig'] = {'thinkingLevel': 'minimal'};
      data['generationConfig'] = config;
      body = utf8.encode(jsonEncode(data));
    }
    var url = request.url;
    for (var attempt = 0; attempt < 3; attempt++) {
      final replay = http.Request(request.method, url)
        ..headers.addAll(request.headers)
        ..bodyBytes = body;
      final response = await _inner.send(replay).timeout(
            const Duration(seconds: 60),
          );
      final retryable = response.statusCode == 404 ||
          response.statusCode == 500 ||
          response.statusCode == 502 ||
          response.statusCode == 503 ||
          response.statusCode == 504;
      if (!retryable || attempt == 2) return response;
      await response.stream.drain<void>();
      if (attempt == 1 || response.statusCode == 404) {
        url = url.replace(
          path: url.path.replaceFirst(
            RegExp('/models/[^:]+:'),
            '/models/gemini-3-flash-preview:',
          ),
        );
      }
      await Future<void>.delayed(Duration(seconds: attempt + 1));
    }
    throw StateError('AI request attempts exhausted.');
  }

  @override
  void close() => _inner.close();
}
