import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

void main() {
  test('uses My Greenhouse for the greenhouse-management label', () {
    expect(AppLocalizations(const Locale('en')).farmProfile, 'My Greenhouse');
    expect(AppLocalizations(const Locale('am')).farmProfile, 'የእኔ ግሪንሃውስ');
    expect(
      AppLocalizations(const Locale('om')).farmProfile,
      'Mana magariisaa koo',
    );
  });
}
