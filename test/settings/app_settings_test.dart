import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_gebere/settings/app_settings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('notifies immediately and restores Sinhala after reloading settings',
      () async {
    final settings = await AppSettings.load();
    var notified = false;
    settings.addListener(() => notified = true);

    await settings.setLocale(const Locale('si', 'LK'));

    expect(notified, isTrue);
    expect(settings.locale, const Locale('si', 'LK'));

    final restoredSettings = await AppSettings.load();
    expect(restoredSettings.locale, const Locale('si', 'LK'));
  });

  test('serializes and restores the Tamil locale', () async {
    final settings = await AppSettings.load();
    await settings.setLocale(const Locale('ta'));

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('app_locale'), 'ta');

    final restoredSettings = await AppSettings.load();
    expect(restoredSettings.locale, const Locale('ta'));
  });

  test('unsupported locale values fall back to English', () async {
    SharedPreferences.setMockInitialValues({'app_locale': 'fr'});

    final settings = await AppSettings.load();
    expect(settings.locale, const Locale('en'));

    await settings.setLocale(const Locale('fr'));
    expect(settings.locale, const Locale('en'));

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('app_locale'), 'en');
  });
}
