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
    locale: const Locale('en'),
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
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
  testWidgets('mobile dashboard shows ten actions in five columns',
      (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        home: Scaffold(
          body: HomeQuickActions(
            existingActions: List.generate(
              9,
              (index) => HomeQuickAction(
                label: 'Action $index',
                icon: Icons.eco,
                color: Colors.green,
                onTap: () {},
              ),
            ),
            onOpenFeature: (_) {},
          ),
        ),
      ),
    );
    expect(find.text('My Greenhouses'), findsOneWidget);
    final first = tester.getTopLeft(find.text('Action 0'));
    final fifth = tester.getTopLeft(find.text('Action 4'));
    final sixth = tester.getTopLeft(find.text('Action 5'));
    expect(first.dy, fifth.dy);
    expect(sixth.dy, greaterThan(first.dy));
    expect(find.text('Mix Calculator'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'reference layout displays all available actions without a heading or toggle',
      (tester) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        home: Scaffold(
          body: HomeQuickActions(
            referenceLayout: true,
            existingActions: List.generate(
              9,
              (index) => HomeQuickAction(
                label: 'Action $index',
                icon: Icons.eco,
                color: Colors.green,
                onTap: () {},
              ),
            ),
            onOpenFeature: (_) {},
          ),
        ),
      ),
    );
    expect(find.text('Mix Calculator'), findsOneWidget);
    expect(find.text('Cost Analysis'), findsOneWidget);
    expect(find.text('Coming soon'), findsNothing);
    expect(find.text('Harvest Calendar'), findsOneWidget);
    expect(find.text('Log Harvest'), findsOneWidget);
    expect(find.text('Reminders'), findsOneWidget);
    expect(find.text('Quick Actions'), findsNothing);
    expect(find.text('View All'), findsNothing);
    expect(find.byKey(const Key('quick-actions-toggle')), findsNothing);
    expect(find.byType(InkWell), findsNWidgets(20));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'production primary actions omit Prices and keep every destination',
      (tester) async {
    final opened = <HomeFeatureDestination>[];
    final primaryOpened = <String>[];

    await tester.pumpWidget(
      _quickActions(opened: opened, existingOpened: primaryOpened),
    );
    await tester.pumpAndSettle();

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
      HomePrimaryDestination.values.map((value) => value.name).toList(),
    );
    expect(find.textContaining('Prices'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'desktop actions use eight compact columns across the available width',
      (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        home: Scaffold(
          body: HomeQuickActions(
            referenceLayout: true,
            existingActions: List.generate(
              9,
              (i) => HomeQuickAction(
                label: 'Action $i',
                icon: Icons.eco,
                color: Colors.green,
                onTap: () {},
              ),
            ),
            onOpenFeature: (_) {},
          ),
        ),
      ),
    );
    expect(
      tester.getTopLeft(find.text('Action 0')).dy,
      tester.getTopLeft(find.text('Action 7')).dy,
    );
    expect(
      tester.getTopLeft(find.text('Action 8')).dy,
      greaterThan(tester.getTopLeft(find.text('Action 0')).dy),
    );
    expect(
      tester
          .getSize(
            find
                .ancestor(
                  of: find.text('Action 0'),
                  matching: find.byType(SizedBox),
                )
                .first,
          )
          .height,
      lessThanOrEqualTo(118),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('existing and available actions dispatch without duplicates',
      (tester) async {
    final opened = <HomeFeatureDestination>[];
    final existingOpened = <String>[];

    await tester.pumpWidget(
      _quickActions(opened: opened, existingOpened: existingOpened),
    );
    await tester.pumpAndSettle();

    // Extra feature cards are hidden until the user expands Quick Actions.
    expect(find.text('Mix Calculator'), findsNothing);
    await tester.tap(find.byKey(const Key('quick-actions-toggle')));
    await tester.pumpAndSettle();

    expect(find.text('Create Task'), findsOneWidget);
    expect(find.text('Weather'), findsOneWidget);
    expect(find.text('Prices'), findsNothing);
    expect(find.text('Market Prices'), findsNothing);
    expect(find.text('Mix Calculator'), findsOneWidget);
    final inventoryAction = find.byKey(const Key('quick-action-inventory'));
    await tester.scrollUntilVisible(
      inventoryAction,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(inventoryAction, findsOneWidget);
    expect(find.text('Income Tracker'), findsOneWidget);
    expect(find.text('Cost Analysis'), findsOneWidget);
    expect(find.text('My Greenhouses'), findsOneWidget);
    expect(find.text('New Plan'), findsOneWidget);
    expect(find.text('Show less'), findsOneWidget);

    await tester.tap(find.text('Create Task'));
    await tester.tap(find.text('Weather'));
    await tester.tap(find.text('Mix Calculator'));
    await tester.ensureVisible(inventoryAction);
    await tester.pumpAndSettle();
    await tester.tap(inventoryAction);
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
      // The expanded grid may build off-screen cards lazily. Scroll to the
      // existing action key before querying its visible label and semantics.
      await tester.scrollUntilVisible(
        find.byKey(const Key('quick-action-newPlan')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('quick-action-newPlan')),
        findsOneWidget,
      );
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

      final newPlan = find.byKey(const Key('quick-action-newPlan'));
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

      final collapseToggle = find.byKey(const Key('quick-actions-toggle'));
      await tester.ensureVisible(collapseToggle);
      await tester.pumpAndSettle();
      await tester.tap(collapseToggle);
      await tester.pumpAndSettle();

      expect(find.text('View All'), findsOneWidget);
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
    expect(find.text('Cost Analysis'), findsNothing);
    await tester.tap(find.byKey(const Key('quick-actions-toggle')));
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
