import 'dart:async';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/greenhouse_designer/data/greenhouse_plan_repository.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/my_greenhouses_page.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows an honest empty state and keeps create available',
      (tester) async {
    final firestore = FakeFirebaseFirestore();
    final repository = _repository(firestore);
    await _pumpPage(tester, repository: repository);
    await _settle(tester);

    expect(find.text('My Greenhouses'), findsOneWidget);
    expect(find.text('No greenhouses yet'), findsOneWidget);
    expect(find.text('Create greenhouse'), findsOneWidget);
    expect(find.text('Tomato'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('search and lifecycle filter combine and update counts',
      (tester) async {
    final firestore = FakeFirebaseFirestore();
    final repository = _repository(firestore);
    await _seed(firestore, [
      _plan(
        id: 'north',
        name: 'North greenhouse',
        activeCrop: _crop(),
        lifecycle: GreenhousePlanLifecycle.completed,
      ),
      _plan(id: 'south', name: 'South greenhouse'),
    ]);
    await _pumpPage(tester, repository: repository);
    await _settle(tester);

    expect(find.text('All (2)'), findsOneWidget);
    expect(find.text('Drafts (1)'), findsOneWidget);
    expect(find.text('Completed (1)'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '  NORTH ');
    await tester.pumpAndSettle();
    expect(find.text('North greenhouse'), findsOneWidget);
    expect(find.text('South greenhouse'), findsNothing);
    expect(find.text('All (1)'), findsOneWidget);

    await tester.tap(find.text('Drafts (0)'));
    await tester.pumpAndSettle();
    expect(find.text('No greenhouses in this category'), findsOneWidget);
  });

  testWidgets('create opens the existing Designer setup flow', (tester) async {
    final firestore = FakeFirebaseFirestore();
    final repository = _repository(firestore);
    await _pumpPage(tester, repository: repository);
    await _settle(tester);

    await tester.tap(find.text('Create greenhouse'));
    await tester.pumpAndSettle();

    expect(find.text('Basic setup · 1 of 4'), findsOneWidget);
  });

  testWidgets('selecting a plan opens that plan dashboard', (tester) async {
    final firestore = FakeFirebaseFirestore();
    final repository = _repository(firestore);
    await _seed(firestore, [
      _plan(id: 'north', name: 'North greenhouse'),
      _plan(id: 'south', name: 'South greenhouse'),
    ]);
    await _pumpPage(tester, repository: repository);
    await _settle(tester);

    await tester.tap(find.text('South greenhouse'));
    await tester.pumpAndSettle();

    expect(find.text('Greenhouse dashboard'), findsOneWidget);
    expect(find.text('South greenhouse'), findsOneWidget);
    expect(find.text('North greenhouse'), findsNothing);
  });

  testWidgets('cancelled deletion keeps the selected plan', (tester) async {
    final firestore = FakeFirebaseFirestore();
    final repository = _repository(firestore);
    await _seed(firestore, [_plan(id: 'north', name: 'North greenhouse')]);
    await _pumpPage(tester, repository: repository);
    await _settle(tester);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete Plan'));
    await tester.pumpAndSettle();
    expect(
      find.text('Delete “North greenhouse”? This cannot be undone.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('North greenhouse'), findsOneWidget);
    final stored = await firestore.collection('Farmers').doc('owner-1').get();
    expect(stored.data()!['greenhousePlans'], hasLength(1));
  });

  testWidgets('confirmed deletion removes only the selected plan',
      (tester) async {
    final firestore = FakeFirebaseFirestore();
    final repository = _repository(firestore);
    await _seed(firestore, [
      _plan(id: 'north', name: 'North greenhouse'),
      _plan(id: 'south', name: 'South greenhouse'),
    ]);
    await _pumpPage(tester, repository: repository);
    await _settle(tester);

    await tester.tap(find.byIcon(Icons.more_vert).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete Plan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('North greenhouse'), findsNothing);
    expect(find.text('South greenhouse'), findsOneWidget);
    final stored = await firestore.collection('Farmers').doc('owner-1').get();
    expect(stored.data()!['greenhousePlans'] as List, hasLength(1));
  });

  testWidgets('only loads plans belonging to the supplied owner',
      (tester) async {
    final firestore = FakeFirebaseFirestore();
    final repository = _repository(firestore);
    await _seed(
      firestore,
      [
        _plan(id: 'owner-a-plan', ownerUid: 'owner-a', name: 'My greenhouse'),
      ],
      ownerUid: 'owner-a',
    );
    await _seed(
      firestore,
      [
        _plan(
          id: 'owner-b-plan',
          ownerUid: 'owner-b',
          name: 'Other greenhouse',
        ),
      ],
      ownerUid: 'owner-b',
    );
    await _pumpPage(
      tester,
      repository: repository,
      ownerUid: 'owner-a',
    );
    await _settle(tester);

    expect(find.text('My greenhouse'), findsOneWidget);
    expect(find.text('Other greenhouse'), findsNothing);
  });

  testWidgets("unauthenticated page cannot display another owner's plans",
      (tester) async {
    final firestore = FakeFirebaseFirestore();
    await firestore.collection('Farmers').doc('someone-else').set({
      'greenhousePlans': [
        _plan(
          id: 'private-plan',
          ownerUid: 'someone-else',
          name: 'Private greenhouse',
        ).toJson(),
      ],
    });
    final repository = _repository(firestore);

    await _pumpPage(
      tester,
      repository: repository,
      ownerUid: '',
    );
    await _settle(tester);

    expect(find.text('Sign in to manage your greenhouses'), findsOneWidget);
    expect(find.text('Private greenhouse'), findsNothing);
  });

  testWidgets('plans without crops do not invent crop progress',
      (tester) async {
    final firestore = FakeFirebaseFirestore();
    final repository = _repository(firestore);
    await _seed(firestore, [
      _plan(id: 'planned', name: 'Planned greenhouse'),
    ]);
    await _pumpPage(tester, repository: repository);
    await _settle(tester);

    expect(
      find.text('No active crop · Add a crop to start tracking'),
      findsOneWidget,
    );
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('ended crop cycles are not shown as active progress',
      (tester) async {
    final firestore = FakeFirebaseFirestore();
    final repository = _repository(firestore);
    await _seed(firestore, [
      _plan(
        id: 'ended',
        name: 'Harvested greenhouse',
        activeCrop: GreenhouseCropCycle(
          name: 'Tomato',
          plantedAt: DateTime.now().subtract(const Duration(days: 50)),
          durationDays: 40,
          endedAt: DateTime.now(),
        ),
      ),
    ]);
    await _pumpPage(tester, repository: repository);
    await _settle(tester);

    expect(find.text('Draft'), findsOneWidget);
    expect(find.text('Tomato'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('long greenhouse names do not overflow a narrow viewport',
      (tester) async {
    final firestore = FakeFirebaseFirestore();
    final repository = _repository(firestore);
    await _seed(firestore, [
      _plan(
        id: 'long',
        name: 'A very long greenhouse name that should wrap safely on mobile',
      ),
    ]);
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpPage(tester, repository: repository);
    await _settle(tester);

    expect(tester.takeException(), isNull);
  });

  testWidgets('load failures are distinct from an empty collection',
      (tester) async {
    final repository = GreenhousePlanRepository(
      firestore: FakeFirebaseFirestore(),
      localStore: _FailingPlanStore(),
    );
    await _pumpPage(tester, repository: repository);
    await _settle(tester);

    expect(find.text('Unable to load greenhouses'), findsOneWidget);
    expect(find.text('No greenhouses yet'), findsNothing);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('shows a loading state until the saved plans are available',
      (tester) async {
    final store = _DelayedPlanStore();
    final repository = GreenhousePlanRepository(
      firestore: FakeFirebaseFirestore(),
      localStore: store,
    );
    await _pumpPage(tester, repository: repository);
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    store.completer.complete(const []);
    await _settle(tester);
    expect(find.text('No greenhouses yet'), findsOneWidget);
  });
}

Future<void> _pumpPage(
  WidgetTester tester, {
  required GreenhousePlanRepository repository,
  String ownerUid = 'owner-1',
}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: MyGreenhousesPage(
        ownerUid: ownerUid,
        repository: repository,
      ),
    ),
  );
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pumpAndSettle();
}

GreenhousePlanRepository _repository(FakeFirebaseFirestore firestore) =>
    GreenhousePlanRepository(
      firestore: firestore,
      localStore: _MemoryPlanStore(),
    );

Future<void> _seed(
  FakeFirebaseFirestore firestore,
  List<GreenhousePlan> plans, {
  String ownerUid = 'owner-1',
}) async {
  await firestore.collection('Farmers').doc(ownerUid).set({
    'greenhousePlans': plans.map((plan) => plan.toJson()).toList(),
  });
}

GreenhouseCropCycle _crop() => GreenhouseCropCycle(
      name: 'Tomato',
      plantedAt: DateTime.now().subtract(const Duration(days: 3)),
      durationDays: 60,
    );

GreenhousePlan _plan({
  required String id,
  required String name,
  String ownerUid = 'owner-1',
  GreenhouseCropCycle? activeCrop,
  GreenhousePlanLifecycle lifecycle = GreenhousePlanLifecycle.draft,
}) {
  final now = DateTime(2026, 6);
  return GreenhousePlan(
    id: id,
    ownerUid: ownerUid,
    name: name,
    lengthMeters: 12,
    widthMeters: 6,
    heightMeters: 2,
    budgetLkr: 250000,
    orientation: GreenhouseOrientation.northSouth,
    irrigationMethod: GreenhouseIrrigationMethod.drip,
    layout: const GreenhouseLayout(
      rows: 8,
      columns: 18,
      tiers: 2,
      plantSpacingMeters: 0.5,
      rowSpacingMeters: 0.75,
    ),
    location: const GreenhouseFarmLocation(
      latitude: 6.9271,
      longitude: 79.8612,
      climateZone: GreenhouseClimateZone.tropical,
      waterSource: GreenhouseWaterSource.well,
    ),
    createdAt: now,
    updatedAt: now,
    activeCrop: activeCrop,
    lifecycle: lifecycle,
  );
}

class _MemoryPlanStore implements GreenhousePlanLocalStore {
  final Map<String, List<GreenhousePlan>> _plansByOwner = {};

  @override
  Future<List<GreenhousePlan>> load(String ownerUid) async =>
      List<GreenhousePlan>.of(_plansByOwner[ownerUid] ?? const []);

  @override
  Future<void> save(String ownerUid, List<GreenhousePlan> plans) async {
    _plansByOwner[ownerUid] = List<GreenhousePlan>.of(plans);
  }
}

class _FailingPlanStore extends _MemoryPlanStore {
  @override
  Future<List<GreenhousePlan>> load(String ownerUid) async {
    throw const FormatException('Test read failure');
  }
}

class _DelayedPlanStore extends _MemoryPlanStore {
  final completer = Completer<List<GreenhousePlan>>();

  @override
  Future<List<GreenhousePlan>> load(String ownerUid) => completer.future;
}
