import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:smart_gebere/core/services/ai_client.dart';
import 'package:smart_gebere/core/services/ai_reliability.dart';

void main() {
  const enabled = bool.fromEnvironment('RUN_LIVE_API_TESTS');
  const key = String.fromEnvironment('GEMINI_API_KEY');
  const modelName = String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'gemini-3.1-flash-lite',
  );
  group('Live Gemini SDK compatibility', () {
    late AIClient client;
    late GenerativeModel model;
    setUp(() {
      client = AIClient();
      model = GenerativeModel(
        model: modelName,
        apiKey: key,
        httpClient: client,
      );
    });
    tearDown(() => client.close());
    test('crop doctor chat', () async {
      final chat = model.startChat();
      final response = await chat.sendMessage(
        Content.text('Give one brief tip for watering tomatoes.'),
      );
      expect(response.text?.trim(), isNotEmpty);
    });
    test('structured crop plans and market estimates', () async {
      final response = await model.generateContent([
        Content.text(
            'Return only a JSON array with one object: name Tomato, weekNumber 1, tasks array containing Water.',),
      ]);
      final result = AIReliability.extractJsonArray(response.text ?? '');
      expect(result, isNotNull);
      expect(result, isNotEmpty);
    });
    test('structured yield and weather advice', () async {
      final response = await model.generateContent([
        Content.text(
            'Return only a JSON object with crop Tomato and tips array containing one short watering tip.',),
      ]);
      final result = AIReliability.extractJson(response.text ?? '');
      expect(result, isNotNull);
      expect(result!['tips'], isA<List<dynamic>>());
    });
    test('image diagnosis transport', () async {
      final response = await model.generateContent([
        Content.multi([
          TextPart(
              'Describe this image briefly. If no plant is visible, say so.',),
          DataPart(
              'image/png',
              base64Decode(
                  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+aS1sAAAAASUVORK5CYII=',),),
        ]),
      ]);
      expect(response.text?.trim(), isNotEmpty);
    });
  }, skip: !enabled,);
}
