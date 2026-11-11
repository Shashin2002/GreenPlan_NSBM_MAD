import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_gebere/features/greenhouse_designer/data/greenhouse_plan_repository.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';

void main() {
  setUpAll(() {
    registerFallbackValue(const Duration(seconds: 30));
  });

  group('GreenhousePlanRepository', () {
    test('saves cloud-safe plans and preserves other farmer document fields',
        () async {
      final firestore = FakeFirebaseFirestore();
      final localStore = _MemoryPlanStore();
      final repository = GreenhousePlanRepository(
        firestore: firestore,
        localStore: localStore,
      );
      await firestore.collection('Farmers').doc('owner-1').set({
        'farmName': 'Existing farmer record',
        'crops': ['Tomato'],
      });
      final plan = _plan().copyWith(landPhotoPreviewBase64: 'local-only-photo');

      final result = await repository.savePlan('owner-1', plan);
      final document =
          await firestore.collection('Farmers').doc('owner-1').get();
      final cloudPlan =
          (document.data()!['greenhousePlans'] as List).single as Map;
      final localPlans = await localStore.load('owner-1');

      expect(result.cloudSynced, isTrue);
      expect(document.data()!['farmName'], 'Existing farmer record');
      expect(document.data()!['crops'], ['Tomato']);
      expect(cloudPlan.containsKey('landPhotoPreviewBase64'), isFalse);
      expect(localPlans.single.landPhotoPreviewBase64, 'local-only-photo');
    });

    test('merges remote plans and keeps local-only plans and photo previews',
        () async {
      final firestore = FakeFirebaseFirestore();
      final localStore = _MemoryPlanStore();
      final remotePlan = _plan();
      final localRemoteCopy =
          _plan().copyWith(landPhotoPreviewBase64: 'local-preview');
      final localOnly = _plan(id: 'local-plan');
      await localStore.save(
        'owner-1',
        [localRemoteCopy, localOnly],
      );
      await firestore.collection('Farmers').doc('owner-1').set({
        'greenhousePlans': [remotePlan.toJson()],
      });

      final result = await GreenhousePlanRepository(
        firestore: firestore,
        localStore: localStore,
      ).loadPlans('owner-1');

      expect(result.plans.map((plan) => plan.id), ['plan-1', 'local-plan']);
      expect(result.plans.first.landPhotoPreviewBase64, 'local-preview');
      expect(result.pendingSyncPlanIds, {'local-plan'});
      expect(result.fromLocalCache, isFalse);
    });

    test('preserves a newer offline edit and marks it for synchronization',
        () async {
      final firestore = FakeFirebaseFirestore();
      final localStore = _MemoryPlanStore();
      final remotePlan = _plan();
      final localEdit = remotePlan.copyWith(
        name: 'Updated offline',
        updatedAt: DateTime(2026, 1, 2),
      );
      await localStore.save('owner-1', [localEdit]);
      await firestore.collection('Farmers').doc('owner-1').set({
        'greenhousePlans': [remotePlan.toJson()],
      });

      final result = await GreenhousePlanRepository(
        firestore: firestore,
        localStore: localStore,
      ).loadPlans('owner-1');

      expect(result.plans.single.name, 'Updated offline');
      expect(result.pendingSyncPlanIds, {'plan-1'});
    });

    test('rejects saving a plan for a different account', () async {
      final localStore = _MemoryPlanStore();
      final repository = GreenhousePlanRepository(
        firestore: FakeFirebaseFirestore(),
        localStore: localStore,
      );

      await expectLater(
        repository.savePlan('another-owner', _plan()),
        throwsArgumentError,
      );
      expect(localStore.plansByOwner, isEmpty);
    });

    test('replaces a repeated save by id instead of creating a duplicate',
        () async {
      final firestore = FakeFirebaseFirestore();
      final localStore = _MemoryPlanStore();
      final repository = GreenhousePlanRepository(
        firestore: firestore,
        localStore: localStore,
      );

      await repository.savePlan('owner-1', _plan());
      await repository.savePlan(
        'owner-1',
        _plan().copyWith(name: 'Renamed greenhouse'),
      );

      final stored = await firestore.collection('Farmers').doc('owner-1').get();
      final cloudPlans = stored.data()!['greenhousePlans'] as List;
      expect(cloudPlans, hasLength(1));
      expect(cloudPlans.single['name'], 'Renamed greenhouse');
      expect(await localStore.load('owner-1'), hasLength(1));
    });

    test('persists lifecycle and preserves an edited plan id after reload',
        () async {
      final firestore = FakeFirebaseFirestore();
      final repository = GreenhousePlanRepository(
        firestore: firestore,
        localStore: _MemoryPlanStore(),
      );
      final draft = _plan().copyWith(lifecycle: GreenhousePlanLifecycle.draft);
      await repository.savePlan('owner-1', draft);
      await repository.savePlan(
        'owner-1',
        draft.copyWith(
          name: 'Edited greenhouse',
          lifecycle: GreenhousePlanLifecycle.completed,
        ),
      );

      final reloaded = await repository.loadPlans('owner-1');
      expect(reloaded.plans, hasLength(1));
      expect(reloaded.plans.single.id, 'plan-1');
      expect(reloaded.plans.single.name, 'Edited greenhouse');
      expect(
        reloaded.plans.single.lifecycle,
        GreenhousePlanLifecycle.completed,
      );
    });

    test('keeps the locally saved plan when a cloud write fails', () async {
      final firestore = _FailingFirebaseFirestore();
      when(
        () => firestore.runTransaction<void>(
          any(),
          timeout: any(named: 'timeout'),
          maxAttempts: any(named: 'maxAttempts'),
        ),
      ).thenThrow(
        FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
      );
      final localStore = _MemoryPlanStore();
      final repository = GreenhousePlanRepository(
        firestore: firestore,
        localStore: localStore,
      );

      final result = await repository.savePlan('owner-1', _plan());
      expect(result.cloudSynced, isFalse);
      expect(result.pendingSyncPlanIds, {'plan-1'});
      expect(await localStore.load('owner-1'), hasLength(1));
    });

    test('deletes only the requested plan for its owner', () async {
      final firestore = FakeFirebaseFirestore();
      final localStore = _MemoryPlanStore();
      final repository = GreenhousePlanRepository(
        firestore: firestore,
        localStore: localStore,
      );
      await repository.savePlan('owner-1', _plan());
      await repository.savePlan('owner-1', _plan(id: 'keep'));

      await repository.deletePlan('owner-1', 'plan-1');

      expect(
        (await localStore.load('owner-1')).map((plan) => plan.id),
        ['keep'],
      );
      final stored = await firestore.collection('Farmers').doc('owner-1').get();
      expect((stored.data()!['greenhousePlans'] as List).single['id'], 'keep');
    });

    test('cannot delete another owner’s plan', () async {
      final firestore = FakeFirebaseFirestore();
      final localStore = _MemoryPlanStore();
      final repository = GreenhousePlanRepository(
        firestore: firestore,
        localStore: localStore,
      );
      await repository.savePlan('owner-1', _plan());
      await repository.savePlan(
        'owner-2',
        _plan(id: 'owner-2-plan', ownerUid: 'owner-2'),
      );

      await repository.deletePlan('owner-1', 'owner-2-plan');

      final ownerTwo =
          await firestore.collection('Farmers').doc('owner-2').get();
      expect(ownerTwo.data()!['greenhousePlans'] as List, hasLength(1));
      expect(
        (ownerTwo.data()!['greenhousePlans'] as List).single['id'],
        'owner-2-plan',
      );
    });
  });
}

class _MemoryPlanStore implements GreenhousePlanLocalStore {
  final Map<String, List<GreenhousePlan>> plansByOwner = {};

  @override
  Future<List<GreenhousePlan>> load(String ownerUid) async =>
      List<GreenhousePlan>.of(plansByOwner[ownerUid] ?? const []);

  @override
  Future<void> save(String ownerUid, List<GreenhousePlan> plans) async {
    if (plans.any((plan) => plan.ownerUid != ownerUid)) {
      throw ArgumentError('Owner mismatch');
    }
    plansByOwner[ownerUid] = List<GreenhousePlan>.of(plans);
  }
}

class _FailingFirebaseFirestore extends Mock implements FirebaseFirestore {}

GreenhousePlan _plan({String id = 'plan-1', String ownerUid = 'owner-1'}) {
  final now = DateTime(2026);
  return GreenhousePlan(
    id: id,
    ownerUid: ownerUid,
    name: 'North greenhouse',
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
  );
}
