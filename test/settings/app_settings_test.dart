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
}
