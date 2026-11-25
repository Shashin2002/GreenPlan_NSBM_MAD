import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/l10n/fallback_localizations.dart';
import 'package:smart_gebere/onboarding/onboarding_page.dart';

void main() {
  test('all ARB source catalogs are valid JSON', () {
    final arbFiles = Directory('lib/l10n')
        .listSync()
        .whereType<File>()
        .where((file) => file.path.endsWith('.arb'));

    for (final file in arbFiles) {
      final catalog = jsonDecode(file.readAsStringSync());
      expect(catalog, isA<Map<String, dynamic>>(), reason: file.path);
    }
  });

  test('language selector labels are native and fully translated', () {
    for (final locale in <Locale>[
      const Locale('en'),
      const Locale('si', 'LK'),
      const Locale('ta'),
    ]) {
      final l10n = AppLocalizations(locale);
      expect(l10n.languageEnglish, 'English');
      expect(l10n.languageSinhala, 'සිංහල');
      expect(l10n.languageTamil, 'தமிழ்');
      expect(l10n.text('languageTamil'), isNot('languageTamil'));
      for (final key in [
        'getStarted',
        'planGrowHarvest',
        'welcomeBack',
        'loginDescription',
        'logIn',
        'rememberMe',
        'forgotPassword',
        'createAnAccount',
        'verificationCodeSent',
        'verify',
      ]) {
        final value = l10n.text(key);
        expect(value, isNotEmpty, reason: '$key for ${locale.toLanguageTag()}');
        expect(value, isNot(key), reason: '$key for ${locale.toLanguageTag()}');
        expect(
          value,
          isNot(contains(RegExp(r'\?{3,}'))),
          reason: '$key for ${locale.toLanguageTag()}',
        );
      }
    }
  });

  test(
    'GreenPlan branding and measurement labels resolve in supported locales',
    () {
      for (final locale in AppLocalizations.supportedLocales) {
        final l10n = AppLocalizations(locale);
        expect(l10n.text('appName'), contains('GreenPlan'));
        expect(l10n.text('welcomeToApp'), contains('GreenPlan'));
        expect(() => l10n.text('timad'), throwsA(isA<StateError>()));
        expect(l10n.text('hectares'), isNotEmpty);
        expect(l10n.text('acres'), isNotEmpty);
      }
    },
  );

  test('unknown localization keys fail explicitly instead of leaking', () {
    expect(
      () => AppLocalizations(const Locale('en')).text('missingKey'),
      throwsA(isA<StateError>()),
    );
  });

  test('English crop planning onboarding subtitle refers to Sri Lanka', () {
    final subtitle =
        AppLocalizations(const Locale('en')).text('onboardingCropPlanningDesc');

    expect(
      subtitle,
      'Get AI-powered crop recommendations based on your location, soil type, and weather conditions in Sri Lanka.',
    );
    expect(subtitle, isNot(contains('Ethiopia')));
  });

  test('settings labels are translated in Sinhala and Tamil', () {
    final english = AppLocalizations(const Locale('en'));
    for (final locale in <Locale>[
      const Locale('si', 'LK'),
      const Locale('ta'),
    ]) {
      final localized = AppLocalizations(locale);
      for (final key in [
        'customizeExperience',
        'account',
        'manageYourProfile',
        'aiLanguage',
        'languageForAiResponses',
        'notifications',
        'dataStorage',
        'offlineMode',
        'clear',
        'cacheCleared',
        'signOut',
        'confirmSignOut',
      ]) {
        expect(
          localized.text(key),
          isNot(english.text(key)),
          reason: '$key for ${locale.toLanguageTag()}',
        );
      }
    }
  });

  test('placeholder names remain consistent across supported locales', () {
    final keys = [
      'countrySemantics',
      'phoneNumberClearedAfterCountryChange',
      'resendCodeIn',
    ];
    final locales = <Locale>[
      const Locale('en'),
      const Locale('si', 'LK'),
      const Locale('ta'),
    ];
    final placeholders = RegExp(r'\{([^}]+)\}');

    for (final key in keys) {
      final expected = placeholders
          .allMatches(AppLocalizations(locales.first).text(key))
          .map((match) => match.group(1))
          .toSet();
      for (final locale in locales.skip(1)) {
        expect(
          placeholders
              .allMatches(AppLocalizations(locale).text(key))
              .map((match) => match.group(1))
              .toSet(),
          expected,
          reason: '$key for ${locale.toLanguageTag()}',
        );
      }
    }
  });

  test('all supported locale catalogs have identical keys', () {
    final locales = <Locale>[
      const Locale('en'),
      const Locale('si', 'LK'),
      const Locale('ta'),
    ];
    final expected = AppLocalizations.keysFor(locales.first);
    for (final locale in locales.skip(1)) {
      expect(
        AppLocalizations.keysFor(locale),
        expected,
        reason:
            '${locale.toLanguageTag()} has a different localization key set',
      );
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
          home: const OnboardingPage(),
        ),
      );
      await tester.pump();
      final l10n = AppLocalizations(locale);
      expect(find.text(l10n.text('onboardingCropPlanning')), findsOneWidget);
      expect(find.text(l10n.text('skip')), findsOneWidget);
    });

    testWidgets(
        'localized catalog resolves core screen labels for ${locale.toLanguageTag()}',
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
          home: Builder(
            builder: (context) {
              final l10n = AppLocalizations.of(context);
              return Scaffold(
                body: Column(
                  children: [
                    Text(l10n.text('noUpcomingEvents')),
                    Text(l10n.text('weatherForecast')),
                    Text(l10n.text('getStarted')),
                    Text(l10n.text('mapYourField')),
                    Text(l10n.text('yieldPrediction')),
                  ],
                ),
              );
            },
          ),
        ),
      );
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
