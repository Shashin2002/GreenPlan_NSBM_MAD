import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/settings/app_settings.dart';
import 'package:smart_gebere/settings/locale_store.dart';

void main() {
  test('uses My Greenhouse for the greenhouse-management label', () {
    expect(AppLocalizations(const Locale('en')).farmProfile, 'My Greenhouse');
  });

  test('retired language preferences fall back to English', () {
    expect(AppLocalizations.supportedLocales, const [Locale('en')]);
    for (final code in ['am', 'om']) {
      expect(normalizeLocaleCode(code), 'en');
      expect(
        AppSettings(initialLocale: Locale(code)).locale,
        const Locale('en'),
      );
      expect(AppLocalizations(Locale(code)).farmProfile, 'My Greenhouse');
      expect(AppLocalizations.delegate.isSupported(Locale(code)), isFalse);
    }
  });
  test('AI language persists independently of the English interface', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = await AppSettings.load();
    await settings.setAiLanguage('si');
    expect(settings.aiLanguageName(), 'Sinhala');
    expect(settings.locale, const Locale('en'));
    expect((await AppSettings.load()).aiLanguageName(), 'Sinhala');
    await settings.setAiLanguage('ta');
    expect((await AppSettings.load()).aiLanguageName(), 'Tamil');
    await settings.setAiLanguage('am');
    expect(settings.aiLanguageName(), 'English');
  });
}
