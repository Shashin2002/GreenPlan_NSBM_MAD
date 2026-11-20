import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/core/config/service_environment.dart';

void main() {
  test('blank template cannot mask credentials supplied to the run', () {
    final environment = DotEnv()
      ..testLoad(
        fileInput: 'GEMINI_API_KEY=\nAPI_KEY=\nGEMINI_MODEL=\n',
        mergeWith: serviceEnvironment({
          'GEMINI_API_KEY': ' ',
          'API_KEY': ' local-test-key ',
        }),
      );

    expect(environment.env['GEMINI_API_KEY'], 'local-test-key');
    expect(environment.env['API_KEY'], 'local-test-key');
    expect(environment.env['GEMINI_MODEL'], isNotEmpty);
  });

  test('preferred key and explicit model are preserved', () {
    final values = serviceEnvironment({
      'GEMINI_API_KEY': 'preferred-test-key',
      'API_KEY': 'legacy-test-key',
      'GEMINI_MODEL': 'test-model',
      'OPENWEATHER_API_KEY': 'weather-test-key',
    });
    expect(values['API_KEY'], 'preferred-test-key');
    expect(values['GEMINI_MODEL'], 'test-model');
    expect(values['apiKeyW'], 'weather-test-key');
  });

  test('missing credentials remain unconfigured', () {
    final values = serviceEnvironment({});
    expect(values['GEMINI_API_KEY'], isEmpty);
    expect(values['GEMINI_MODEL'], 'gemini-3.5-flash-lite');
  });
}
