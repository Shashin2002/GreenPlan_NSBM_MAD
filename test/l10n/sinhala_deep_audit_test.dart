import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_gebere/Home/widgets/reference_dashboard.dart';
import 'package:smart_gebere/core/services/connectivity_service.dart';
import 'package:smart_gebere/features/ai_doctor/advisor_feature_routes.dart';
import 'package:smart_gebere/features/ai_doctor/widgets/advisor_welcome.dart';
import 'package:smart_gebere/features/crop_library/crop_library_page.dart';
import 'package:smart_gebere/features/finance/finance_forms.dart';
import 'package:smart_gebere/features/finance/finance_page.dart';
import 'package:smart_gebere/features/finance/finance_store.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_mix_calculation.dart';
import 'package:smart_gebere/features/growing_operations/presentation/fertilizer_mix_calculator_page.dart';
import 'package:smart_gebere/features/growing_operations/presentation/fertilizer_schedule_widgets.dart';
import 'package:smart_gebere/features/harvest/data/harvest_repository.dart';
import 'package:smart_gebere/features/privacy/privacy_page.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

Widget host(Widget child, {Locale locale = const Locale('si', 'LK')}) =>
    MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: child,
    );

String visibleText(WidgetTester tester) => tester
    .widgetList<Text>(find.byType(Text))
    .map((text) => text.data ?? text.textSpan?.toPlainText() ?? '')
    .join('\n');

