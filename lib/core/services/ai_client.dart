import 'package:http/http.dart' as http;

/// Replays buffered Gemini requests on temporary server failures.
class AIClient extends http.BaseClient {
  AIClient({http.Client? inner}) : _inner = inner ?? http.Client();

  final http.Client _inner;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final body = await request.finalize().toBytes();
    var url = request.url;
    for (var attempt = 0; attempt < 3; attempt++) {
      final replay = http.Request(request.method, url)
        ..headers.addAll(request.headers)
        ..bodyBytes = body;
      final response = await _inner.send(replay).timeout(
            const Duration(seconds: 45),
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
