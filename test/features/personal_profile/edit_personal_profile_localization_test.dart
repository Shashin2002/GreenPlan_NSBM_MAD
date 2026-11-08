import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/personal_profile/edit_personal_profile_page.dart';
import 'package:smart_gebere/features/personal_profile/personal_profile.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/l10n/fallback_localizations.dart';

class _ProfileGateway implements PersonalProfileGateway {
  @override
  Stream<PersonalProfile?> watchCurrent() => Stream.value(
        const PersonalProfile(
          uid: 'test',
          firstName: 'Ada',
          lastName: 'Lovelace',
          email: 'ada@example.com',
          phone: '0771234567',
          country: 'Sri Lanka',
        ),
      );
  @override
  Future<void> updateCurrent({
    required String firstName,
    required String lastName,
    required String phone,
    required String country,
  }) async {}
}

void main() {
  for (final locale in <Locale>[
    const Locale('en'),
    const Locale('si', 'LK'),
  ]) {
    testWidgets(
        'personal profile editor uses ${locale.toLanguageTag()} strings',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            FallbackMaterialLocalizationsDelegate(),
            FallbackWidgetsLocalizationsDelegate(),
            FallbackCupertinoLocalizationsDelegate(),
          ],
          home: EditPersonalProfilePage(repository: _ProfileGateway()),
        ),
      );
      await tester.pump();
      final l10n = AppLocalizations(locale);
      expect(find.text(l10n.text('editProfile')), findsOneWidget);
      expect(find.text(l10n.text('firstNameLabel')), findsOneWidget);
      expect(find.text(l10n.text('lastNameLabel')), findsOneWidget);
      expect(find.text(l10n.text('saveChanges')), findsOneWidget);
    });
  }
}
