import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/designer_style.dart';
import 'package:smart_gebere/features/knowledge_base/data/sri_lanka_knowledge_articles.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/settings/app_settings.dart';

Map<String, dynamic> catalog(String language) =>
    jsonDecode(File('lib/l10n/app_$language.arb').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every English message has Sinhala and matching placeholders', () {
    final english = catalog('en');
    final sinhala = catalog('si');
    final placeholders = RegExp(r'\{(\w+)\}');
    final keys = english.keys.where((key) => !key.startsWith('@')).toSet();
    expect(sinhala.keys.where((key) => !key.startsWith('@')).toSet(), keys);
    final l10n = AppLocalizations(const Locale('si', 'LK'));
    const unchanged = {
      'appName',
      'languageEnglish',
      'languageAfanOromo',
      'languageSinhala',
      'languageTamil',
      'languageAmharic',
      'period',
      'squareMeters',
      'appVersionSubtitle',
      'uiEN',
      'uiGreen',
      'uiPlan',
      'hectaresAbbrev',
      'yieldKgRange',
      'cropPriceHistory',
      'sellRecommendationFor',
      'uiKg',
      'uiKgd39e93',
      'uiKgKg',
      'uiROI',
      'uiROI9c5c6c',
      'exportLabelValue', // Only two dynamic values and punctuation.
    };
    for (final key in keys) {
      final source = english[key] as String;
      final translation = sinhala[key] as String;
      expect(translation.trim(), isNotEmpty, reason: key);
      expect(
        placeholders.allMatches(translation).map((m) => m[1]).toSet(),
        placeholders.allMatches(source).map((m) => m[1]).toSet(),
        reason: key,
      );
      if (!unchanged.contains(key)) {
        expect(translation, matches(RegExp(r'[\u0D80-\u0DFF]')), reason: key);
      }
      expect(l10n.message(key), isNotEmpty, reason: 'Runtime lookup: $key');
    }
  });

  test('dynamic user text is inserted verbatim in a full Sinhala message', () {
    final l10n = AppLocalizations(const Locale('si', 'LK'));
    const userText = 'My English crop / tomato 123';
    final message =
        l10n.message('uiDeleteThisCannotBeUndone', {'value0': userText});
    expect(message, contains(userText));
    expect(message, matches(RegExp(r'[\u0D80-\u0DFF]')));
  });

  test('every built-in farming article has complete Sinhala copy and links',
      () {
    final l10n = AppLocalizations(const Locale('si', 'LK'));
    final english = AppLocalizations(const Locale('en'));
    final links = RegExp(r'https?://[^)\s]+');
    for (final article in SriLankaKnowledgeArticles.all) {
      for (final source in [
        article.titleEn,
        article.summaryEn,
        article.contentEn,
      ]) {
        final translated = l10n.catalogText(source);
        expect(translated, isNot(source), reason: article.id);
        expect(translated, matches(RegExp(r'[\u0D80-\u0DFF]')));
        expect(english.catalogText(source), source);
        expect(
          links.allMatches(translated).map((m) => m[0]).toSet(),
          links.allMatches(source).map((m) => m[0]).toSet(),
        );
      }
    }
    const external = 'An external response that must remain verbatim.';
    expect(l10n.catalogText(external), external);
    expect(l10n.validationText(null), isNull);
    expect(
      l10n.validationText('Enter water per plant.'),
      matches(RegExp(r'[\u0D80-\u0DFF]')),
    );
  });

  testWidgets('English → Sinhala → English rebuilds and persists at 320px',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final settings = await AppSettings.load();
    addTearDown(settings.dispose);
    await tester.pumpWidget(
      ListenableBuilder(
        listenable: settings,
        builder: (context, child) => MaterialApp(
          locale: settings.locale,
          supportedLocales: const [Locale('en'), Locale('si', 'LK')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Builder(
            builder: (context) {
              final l10n = AppLocalizations.of(context);
              return Scaffold(
                body: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        DropdownButton<Locale>(
                          value: settings.locale,
                          onChanged: (locale) => settings.setLocale(locale!),
                          items: [
                            DropdownMenuItem(
                              value: const Locale('en'),
                              child: Text(l10n.languageEnglish),
                            ),
                            DropdownMenuItem(
                              value: const Locale('si', 'LK'),
                              child: Text(l10n.languageSinhala),
                            ),
                          ],
                        ),
                        Text(l10n.text('myGreenhouses')),
                        const DesignerSteps(current: 1),
                        DesignerActions(
                          onBack: () {},
                          onNext: () {},
                          label: l10n.text('saveChanges'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(AppLocalizations(const Locale('en')).text('myGreenhouses')),
      findsOneWidget,
    );
    await tester.tap(find.byType(DropdownButton<Locale>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('සිංහල').last);
    await tester.pumpAndSettle();
    expect(
      find.text(
        AppLocalizations(const Locale('si', 'LK')).text('myGreenhouses'),
      ),
      findsOneWidget,
    );
    expect((await AppSettings.load()).locale, const Locale('si', 'LK'));
    expect(
      tester.takeException(),
      isNull,
      reason: 'Sinhala must fit the narrow layout',
    );
    await tester.tap(find.byType(DropdownButton<Locale>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English').last);
    await tester.pumpAndSettle();
    expect(
      find.text(AppLocalizations(const Locale('en')).text('myGreenhouses')),
      findsOneWidget,
    );
    expect((await AppSettings.load()).locale, const Locale('en'));
    expect(tester.takeException(), isNull);
  });
}
