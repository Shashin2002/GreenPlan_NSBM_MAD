import 'package:shared_preferences/shared_preferences.dart';

/// AI response language is independent of the app interface locale.
class AiLanguage {
  static const storageKey = 'ai_response_language';
  static const names = {'en': 'English', 'si': 'Sinhala', 'ta': 'Tamil'};
  static String _code = 'en';
  static String normalize(String? code) =>
      names.containsKey(code) ? code! : 'en';
  static String name(String code) => names[normalize(code)]!;

  static Future<String> load() async {
    try {
      _code = normalize(
        (await SharedPreferences.getInstance()).getString(storageKey),
      );
    } on Object {
      // Keep the current session preference when storage is unavailable.
    }
    return _code;
  }

  static Future<void> save(String code) async {
    _code = normalize(code);
    await (await SharedPreferences.getInstance()).setString(storageKey, _code);
  }

  static Future<String> responseLanguage() async => name(await load());
}
