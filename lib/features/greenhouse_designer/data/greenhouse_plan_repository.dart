import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smart_gebere/core/services/offline_storage.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';

abstract interface class GreenhousePlanLocalStore {
  Future<List<GreenhousePlan>> load(String ownerUid);
  Future<void> save(String ownerUid, List<GreenhousePlan> plans);
}

class HiveGreenhousePlanLocalStore implements GreenhousePlanLocalStore {
  static const _keyPrefix = 'greenhouse_plans_';

  @override
  Future<List<GreenhousePlan>> load(String ownerUid) async {
    final stored = OfflineStorage.get(
      OfflineStorage.farmRecordsBox,
      '$_keyPrefix$ownerUid',
    );
    if (stored == null) return const [];
    if (stored['ownerUid'] != ownerUid) {
      throw const FormatException('Stored greenhouse plan owner is invalid.');
    }
    final rawPlans = stored['plans'];
    if (rawPlans is! List) {
      throw const FormatException('Stored greenhouse plans are invalid.');
    }
    return GreenhousePlanRepository._decodePlans(rawPlans, ownerUid);
  }

  @override
  Future<void> save(String ownerUid, List<GreenhousePlan> plans) async {
    if (plans.any((plan) => plan.ownerUid != ownerUid)) {
      throw ArgumentError('Cannot store plans for another account.');
    }
    await OfflineStorage.save(
      OfflineStorage.farmRecordsBox,
      '$_keyPrefix$ownerUid',
      {
        'ownerUid': ownerUid,
        'plans': plans
            .map((plan) => plan.toJson(includeLocalPhotoPreview: true))
            .toList(),
      },
    );
  }
}

class GreenhousePlanLoadResult {
  const GreenhousePlanLoadResult({
    required this.plans,
    required this.fromLocalCache,
    this.pendingSyncPlanIds = const {},
    this.errorCode,
  });

  final List<GreenhousePlan> plans;
  final bool fromLocalCache;
  final Set<String> pendingSyncPlanIds;
  final String? errorCode;
}

class GreenhousePlanSaveResult {
  const GreenhousePlanSaveResult({
    required this.plan,
    required this.cloudSynced,
    this.pendingSyncPlanIds = const {},
    this.errorCode,
  });

  final GreenhousePlan plan;
  final bool cloudSynced;
  final Set<String> pendingSyncPlanIds;
  final String? errorCode;
}

