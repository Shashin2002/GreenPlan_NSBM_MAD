import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smart_gebere/core/models/farm_record.dart';
import 'package:smart_gebere/core/services/offline_storage.dart';

/// Adapter for the pre-existing `farmers/{uid}/records` collection. It does
/// not introduce another record store; greenhouse linkage is optional so all
/// historical records remain readable.
class GreenhouseRecordRepository {
  GreenhouseRecordRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _records(String ownerUid) =>
      _firestore.collection('farmers').doc(ownerUid).collection('records');

  Future<List<FarmRecord>> load(String ownerUid) async {
    if (ownerUid.isEmpty) throw ArgumentError.value(ownerUid, 'ownerUid');
    final snapshot =
        await _records(ownerUid).orderBy('date', descending: true).get();
    final records = snapshot.docs
        .map((doc) => FarmRecord.fromJson(doc.data()))
        .where((record) => record.userId == ownerUid)
        .toList();
    for (final record in records) {
      await OfflineStorage.saveFarmRecord(record.id, record.toJson());
    }
    return records;
  }

  Future<void> save(String ownerUid, FarmRecord record) async {
    if (ownerUid.isEmpty || record.userId != ownerUid) {
      throw ArgumentError('A record can only be saved by its owner.');
    }
    await _records(ownerUid).doc(record.id).set(record.toJson());
    await OfflineStorage.saveFarmRecord(record.id, record.toJson());
  }

  Future<void> delete(String ownerUid, FarmRecord record) async {
    if (ownerUid.isEmpty || record.userId != ownerUid) {
      throw ArgumentError('A record can only be deleted by its owner.');
    }
    await _records(ownerUid).doc(record.id).delete();
    await OfflineStorage.deleteFarmRecord(record.id);
  }
}
