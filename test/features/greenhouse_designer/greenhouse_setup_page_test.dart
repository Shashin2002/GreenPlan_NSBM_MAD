import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/greenhouse_designer/data/greenhouse_plan_repository.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_designer_module.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_setup_page.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/unified_designer_dashboard.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

void main() {
  testWidgets('shows one header Back button and a full-width Next button',
      (tester) async {
    var backCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: GreenhouseSetupPage(
          onBack: () => backCount++,
          onContinue: (_) {},
        ),
      ),
    );

    expect(find.byTooltip('Back'), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsOneWidget);
    expect(find.text('Back'), findsNothing);
    await tester.tap(find.byKey(const Key('designer-wizard-back-button')));
    expect(backCount, 1);

    final next = tester.getRect(find.widgetWithText(FilledButton, 'Next'));
    expect(next.width, greaterThan(200));
  });

  testWidgets('retains a template or measurement draft in basic setup',
      (tester) async {
    const draft = GreenhouseSetupDraft(
      name: 'Tomato greenhouse — 12 × 6 m',
      lengthMeters: 12,
      widthMeters: 6,
      heightMeters: 3.4,
      budgetLkr: 186000,
      orientation: GreenhouseOrientation.northSouth,
      aisleWidthMeters: 0.8,
      tiers: 2,
      cropName: 'Tomato',
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: GreenhouseSetupPage(
          initialDraft: draft,
          onBack: () {},
          onContinue: (_) {},
        ),
      ),
    );

    expect(find.text('Tomato greenhouse — 12 × 6 m'), findsOneWidget);
    expect(find.text('12.0'), findsOneWidget);
    expect(find.text('6.0'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('plan-height')),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('3.4'), findsOneWidget);
    expect(find.text('0.8'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Tiers (Levels)'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('2'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Main Crop *'),
      -100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Tomato'), findsOneWidget);
  });

  testWidgets('system back walks wizard steps and preserves the setup draft',
      (tester) async {
    final moduleKey = GlobalKey<GreenhouseDesignerModuleState>();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: GreenhouseDesignerModule(
          key: moduleKey,
          ownerUid: 'owner-1',
          openCreateFlow: true,
          repository: GreenhousePlanRepository(
            firestore: FakeFirebaseFirestore(),
            localStore: _MemoryPlanStore(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(GreenhouseSetupPage), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('plan-name')),
      'Back-safe plan',
    );
    await tester.ensureVisible(find.text('Next'));
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Farm location'), findsOneWidget);

    expect(moduleKey.currentState!.handleSystemBack(), isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(GreenhouseSetupPage), findsOneWidget);
    expect(find.text('Back-safe plan'), findsOneWidget);

    expect(moduleKey.currentState!.handleSystemBack(), isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(UnifiedDesignerDashboard), findsOneWidget);
  });
}

class _MemoryPlanStore implements GreenhousePlanLocalStore {
  @override
  Future<List<GreenhousePlan>> load(String ownerUid) async => const [];

  @override
  Future<void> save(String ownerUid, List<GreenhousePlan> plans) async {}
}
