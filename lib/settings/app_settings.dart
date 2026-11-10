import 'package:flutter/material.dart';
import 'package:smart_gebere/settings/ai_language.dart';
import 'package:smart_gebere/settings/locale_store.dart';

Locale _localeFor(String? code) {
  final normalized = normalizeLocaleCode(code);
  return normalized == 'si' ? const Locale('si', 'LK') : Locale(normalized);
}

class AppSettings extends ChangeNotifier {
  AppSettings({Locale? initialLocale, String initialAiLanguage = 'en'})
      : _locale = _localeFor(initialLocale?.languageCode),
        _aiLanguageCode = AiLanguage.normalize(initialAiLanguage);
  String _aiLanguageCode;
  String get aiLanguageCode => _aiLanguageCode;

  Future<void> setAiLanguage(String code) async {
    _aiLanguageCode = AiLanguage.normalize(code);
    notifyListeners();
    try {
      await AiLanguage.save(_aiLanguageCode);
    } on Object catch (_) {
      // The selection remains available for this session.
    }
  }

  Locale _locale;
  Locale get locale => _locale;

  static Future<AppSettings> load() async {
    try {
      final store = getLocaleStore();
      final code = normalizeLocaleCode(await store.readLocaleCode());
      return AppSettings(
        initialLocale: code == 'si' ? const Locale('si', 'LK') : Locale(code),
        initialAiLanguage: await AiLanguage.load(),
      );
    } on Object catch (_) {
      // If storage fails for any reason, default to English.
      return AppSettings(initialLocale: const Locale('en'));
    }
  }

  Future<void> setLocale(Locale locale) async {
    _locale = _localeFor(locale.languageCode);
    notifyListeners();
    try {
      final store = getLocaleStore();
      await store.writeLocaleCode(normalizeLocaleCode(locale.languageCode));
    } on Object catch (_) {
      // Ignore storage errors; locale will still work for the current session.
    }
  }

  /// Human-readable language name used for AI prompt instruction.
  /// (We keep it simple so the model follows it reliably.)
  String aiLanguageName() => AiLanguage.name(_aiLanguageCode);
}
