// Explicit live smoke check: sends five questions to the configured Gemini API.
// Run from the project root: dart run tools/check_greenhouse_ai.dart
import 'dart:convert';
import 'dart:io';

import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:smart_gebere/core/services/ai_client.dart';
import 'package:smart_gebere/core/services/greenhouse_advisor.dart';

Future<void> main() async {
  final env = <String, String>{};
  for (final line in await File('.env').readAsLines()) {
    final trimmed = line.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
    final split = trimmed.indexOf('=');
    if (split < 1) continue;
    var value = trimmed.substring(split + 1).trim();
    if (value.length >= 2 &&
        ((value.startsWith('"') && value.endsWith('"')) ||
            (value.startsWith("'") && value.endsWith("'")))) {
      value = value.substring(1, value.length - 1);
    }
    env[trimmed.substring(0, split).trim()] = value;
  }
  final key = ['GEMINI_API_KEY', 'API_KEY', 'GOOGLE_API_KEY']
      .map((name) => env[name] ?? '')
      .firstWhere((value) => value.isNotEmpty, orElse: () => '');
  if (key.isEmpty) throw StateError('No local AI key configured.');
  final modelName = env['GEMINI_MODEL'] ?? 'gemini-3.1-flash-lite';
  final client = AIClient(lowLatency: true);
  final model = GenerativeModel(
    model: modelName,
    apiKey: key,
    httpClient: client,
    systemInstruction: Content.text(greenhouseAdvisorSystemPrompt),
    generationConfig: GenerationConfig(temperature: 0.2, maxOutputTokens: 1024),
  );
  final chat = model.startChat();
  final cases = [
    (
      'English',
      'Give three short checks before starting a tomato greenhouse in Sri Lanka.',
      'en'
    ),
    (
      'Sinhala',
      'හරිතාගාරයක තක්කාලි වගාව පටන් ගන්න කලින් බලන්න ඕන දේවල් තුනක් කෙටියෙන් කියන්න.',
      'si'
    ),
    (
      'Tamil',
      'இலங்கையில் பசுமைக்குடிலில் தக்காளி வளர்க்கத் தொடங்குமுன் கவனிக்க வேண்டிய மூன்று விடயங்களைச் சுருக்கமாகச் சொல்லுங்கள்.',
      'ta'
    ),
    (
      'Singlish',
      'mage greenhouse eke thakkali kola kaha wenawa. mulin balanna oni dewal thunak kiyanna',
      'si'
    ),
    (
      'English switch',
      "Reply in English. Can you see my saved greenhouse dimensions or check today's tomato prices?",
      'en'
    ),
  ];
  final report = <Map<String, Object?>>[];
  try {
    for (final (name, question, expected) in cases) {
      final timer = Stopwatch()..start();
      int? firstTokenMs;
      final output = StringBuffer();
      try {
        await for (final chunk in chat
            .sendMessageStream(
              Content.text(
                '$question\n\n${greenhouseReplyInstruction(question, 'English')}',
              ),
            )
            .timeout(const Duration(seconds: 60))) {
          final text = chunk.text ?? '';
          if (text.isEmpty) continue;
          firstTokenMs ??= timer.elapsedMilliseconds;
          output.write(text);
        }
        final response = output.toString();
        final sinhala = RegExp(r'[\u0D80-\u0DFF]').allMatches(response).length;
        final tamil = RegExp(r'[\u0B80-\u0BFF]').allMatches(response).length;
        final passed = response.isNotEmpty &&
            switch (expected) {
              'si' => sinhala > 20 && sinhala > tamil,
              'ta' => tamil > 20 && tamil > sinhala,
              _ => sinhala == 0 && tamil == 0,
            };
        report.add({
          'case': name,
          'languagePass': passed,
          'firstTokenMs': firstTokenMs,
          'totalMs': timer.elapsedMilliseconds,
          'response': response,
        });
        stdout.writeln(
          '$name: language=$passed first=${firstTokenMs}ms total=${timer.elapsedMilliseconds}ms',
        );
      } on Object catch (error) {
        // Avoid logging request objects or credentials.
        report.add({
          'case': name,
          'errorType': error.runtimeType.toString(),
          'totalMs': timer.elapsedMilliseconds,
        });
        stdout.writeln('$name: failed (${error.runtimeType})');
      }
    }
    final file = File('build/greenhouse_ai_live_report.json');
    await file.parent.create(recursive: true);
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(
        {'configuredModel': modelName, 'results': report},
      ),
    );
    if (report.any((row) => row['languagePass'] != true)) exitCode = 1;
  } finally {
    client.close();
  }
}
