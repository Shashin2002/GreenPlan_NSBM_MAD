import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/core/services/disease_analysis_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'live browser image request returns an assessment',
    () async {
      await dotenv.load();
      final key = dotenv.env['GEMINI_API_KEY'] ?? dotenv.env['API_KEY'] ?? '';
      expect(key.isNotEmpty, isTrue, reason: 'Local AI key must be configured');
      final image = await rootBundle.load('assets/image_2.jpg');
      final service = DiseaseAnalysisService(
        apiKey: key,
        preferredModel: dotenv.env['GEMINI_MODEL'] ?? 'gemini-3.1-flash-lite',
        isWeb: true,
      );
      final text = await service.analyze(
        image.buffer.asUint8List(image.offsetInBytes, image.lengthInBytes),
        'English',
      );
      expect(text.trim().isNotEmpty, isTrue);
      expect(text, isNot(contains('Failed to generate response')));
    },
    skip: !const bool.fromEnvironment('RUN_LIVE_DISEASE_TEST'),
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