class GreenhousePlanRepository {
  GreenhousePlanRepository({
    FirebaseFirestore? firestore,
    GreenhousePlanLocalStore? localStore,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _localStore = localStore ?? HiveGreenhousePlanLocalStore();

  static const _collection = 'Farmers';
  static const _field = 'greenhousePlans';

  final FirebaseFirestore _firestore;
  final GreenhousePlanLocalStore _localStore;

  Future<GreenhousePlanLoadResult> loadPlans(String ownerUid) async {
    if (ownerUid.isEmpty) {
      throw ArgumentError.value(ownerUid, 'ownerUid', 'Must not be empty.');
    }
    final localPlans = await _localStore.load(ownerUid);
    try {
      final snapshot =
          await _firestore.collection(_collection).doc(ownerUid).get();
      final rawPlans = snapshot.data()?[_field];
      final remotePlans = rawPlans == null
          ? <GreenhousePlan>[]
          : _decodePlans(rawPlans, ownerUid);
      final plans = _mergePlans(remotePlans, localPlans);
      final remoteById = {for (final plan in remotePlans) plan.id: plan};
      final pendingSyncIds = localPlans
          .where((plan) {
            final remote = remoteById[plan.id];
            return remote == null || plan.updatedAt.isAfter(remote.updatedAt);
          })
          .map((plan) => plan.id)
          .toSet();
      await _localStore.save(ownerUid, plans);
      return GreenhousePlanLoadResult(
        plans: plans,
        fromLocalCache: rawPlans == null && localPlans.isNotEmpty,
        pendingSyncPlanIds: pendingSyncIds,
      );
    } on FirebaseException catch (error) {
      return GreenhousePlanLoadResult(
        plans: localPlans,
        fromLocalCache: true,
        errorCode: error.code,
      );
    }
  }

  Future<GreenhousePlanSaveResult> savePlan(
    String ownerUid,
    GreenhousePlan plan,
  ) async {
    if (ownerUid.isEmpty || plan.ownerUid != ownerUid) {
      throw ArgumentError('Plan owner must match the signed-in account.');
    }
    final validationError = GreenhousePlanValidator.validatePlan(plan);
    if (validationError != null) {
      throw ArgumentError.value(plan, 'plan', validationError);
    }

    final localPlans = await _localStore.load(ownerUid);
    final savedPlan = plan.copyWith(updatedAt: DateTime.now());
    final updatedPlans = _replacePlan(localPlans, savedPlan);
    await _localStore.save(ownerUid, updatedPlans);
    var syncedPlans = <GreenhousePlan>[];
    try {
      await _firestore.runTransaction<void>((transaction) async {
        final reference = _firestore.collection(_collection).doc(ownerUid);
        final snapshot = await transaction.get(reference);
        final current = snapshot.data()?[_field];
        final cloudPlans = current == null
            ? <GreenhousePlan>[]
            : _decodePlans(current, ownerUid);
        final mergedPlans = _replacePlan(
          _mergePlans(cloudPlans, localPlans),
          savedPlan,
        );
        syncedPlans = mergedPlans;
        final update = {
          _field:
              mergedPlans.map((item) => item.toJson()).toList(growable: false),
        };
        if (snapshot.exists) {
          transaction.update(reference, update);
        } else {
          transaction.set(reference, update);
        }
      });
      await _localStore.save(ownerUid, syncedPlans);
      return GreenhousePlanSaveResult(
        plan: savedPlan,
        cloudSynced: true,
      );
    } on FirebaseException catch (error) {
      return GreenhousePlanSaveResult(
        plan: savedPlan,
        cloudSynced: false,
        pendingSyncPlanIds: updatedPlans.map((item) => item.id).toSet(),
        errorCode: error.code,
      );
    }
  }

  Future<void> deletePlan(String ownerUid, String planId) async {
    if (ownerUid.isEmpty || planId.isEmpty) {
      throw ArgumentError('A signed-in owner and plan ID are required.');
    }
    final localPlans = await _localStore.load(ownerUid);
    final remaining = localPlans.where((plan) => plan.id != planId).toList();
    if (remaining.length == localPlans.length) return;
    await _localStore.save(ownerUid, remaining);
    try {
      await _firestore.collection(_collection).doc(ownerUid).set(
        {
          _field: remaining.map((plan) => plan.toJson()).toList(),
        },
        SetOptions(merge: true),
      );
    } on FirebaseException {
      rethrow;
    }
  }

  static List<GreenhousePlan> _decodePlans(Object? raw, String ownerUid) {
    if (raw is! List) {
      throw const FormatException('Cloud greenhouse plans are invalid.');
    }
    final plans = <GreenhousePlan>[];
    for (final item in raw) {
      final plan = GreenhousePlan.fromJson(item);
      if (plan == null || plan.ownerUid != ownerUid) {
        throw const FormatException('Cloud greenhouse plan data is invalid.');
      }
      plans.add(plan);
    }
    return plans;
  }

  static List<GreenhousePlan> _replacePlan(
    List<GreenhousePlan> plans,
    GreenhousePlan updated,
  ) {
    final result = [
      for (final plan in plans)
        if (plan.id != updated.id) plan,
      updated,
    ];
    return result;
  }

  static List<GreenhousePlan> _mergePlans(
    List<GreenhousePlan> remotePlans,
    List<GreenhousePlan> localPlans,
  ) {
    final remoteById = {for (final plan in remotePlans) plan.id: plan};
    final localById = {for (final plan in localPlans) plan.id: plan};
    final merged = <GreenhousePlan>[];
    for (final remote in remotePlans) {
      final local = localById[remote.id];
      final preferred =
          local != null && local.updatedAt.isAfter(remote.updatedAt)
              ? local
              : remote;
      final localPreview = local?.landPhotoPreviewBase64;
      merged.add(
        localPreview == null || preferred.landPhotoPreviewBase64 != null
            ? preferred
            : preferred.copyWith(landPhotoPreviewBase64: localPreview),
      );
    }
    for (final local in localPlans) {
      if (!remoteById.containsKey(local.id)) merged.add(local);
    }
    return merged;
  }
}
