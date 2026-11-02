import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/settings/app_settings.dart';
import 'package:smart_gebere/settings/locale_store.dart';

void main() {
  test('labels the greenhouse list and existing farm profile separately', () {
    final english = AppLocalizations(const Locale('en'));
    expect(english.myGreenhouses, 'My Greenhouses');
    expect(english.farmProfile, 'Farm Profile');
  });

  test('supports configured interface languages', () {
    expect(
      AppLocalizations.supportedLocales,
      const [Locale('en'), Locale('am'), Locale('om'), Locale('ta')],
    );
    for (final code in ['en', 'am', 'om', 'ta']) {
      expect(normalizeLocaleCode(code), code);
      expect(AppSettings(initialLocale: Locale(code)).locale, Locale(code));
      expect(AppLocalizations.delegate.isSupported(Locale(code)), isTrue);
    }
    expect(normalizeLocaleCode('unsupported'), 'en');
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
