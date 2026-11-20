import 'dart:async';
import 'dart:typed_data';

import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;

class DiseaseAnalysisService {
  DiseaseAnalysisService({
    required this.apiKey,
    required this.preferredModel,
    required this.isWeb,
    this.webModel = 'gemini-3.5-flash-lite',
    this.fallbackModel,
    this.httpClient,
    this.retryDelay = const Duration(seconds: 1),
  });

  final String apiKey;
  final String preferredModel;
  final bool isWeb;
  final String webModel;
  final String? fallbackModel;
  final http.Client? httpClient;
  final Duration retryDelay;

  static String imageMimeType(Uint8List bytes) {
    const png = [0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a];
    if (bytes.length >= png.length &&
        List.generate(png.length, (i) => bytes[i] == png[i]).every((v) => v)) {
      return 'image/png';
    }
    if (bytes.length >= 3 &&
        bytes[0] == 0xff &&
        bytes[1] == 0xd8 &&
        bytes[2] == 0xff) {
      return 'image/jpeg';
    }
    throw const FormatException('Please choose a JPG or PNG image.');
  }

  Future<String> analyze(Uint8List bytes, String language) async {
    final mimeType = imageMimeType(bytes);
    final content = [
      Content.multi([
        TextPart('''
Analyze this plant photo using only visible evidence.
Use these exact English section headings:
**Disease Name:**
**Symptoms:**
**Possible Causes:**
**Precautions:**
**Treatment Options:**
Write descriptions in $language. If the plant appears healthy, include the exact
phrase "The plant appears healthy". If no plant is visible or the photo is too
unclear, say that an assessment is not possible and ask for a clear plant photo.
Do not invent a disease. State uncertainty and possible alternatives when the
image is insufficient to distinguish a disease from nutrient or water stress.
Be concise and do not claim laboratory confirmation from a photo.'''),
        DataPart(mimeType, bytes),
      ]),
    ];
    final primary = isWeb ? webModel : preferredModel;
    try {
      return await _request(primary, content);
    } on Object catch (error) {
      final fallback = fallbackModel ?? preferredModel;
      if (!isWeb || fallback == primary || !_isUnavailable(error)) rethrow;
      return _request(fallback, content);
    }
  }

  bool _isUnavailable(Object error) {
    final message = error.toString().toLowerCase();
    return error is TimeoutException ||
        message.contains('503') ||
        message.contains('unavailable') ||
        message.contains('high demand') ||
        message.contains('not found') ||
        message.contains('not supported');
  }

  Future<String> _request(String modelName, List<Content> content) async {
    final model = GenerativeModel(
      model: modelName,
      apiKey: apiKey,
      httpClient: httpClient,
      safetySettings: [
        SafetySetting(HarmCategory.harassment, HarmBlockThreshold.high),
        SafetySetting(HarmCategory.hateSpeech, HarmBlockThreshold.high),
      ],
    );
    for (var attempt = 0;; attempt++) {
      try {
        final response = await model
            .generateContent(content)
            .timeout(const Duration(seconds: 45));
        final text = response.text?.trim() ?? '';
        if (text.isEmpty) {
          throw StateError('No analysis returned. Try a clearer plant photo.');
        }
        return text;
      } on Object catch (error) {
        if (!_isUnavailable(error) || attempt >= 1) rethrow;
        await Future<void>.delayed(retryDelay);
      }
    }
  }
}
