import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_design_page.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_materials_page.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_plan_success_page.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_setup_page.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

void main() {
  testWidgets('each creation step exposes one header Back button',
      (tester) async {
    var successBackPressed = false;
    final steps = <Widget>[
      GreenhouseSetupPage(onBack: () {}, onContinue: (_) {}),
      GreenhouseDesignPage(plan: _plan(), onBack: () {}, onContinue: (_) {}),
      GreenhouseMaterialsPage(plan: _plan(), onBack: () {}, onSave: (_) {}),
      GreenhousePlanSuccessPage(
        plan: _plan(),
        onBack: () => successBackPressed = true,
        onDetails: () {},
        onAnother: () {},
      ),
    ];

    for (final step in steps) {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [AppLocalizations.delegate],
          supportedLocales: AppLocalizations.supportedLocales,
          home: step,
        ),
      );

      expect(
        find.byKey(const Key('designer-wizard-back-button')),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      expect(find.text('Back'), findsNothing);
    }

    await tester.tap(find.byKey(const Key('designer-wizard-back-button')));
    expect(successBackPressed, isTrue);
  });

  for (final width in [320.0, 390.0, 768.0]) {
    testWidgets('wizard forms fit a $width viewport with keyboard open',
        (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      tester.view.viewInsets = const FakeViewPadding(bottom: 240);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [AppLocalizations.delegate],
          supportedLocales: AppLocalizations.supportedLocales,
          home: GreenhouseSetupPage(onBack: () {}, onContinue: (_) {}),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getBottomRight(find.text('Next')).dy, lessThan(560));
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [AppLocalizations.delegate],
          supportedLocales: AppLocalizations.supportedLocales,
          home: GreenhouseDesignPage(
            plan: _plan(),
            onBack: () {},
            onContinue: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getBottomRight(find.text('Next')).dy, lessThan(560));
    });
  }

  testWidgets('edited layout updates count and passes its values to review',
      (tester) async {
    GreenhousePlan? updated;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: GreenhouseDesignPage(
          plan: _plan(),
          onBack: () {},
          onContinue: (plan) => updated = plan,
        ),
      ),
    );
    for (final field in [('layout-rows', '7'), ('layout-columns', '9')]) {
      final finder = find.byKey(Key(field.$1));
      await tester.scrollUntilVisible(
        finder,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(finder, field.$2);
      await tester.pump();
    }
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(updated?.layout.rows, 7);
    expect(updated?.layout.columns, 9);
    expect(updated?.layout.plantCount, 126);
    expect(updated?.location.latitude, 6.9271);
    expect(tester.takeException(), isNull);
  });

  testWidgets('review separates the planning budget from unpriced BOM',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: GreenhouseMaterialsPage(
          plan: _plan(),
          onBack: () {},
          onSave: (_) {},
        ),
      ),
    );
    await tester.scrollUntilVisible(
      find.text('Pricing needed'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Pricing needed'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Your planning budget: Rs. 186000'),
      80,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Your planning budget: Rs. 186000'), findsOneWidget);
    expect(tester.takeException(), isNull);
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
