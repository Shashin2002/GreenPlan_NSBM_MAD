import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_gebere/Home/widgets/home_feature_sections.dart';
import 'package:smart_gebere/features/finance/finance_forms.dart';
import 'package:smart_gebere/features/finance/finance_page.dart';
import 'package:smart_gebere/features/finance/finance_store.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_design_page.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_materials_page.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_setup_page.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_mix_calculation.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_recipe.dart';
import 'package:smart_gebere/features/growing_operations/presentation/fertilizer_mixing_timer_page.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

Widget _host(Widget child, {double scale = 1}) => MaterialApp(
      locale: const Locale('si', 'LK'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: child,
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final width in [320.0, 360.0]) {
    testWidgets('Sinhala designer forms fit ${width}px with keyboard',
        (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      tester.view.viewInsets = const FakeViewPadding(bottom: 240);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      for (final page in <Widget>[
        GreenhouseSetupPage(onBack: () {}, onContinue: (_) {}),
        GreenhouseDesignPage(plan: _plan(), onBack: () {}, onContinue: (_) {}),
        GreenhouseMaterialsPage(plan: _plan(), onBack: () {}, onSave: (_) {}),
      ]) {
        await tester.pumpWidget(_host(page));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '${page.runtimeType}');
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });
  }

  testWidgets('Sinhala finance views and forms fit a 320px screen',
      (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = FinanceStore('sinhala-layout');
    await store.load();
    await store.seedDemo();
    addTearDown(store.dispose);
    for (final page in <Widget>[
      for (final view in FinanceView.values)
        FinancePage(
          owner: 'sinhala-layout',
          embedded: true,
          singleView: true,
          initialView: view,
        ),
      BuyerForm(store: store),
      SaleForm(store: store, sale: store.sales.first),
    ]) {
      await tester.pumpWidget(_host(page));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '${page.runtimeType}');
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('Sinhala Home labels retain their navigation destinations',
      (tester) async {
    tester.view.physicalSize = const Size(320, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    HomeFeatureDestination? opened;
    final l10n = AppLocalizations(const Locale('si', 'LK'));
    await tester.pumpWidget(
      _host(
        Scaffold(
          body: SingleChildScrollView(
            child: HomeQuickActions(
              existingActions: homePrimaryActions(l10n: l10n, onOpen: (_) {}),
              onOpenFeature: (destination) => opened = destination,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(l10n.text('myGreenhouses')), findsOneWidget);
    await tester.tap(find.byKey(const Key('quick-action-myGreenhouses')));
    expect(opened, HomeFeatureDestination.myGreenhouses);
    await tester.tap(find.byKey(const Key('quick-actions-toggle')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.catalogText('New Plan')), findsOneWidget);
    expect(find.text('New Plan'), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('quick-action-newPlan')));
    await tester.pumpAndSettle();
    final newPlan = find.byKey(const Key('quick-action-newPlan'));
    final newPlanTap =
        find.descendant(of: newPlan, matching: find.byType(InkWell));
    expect(tester.widget<InkWell>(newPlanTap).onTap, isNull);
    await tester.tap(newPlanTap);
    await tester.pumpAndSettle();
    expect(opened, HomeFeatureDestination.myGreenhouses);
    final library = find.byKey(const Key('quick-action-cropLibrary'));
    await tester.ensureVisible(library);
    await tester.pumpAndSettle();
    await tester.tap(library);
    await tester.pumpAndSettle();
    expect(opened, HomeFeatureDestination.cropLibrary);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Sinhala finance filters retain canonical values',
      (tester) async {
    tester.view.physicalSize = const Size(360, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = FinanceStore('sinhala-filters');
    await store.load();
    await store.seedDemo();
    addTearDown(store.dispose);
    final l10n = AppLocalizations(const Locale('si', 'LK'));
    await tester.pumpWidget(
      _host(const FinancePage(owner: 'sinhala-filters', embedded: true)),
    );
    await tester.pumpAndSettle();
    final month =
        find.widgetWithText(ChoiceChip, l10n.catalogText('This month'));
    await tester.ensureVisible(month);
    await tester.tap(month);
    await tester.pumpAndSettle();
    expect(tester.widget<ChoiceChip>(month).selected, isTrue);
    for (final label in ['Income', 'Costs', 'Analytics']) {
      final tab = find.widgetWithText(ChoiceChip, l10n.catalogText(label));
      await tester.scrollUntilVisible(
        tab,
        -150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(tab);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        tab,
        -150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(tester.widget<ChoiceChip>(tab).selected, isTrue);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Sinhala mixing timer fits narrow screens with larger text',
      (tester) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      _host(
        FertilizerMixingTimerPage(
          product: FertilizerProduct.npk202020,
          secondsPerBatch: 60,
          calculation: FertilizerMixCalculation.calculate(
            const FertilizerMixParameters(
              plantCount: 288,
              waterPerPlantMl: 250,
              concentrationGramsPerLitre: 2,
              tankCapacityLitres: 100,
            ),
          ),
        ),
        scale: 1.3,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

GreenhousePlan _plan() => GreenhousePlan(
      id: 'plan-1',
      ownerUid: 'owner-1',
      name: 'Tomato Greenhouse',
      lengthMeters: 12,
      widthMeters: 6,
      heightMeters: 3.4,
      budgetLkr: 186000,
      aisleWidthMeters: .8,
      templateId: 'Tomato',
      orientation: GreenhouseOrientation.northSouth,
      irrigationMethod: GreenhouseIrrigationMethod.drip,
      layout: const GreenhouseLayout(
        rows: 18,
        columns: 8,
        tiers: 2,
        plantSpacingMeters: .45,
        rowSpacingMeters: .65,
      ),
      location: const GreenhouseFarmLocation(
        latitude: 6.9271,
        longitude: 79.8612,
        climateZone: GreenhouseClimateZone.tropical,
        waterSource: GreenhouseWaterSource.well,
      ),
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );
