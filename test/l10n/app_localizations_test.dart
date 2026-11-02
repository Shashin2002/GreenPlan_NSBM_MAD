import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/l10n/fallback_localizations.dart';
import 'package:smart_gebere/onboarding/onboarding_page.dart';

void main() {
  test('all supported locale catalogs have identical keys', () {
    final locales = <Locale>[
      const Locale('en'),
      const Locale('si', 'LK'),
      const Locale('ta'),
    ];
    final expected = AppLocalizations.keysFor(locales.first);
    for (final locale in locales.skip(1)) {
      expect(AppLocalizations.keysFor(locale), expected,
          reason:
              '${locale.toLanguageTag()} has a different localization key set');
    }
  });

  for (final locale in <Locale>[
    const Locale('en'),
    const Locale('si', 'LK'),
    const Locale('ta'),
  ]) {
    testWidgets(
        'onboarding screen resolves strings for ${locale.toLanguageTag()}',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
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
        home: const OnboardingPage(),
      ));
      await tester.pump();
      final l10n = AppLocalizations(locale);
      expect(find.text(l10n.text('onboardingCropPlanning')), findsOneWidget);
      expect(find.text(l10n.text('skip')), findsOneWidget);
    });

    testWidgets(
        'localized catalog resolves core screen labels for ${locale.toLanguageTag()}',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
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
        home: Builder(builder: (context) {
          final l10n = AppLocalizations.of(context);
          return Scaffold(
            body: Column(children: [
              Text(l10n.text('noUpcomingEvents')),
              Text(l10n.text('weatherForecast')),
              Text(l10n.text('getStarted')),
              Text(l10n.text('mapYourField')),
              Text(l10n.text('yieldPrediction')),
            ]),
          );
        }),
      ));
      await tester.pump();
      final l10n = AppLocalizations(locale);
      for (final key in [
        'noUpcomingEvents',
        'weatherForecast',
        'getStarted',
        'mapYourField',
        'yieldPrediction',
      ]) {
        expect(find.text(l10n.text(key)), findsOneWidget);
      }
    });
  }
}
