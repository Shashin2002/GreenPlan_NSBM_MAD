import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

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
    return _crops(snapshot.data())
        .map(
          (c) =>
              FeedingCrop(c['id'] as String, c['name']?.toString() ?? 'Crop'),
        )
        .toList();
  }

  static List<Map<String, dynamic>> _crops(Map<String, dynamic>? data) =>
      (data?['crops'] is List
              ? data!['crops'] as List<dynamic>
              : const <dynamic>[])
          .whereType<Map<String, dynamic>>()
          .map(Map<String, dynamic>.from)
          .where((c) => c['id'] is String && (c['id'] as String).isNotEmpty)
          .toList();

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
  Future<void> save(FertilizerFeedingEntry entry, {bool create = false}) async {
    _guard();
    if (entry.id.contains('/') || entry.id == '.' || entry.id == '..') {
      throw ArgumentError('Invalid entry ID');
    }
    await _db.runTransaction((transaction) async {
      _guard();
      final parent = await transaction.get(_parent);
      final target = _entries.doc(entry.id);
      final existing = await transaction.get(target);
      _guard();
      final raw = parent.data()?['crops'];
      final crops = raw is List ? raw : const <dynamic>[];
      final index =
          crops.indexWhere((c) => c is Map && c['id'] == entry.cropId);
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
        if (!existing.exists) throw StateError('This entry no longer exists.');
        final old = decode(entry.id, existing.data()!);
        if (old.cropId != entry.cropId ||
            old.status != FeedingStatus.scheduled) {
          throw StateError('This entry has changed. Refresh and try again.');
        }
      }
      final p = entry.parameters;
      transaction.set(target, {
        'cropId': entry.cropId,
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
  }
}
