import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../../greenhouse_designer/domain/greenhouse_plan.dart';

import '../domain/fertilizer_feeding_entry.dart';
import '../domain/fertilizer_mix_calculation.dart';
import '../domain/fertilizer_recipe.dart';
import '../domain/fertilizer_schedule_repository.dart';

/// Reference-safe transactions require a server connection; no offline success.
class FirestoreFertilizerScheduleRepository
    implements FertilizerScheduleRepository {
  FirestoreFertilizerScheduleRepository({
    required this.ownerUid,
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;
  @override
  final String ownerUid;
  @override
  bool get isCurrentOwner => _auth.currentUser?.uid == ownerUid;
  @override
  Stream<String?> get authChanges =>
      _auth.authStateChanges().map((u) => u?.uid).distinct();
  DocumentReference<Map<String, dynamic>> get _parent =>
      _db.collection('Farmers').doc(ownerUid);
  CollectionReference<Map<String, dynamic>> get _entries =>
      _parent.collection('fertilizer_entries');
  void _guard() {
    if (!isCurrentOwner) throw StateError('The signed-in account has changed.');
  }

  @override
  String newId() => _entries.doc().id;
  @override
  Future<List<FeedingCrop>> loadCrops() async {
    _guard();
    final snapshot = await _parent.get(const GetOptions(source: Source.server));
    _guard();
    return _eligibleCrops(snapshot.data());
  }

  // Missing fields mean no saved plans. Present but malformed data is a read
  // failure, never an empty-state result. Keep original indices for writes.
  List<FeedingCrop> _eligibleCrops(Map<String, dynamic>? data) {
    final result = <FeedingCrop>[];
    for (final field in ['crops', 'greenhousePlans']) {
      final raw = data?[field];
      if (raw == null && !(data?.containsKey(field) ?? false)) continue;
      if (raw is! List) throw FormatException('Invalid $field data.');
      for (final item in raw) {
        if (field == 'crops') {
          // Legacy arrays can contain unrelated placeholders without an ID.
          if (item == null) continue;
          if (item is! Map ||
              item['id'] is! String ||
              (item['id'] as String).trim().isEmpty) {
            throw const FormatException('Invalid saved crop data.');
          }
          result.add(
            FeedingCrop(
              item['id'] as String,
              item['name']?.toString() ?? 'Crop',
              plantedAt: DateTime.tryParse('${item['plantedAt'] ?? ''}'),
              durationDays: item['durationDays'] is int
                  ? item['durationDays'] as int
                  : null,
            ),
          );
        } else {
          final plan = GreenhousePlan.fromJson(item);
          if (plan == null || plan.ownerUid != ownerUid) {
            throw const FormatException('Invalid Designer plan or owner.');
          }
          final crop = plan.activeCrop;
          if (crop == null || crop.endedAt != null) continue;
          final map = item as Map;
          final active = map['activeCrop'] as Map;
          result.add(
            FeedingCrop(
              '${plan.id}:${active['plantedAt']}',
              '${plan.name} — ${crop.name}',
              source: 'greenhousePlans',
              plantedAt: crop.plantedAt,
              durationDays: crop.durationDays,
            ),
          );
        }
      }
    }
    if (result.map((c) => '${c.source}:${c.id}').toSet().length !=
        result.length) {
      throw const FormatException('Duplicate crop identifiers.');
    }
    return result;
  }

  @override
  Stream<FeedingListing> watch() {
    _guard();
    return _entries.snapshots(includeMetadataChanges: true).map((snapshot) {
      _guard();
      final entries = snapshot.docs.map((d) => decode(d.id, d.data())).toList()
        ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
      return FeedingListing(
        entries,
        fromCache: snapshot.metadata.isFromCache,
        hasPendingWrites: snapshot.metadata.hasPendingWrites,
      );
    });
  }

  static FertilizerFeedingEntry decode(String id, Map<String, dynamic> data) =>
      FertilizerFeedingEntry(
        id: id,
        cropId: data['cropId'] as String,
        cropSource: data['cropSource'] as String? ?? 'crops',
        product: FertilizerProduct.values.byName(data['product'] as String),
        parameters: FertilizerMixParameters(
          plantCount: data['plantCount'] as int,
          waterPerPlantMl: (data['waterPerPlantMl'] as num).toDouble(),
          concentrationGramsPerLitre:
              (data['concentrationGramsPerLitre'] as num).toDouble(),
          tankCapacityLitres: (data['tankCapacityLitres'] as num).toDouble(),
        ),
        scheduledAt: (data['scheduledAt'] as Timestamp).toDate(),
        utcOffsetMinutes: data['utcOffsetMinutes'] as int,
        status: FeedingStatus.values.byName(data['status'] as String),
        notes: data['notes'] as String,
      );

  @override
  Future<void> delete(String entryId) async {
    _guard();
    if (entryId.isEmpty ||
        entryId.contains('/') ||
        entryId == '.' ||
        entryId == '..') {
      throw ArgumentError('Invalid entry ID');
    }
    // A transaction fails offline instead of queuing an unacknowledged delete.
    // Historical entries may be deleted even if their crop no longer exists.
    await _db.runTransaction((transaction) async {
      _guard();
      final target = _entries.doc(entryId);
      final snapshot = await transaction.get(target);
      _guard();
      if (!snapshot.exists) throw StateError('This entry no longer exists.');
      transaction.delete(target);
    });
    _guard();
  }

  @override
  Future<void> save(FertilizerFeedingEntry entry, {bool create = false}) async {
    _guard();
    if (entry.id.contains('/') || entry.id == '.' || entry.id == '..') {
      throw ArgumentError('Invalid entry ID');
    }
    var stage = 'transaction-start';
    if (kDebugMode) {
      debugPrint(
        '[FertilizerSchedule] save start source=${entry.cropSource} create=$create',
      );
    }
    try {
      await _db.runTransaction((transaction) async {
        _guard();
        stage = 'parent-read';
        final parent = await transaction.get(_parent);
        final target = _entries.doc(entry.id);
        stage = 'entry-read';
        final existing = await transaction.get(target);
        _guard();
        stage = 'crop-reference-validation';
        // Validate the same schema used by the selector before resolving a hint.
        _eligibleCrops(parent.data());
        final raw = parent.data()?[entry.cropSource];
        final crops = raw is List ? raw : const <dynamic>[];
        final index = crops.indexWhere(
          (c) =>
              c is Map &&
              (entry.cropSource == 'crops'
                  ? c['id'] == entry.cropId
                  : c['ownerUid'] == ownerUid &&
                      c['activeCrop'] is Map &&
                      (c['activeCrop'] as Map)['endedAt'] == null &&
                      '${c['id']}:${(c['activeCrop'] as Map)['plantedAt']}' ==
                          entry.cropId),
        );
        if (index < 0) {
          throw StateError(
            'This crop is no longer available. Refresh your plans.',
          );
        }
        if (create) {
          if (existing.exists || entry.status != FeedingStatus.scheduled) {
            throw StateError('Invalid new entry.');
          }
        } else {
          if (!existing.exists) {
            throw StateError('This entry no longer exists.');
          }
          final old = decode(entry.id, existing.data()!);
          if (old.cropId != entry.cropId ||
              old.cropSource != entry.cropSource ||
              old.status != FeedingStatus.scheduled) {
            throw StateError('This entry has changed. Refresh and try again.');
          }
        }
        final p = entry.parameters;
        stage = 'write-and-server-acknowledgement';
        transaction.set(target, {
          'cropId': entry.cropId,
          if (entry.cropSource != 'crops' ||
              (existing.data()?.containsKey('cropSource') ?? false))
            'cropSource': entry.cropSource,
          'cropIndex': index,
          'product': entry.product.name,
          'scheduledAt': Timestamp.fromDate(entry.scheduledAt.toUtc()),
          'utcOffsetMinutes': entry.utcOffsetMinutes,
          'plantCount': p.plantCount,
          'waterPerPlantMl': p.waterPerPlantMl,
          'concentrationGramsPerLitre': p.concentrationGramsPerLitre,
          'tankCapacityLitres': p.tankCapacityLitres,
          'status': entry.status.name,
          'notes': entry.notes,
          'createdAt': create
              ? FieldValue.serverTimestamp()
              : existing.data()!['createdAt'],
          'updatedAt': FieldValue.serverTimestamp(),
          'completedAt': entry.status == FeedingStatus.completed
              ? FieldValue.serverTimestamp()
              : null,
        });
      });
      _guard();
      if (kDebugMode) debugPrint('[FertilizerSchedule] save acknowledged');
    } on Object catch (error) {
      // Never log UIDs, entry/crop IDs, notes, quantities or raw server messages.
      if (kDebugMode) {
        final code = error is FirebaseException
            ? error.code
            : error.runtimeType.toString();
        debugPrint('[FertilizerSchedule] save failed stage=$stage code=$code');
      }
      rethrow;
    }
  }
}
