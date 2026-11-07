import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/auth/signup/sign_up.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/l10n/fallback_localizations.dart';

void main() {
  for (final locale in <Locale>[
    const Locale('en'),
    const Locale('si', 'LK'),
    const Locale('ta'),
  ]) {
    testWidgets('signup form uses ${locale.toLanguageTag()} translations',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            FallbackMaterialLocalizationsDelegate(),
            FallbackWidgetsLocalizationsDelegate(),
            FallbackCupertinoLocalizationsDelegate(),
          ],
          home: const SignupPage(),
        ),
      );
      await tester.pump();

      final l10n = AppLocalizations(locale);
      for (final key in [
        'createYourAccount',
        'fullName',
        'selectCountry',
        'phoneNumber',
        'emailAddress',
        'confirmPasswordLabel',
        'signUp',
        'optionalFarmingUpdates',
      ]) {
        expect(find.text(l10n.text(key)), findsOneWidget, reason: key);
      }
      expect(find.byType(TextFormField), findsNWidgets(5));
      expect(find.text('????'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