void main() {
  final si = AppLocalizations(const Locale('si', 'LK'));
  final en = AppLocalizations(const Locale('en'));
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
      'built-in tool names and short display choices resolve in both languages',
      () {
    for (final source in [
      ...AdvisorTool.values.map(advisorToolLabel),
      'Fruits',
      'Leafy',
      'Herbs',
      'Spices',
      'All',
      'Other',
      'batch',
      'batches',
      'Step 1 of 2',
      'New Sale',
      'Edit Sale',
      'to dissolve',
      'of solution',
      'for the entered plants',
      'plants',
      'days',
      'progress',
      'View all',
      'Not set',
      'Recorded',
      'Sell Now',
      'Hold',
      'Wait for Better Price',
      'Loam',
      'Clay',
      'Sandy',
      'Silt',
      'Vertisol (Black Cotton)',
      'Nitosol (Red)',
    ]) {
      expect(en.catalogText(source), source);
      expect(
        si.catalogText(source),
        matches(RegExp(r'[\u0D80-\u0DFF]')),
        reason: source,
      );
    }
    expect(
      si.catalogText('An external AI sentence that is not application copy.'),
      'An external AI sentence that is not application copy.',
    );
  });

  for (final width in [320.0, 360.0]) {
    testWidgets(
        'crop filters switch English Sinhala English at ${width}px without changing crop data',
        (tester) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repository = HarvestRepository.instance;
      await repository.saveCustomCrop(name: 'My Crop Library', emoji: '🌱');
      final before = jsonEncode(
        (await repository.loadCropLibrary())
            .map((crop) => crop.toMap())
            .toList(),
      );
      for (final locale in [
        const Locale('en'),
        si.locale,
        const Locale('en'),
      ]) {
        final l10n = AppLocalizations(locale);
        await tester.pumpWidget(host(const CropLibraryPage(), locale: locale));
        await tester.pumpAndSettle();
        final leafy = find.text('🥬 ${l10n.catalogText('Leafy')}');
        await tester.ensureVisible(leafy);
        await tester.pumpAndSettle();
        await tester.tap(leafy);
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<ChoiceChip>(
                find.ancestor(of: leafy, matching: find.byType(ChoiceChip)),
              )
              .selected,
          isTrue,
        );
        expect(find.text(l10n.catalogText('Lettuce')), findsWidgets);
        expect(find.text('Tomato'), findsNothing);
        if (locale.languageCode == 'si') {
          expect(find.text('🥬 Leafy'), findsNothing);
          final other = find.text(l10n.catalogText('Other'));
          await tester.ensureVisible(other);
          await tester.pumpAndSettle();
          await tester.tap(other);
          await tester.pumpAndSettle();
          expect(find.text('My Crop Library'), findsWidgets);
        }
        expect(tester.takeException(), isNull);
      }
      expect(
        jsonEncode(
          (await repository.loadCropLibrary())
              .map((crop) => crop.toMap())
              .toList(),
        ),
        before,
      );
    });

    testWidgets(
        'Sinhala calculator small words and batch counters fit ${width}px',
        (tester) async {
      tester.view.physicalSize = Size(width, 850);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        host(
          const FertilizerMixCalculatorPage(
            isDevelopmentPreview: true,
            initialValues: FertilizerMixParameters(
              plantCount: 400,
              waterPerPlantMl: 250,
              concentrationGramsPerLitre: 2,
              tankCapacityLitres: 30,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final summary = find.byKey(const Key('batch-summary'));
      await tester.ensureVisible(summary);
      await tester.pumpAndSettle();
      final text = tester.widget<Text>(summary).data!;
      expect(text, contains('4'));
      expect(text, contains('3'));
      expect(
        text,
        isNot(matches(RegExp(r'\b(batch|batches|refill|refills)\b'))),
      );
      expect(visibleText(tester), isNot(contains('for the entered plants')));
      expect(visibleText(tester), isNot(contains('to dissolve')));
      expect(visibleText(tester), isNot(contains('of solution')));
      expect(tester.takeException(), isNull);
    });
  }

  for (final width in [320.0, 360.0]) {
    testWidgets('Home weather labels switch languages at ${width}px',
        (tester) async {
      tester.view.physicalSize = Size(width, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final locale in [
        const Locale('en'),
        si.locale,
        const Locale('en'),
      ]) {
        final label = AppLocalizations(locale).catalogText('Partly Cloudy');
        await tester.pumpWidget(
          host(
            Scaffold(
              body: ReferenceDashboard(
                displayName: 'Crop Library',
                greeting:
                    AppLocalizations(locale).catalogText('Good Afternoon'),
                temperature: '29°C',
                condition: 'Partly Cloudy',
                weatherData: null,
                onSettings: () {},
                onWeather: () {},
                onCrops: () {},
                actions: const SizedBox.shrink(),
              ),
            ),
            locale: locale,
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text(label), findsOneWidget);
        expect(find.text('Crop Library'), findsOneWidget);
        final weather = tester.widget<Text>(find.text(label));
        expect(weather.maxLines, locale.languageCode == 'si' ? 2 : 1);
        if (locale.languageCode == 'si') {
          expect(find.text('Partly Cloudy'), findsNothing);
        }
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets(
      'expanded batch details localize quantity descriptions and preserve numbers',
      (tester) async {
    final calculation = FertilizerMixCalculation.calculate(
      const FertilizerMixParameters(
        plantCount: 400,
        waterPerPlantMl: 250,
        concentrationGramsPerLitre: 2,
        tankCapacityLitres: 30,
      ),
    );
    await tester.pumpWidget(
      host(
        Scaffold(
          body: SingleChildScrollView(
            child: FeedingBatchSummary(calculation: calculation),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text(si.message('uiViewBatchDetails')));
    await tester.pumpAndSettle();
    expect(
      visibleText(tester),
      isNot(
        matches(RegExp(r'\b(batch|batches|water|fertilizer|refills)\b')),
      ),
    );
    expect(visibleText(tester), contains('30 L'));
    expect(visibleText(tester), contains('60 g'));
    expect(calculation.waterLitres, 100);
    expect(calculation.fertilizerGrams, 200);
    expect(tester.takeException(), isNull);
  });

  testWidgets('buyer form step caption is localized at 320px', (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = FinanceStore('deep-form');
    await store.load();
    addTearDown(store.dispose);
    await tester.pumpWidget(host(BuyerForm(store: store)));
    await tester.pumpAndSettle();
    expect(find.text(si.catalogText('Step 1 of 2')), findsOneWidget);
    expect(find.text('Step 1 of 2'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'sale details translate status while preserving farmer notes and buyer names',
      (tester) async {
    final store = FinanceStore('deep-sale');
    await store.load();
    await store.seedDemo();
    final sale = {
      ...store.sales.first,
      'crop': 'Farmer Crop',
      'notes': 'Could not load Crop Library',
      'date': DateTime.now().toIso8601String(),
    };
    final buyer = {
      ...store.buyers.first,
      'id': sale['buyerId'],
      'name': 'Crop Library',
    };
    await store.commit(newSales: [sale], newBuyers: [buyer]);
    addTearDown(store.dispose);
    await tester.pumpWidget(
      host(
        const FinancePage(
          owner: 'deep-sale',
          initialView: FinanceView.income,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final transaction = find.textContaining('Farmer Crop').first;
    await tester.scrollUntilVisible(
      transaction,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(transaction);
    await tester.pumpAndSettle();
    await tester.tap(transaction);
    await tester.pumpAndSettle();
    final content = visibleText(tester);
    expect(content, contains('Could not load Crop Library'));
    expect(content, contains('Crop Library'));
    expect(content, contains(si.catalogText(sale['status'].toString())));
    final reloaded = FinanceStore('deep-sale');
    await reloaded.load();
    expect(reloaded.sales.single['notes'], sale['notes']);
    expect(reloaded.sales.single['status'], sale['status']);
    reloaded.dispose();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'privacy dialog translates app copy and keeps the contact address',
      (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<ConnectivityService>.value(
        value: ConnectivityService(),
        child: host(const PrivacyPage()),
      ),
    );
    await tester.pumpAndSettle();
    final action = find.text(si.privacyPolicy);
    await tester.scrollUntilVisible(
      action,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(action);
    await tester.pumpAndSettle();
    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(find.textContaining('privacy@smartgebere.com'), findsOneWidget);
    expect(find.textContaining('අප රැස් කරන තොරතුරු'), findsOneWidget);
    expect(find.textContaining('Information We Collect'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
