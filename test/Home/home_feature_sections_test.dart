import 'dart:ui' show Tristate;

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/Home/widgets/home_feature_sections.dart';
import 'package:smart_gebere/features/greenhouse_designer/data/greenhouse_plan_repository.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/my_greenhouses_page.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

Widget _quickActions({
  required List<HomeFeatureDestination> opened,
  required List<String> existingOpened,
  bool largeText = false,
}) {
  return MaterialApp(
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: largeText ? const TextScaler.linear(1.6) : null,
      ),
      child: child!,
    ),
    home: Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: HomeQuickActions(
            existingActions: homePrimaryActions(
              l10n: AppLocalizations(const Locale('en')),
              onOpen: (destination) => existingOpened.add(destination.name),
            ),
            onOpenFeature: opened.add,
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets(
      'production primary actions omit Prices and keep every destination',
      (tester) async {
    final opened = <HomeFeatureDestination>[];
    final primaryOpened = <String>[];
    await tester.pumpWidget(
      _quickActions(opened: opened, existingOpened: primaryOpened),
    );
    final labels = [
      'Create Task',
      'Scan Disease',
      'Weather',
      'Knowledge',
      'AI Doctor',
      'Yield Prediction',
      'Field Map',
    ];
    for (final label in labels) {
      final action = find.text(label);
      expect(action, findsOneWidget);
      await tester.ensureVisible(action);
      await tester.tap(action);
    }
    expect(
      primaryOpened,
      HomePrimaryDestination.values.map((value) => value.name),
    );
    expect(find.textContaining('Prices'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('existing and available actions dispatch without duplicates',
      (tester) async {
    final opened = <HomeFeatureDestination>[];
    final existingOpened = <String>[];

    await tester.pumpWidget(
      _quickActions(opened: opened, existingOpened: existingOpened),
    );

    expect(find.text('Create Task'), findsOneWidget);
    expect(find.text('Weather'), findsOneWidget);
    expect(find.text('Prices'), findsNothing);
    expect(find.text('Market Prices'), findsNothing);
    expect(find.text('Mix Calculator'), findsOneWidget);
    expect(find.text('Inventory'), findsOneWidget);
    expect(find.text('Income Tracker'), findsOneWidget);
    expect(find.text('Cost Analysis'), findsOneWidget);
    expect(find.text('My Greenhouses'), findsOneWidget);
    expect(find.text('New Plan'), findsNothing);
    expect(find.text('Show all'), findsOneWidget);

    await tester.tap(find.text('Create Task'));
    await tester.tap(find.text('Weather'));
    await tester.tap(find.text('Mix Calculator'));
    await tester.tap(find.text('Inventory'));
    await tester.tap(find.text('Income Tracker'));
    await tester.tap(find.text('Cost Analysis'));
    expect(existingOpened, ['createTask', 'weather']);
    expect(opened, [
      HomeFeatureDestination.mixCalculator,
      HomeFeatureDestination.inventory,
      HomeFeatureDestination.incomeTracker,
      HomeFeatureDestination.costAnalysis,
    ]);
  });

  testWidgets('greenhouse quick action opens the production list and backs out',
      (tester) async {
    final firestore = FakeFirebaseFirestore();
    final repository = GreenhousePlanRepository(
      firestore: firestore,
      localStore: _EmptyPlanStore(),
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  const Text('Home Dashboard'),
                  HomeQuickActions(
                    existingActions: const [],
                    onOpenFeature: (destination) {
                      if (destination == HomeFeatureDestination.myGreenhouses) {
                        Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) => MyGreenhousesPage.forOwner(
                              null,
                              repository: repository,
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('My Greenhouses'));
    await tester.pumpAndSettle();

    expect(
      find.text('Sign in to manage your greenhouses'),
      findsOneWidget,
    );
    expect(find.text('Home Dashboard'), findsNothing);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('Home Dashboard'), findsOneWidget);
  });

  testWidgets('show all reveals disabled accessible cards and show less hides',
      (tester) async {
    final semantics = tester.ensureSemantics();

    try {
      final opened = <HomeFeatureDestination>[];
      final existingOpened = <String>[];

      await tester.pumpWidget(
        _quickActions(opened: opened, existingOpened: existingOpened),
      );

      await tester.tap(find.byKey(const Key('quick-actions-toggle')));
      await tester.pumpAndSettle();

      expect(find.text('Show less'), findsOneWidget);
      expect(find.textContaining('Prices'), findsNothing);
      expect(find.text('New Plan'), findsOneWidget);
      expect(find.text('Coming soon'), findsNWidgets(3));
      final newPlanSemantics = tester
          .getSemantics(find.byKey(const Key('quick-action-newPlan')))
          .getSemanticsData();

      expect(
        newPlanSemantics.label,
        'New Plan. Coming soon. Greenhouse setup is not available yet.',
      );
      expect(
        newPlanSemantics.flagsCollection.isEnabled,
        Tristate.isFalse,
      );
      expect(
        newPlanSemantics.hasAction(SemanticsAction.tap),
        isFalse,
      );

      final newPlan = find.text('New Plan');
      await tester.ensureVisible(newPlan);
      await tester.pumpAndSettle();
      await tester.tap(newPlan);

      expect(opened, isEmpty);

      final schedule = find.byKey(const Key('quick-action-fertilizerSchedule'));
      final scheduleSemantics =
          tester.getSemantics(schedule).getSemanticsData();
      expect(scheduleSemantics.flagsCollection.isEnabled, Tristate.isTrue);
      await tester.ensureVisible(schedule);
      await tester.pumpAndSettle();
      await tester.tap(schedule);
      expect(opened, [HomeFeatureDestination.fertilizerSchedule]);

      final inventory = find.byKey(const Key('quick-action-inventory'));
      expect(
        tester
            .getSemantics(inventory)
            .getSemanticsData()
            .flagsCollection
            .isEnabled,
        Tristate.isTrue,
      );

      final greenhousesSemantics = tester
          .getSemantics(find.byKey(const Key('quick-action-myGreenhouses')))
          .getSemanticsData();

      expect(greenhousesSemantics.label, 'My Greenhouses');
      expect(
        greenhousesSemantics.flagsCollection.isEnabled,
        Tristate.isTrue,
      );
      expect(
        greenhousesSemantics.hasAction(SemanticsAction.tap),
        isTrue,
      );

      await tester.tap(find.byKey(const Key('quick-actions-toggle')));
      await tester.pumpAndSettle();

      expect(find.text('Show all'), findsOneWidget);
      expect(find.text('New Plan'), findsNothing);
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('wraps compact cards on narrow screens with larger text',
      (tester) async {
    tester.view.physicalSize = const Size(320, 1200);
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final opened = <HomeFeatureDestination>[];
    final existingOpened = <String>[];

    await tester.pumpWidget(
      _quickActions(
        opened: opened,
        existingOpened: existingOpened,
        largeText: true,
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Cost Analysis'), findsOneWidget);

    final taskCard = tester.getRect(find.text('Create Task'));
    final weatherCard = tester.getRect(find.text('Scan Disease'));
    expect(taskCard.left, lessThan(weatherCard.left));
  });
}

class _EmptyPlanStore implements GreenhousePlanLocalStore {
  @override
  Future<List<GreenhousePlan>> load(String ownerUid) async => const [];

  @override
  Future<void> save(
    String ownerUid,
    List<GreenhousePlan> plans,
  ) async {}
}
