import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/models/farm_record.dart';
import '../../core/services/offline_storage.dart';

class AnalyticsData {
  const AnalyticsData(this.records, this.cropCount, {this.notice});
  final List<FarmRecord> records;
  final int? cropCount;
  final String? notice;
}

class AnalyticsRepository {
  Future<AnalyticsData> load(String uid) async {
    final local = OfflineStorage.getAllFarmRecords()
        .map(FarmRecord.fromJson)
        .where((r) => r.userId == uid)
        .toList();
    try {
      final db = FirebaseFirestore.instance;
      final snapshot = await db
          .collection('farmers')
          .doc(uid)
          .collection('records')
          .get()
          .timeout(const Duration(seconds: 15));
      final merged = <String, FarmRecord>{
        for (final doc in snapshot.docs)
          doc.id:
              FarmRecord.fromJson({...doc.data(), 'id': doc.id, 'userId': uid}),
      };
      // Preserve pending offline edits until their sync finishes.
      for (final r in local) {
        final remote = merged[r.id];
        if (!r.isSynced &&
            (remote == null || r.updatedAt.isAfter(remote.updatedAt))) {
          merged[r.id] = r;
        }
      }
      int? cropCount;
      try {
        final farmer = await db
            .collection('Farmers')
            .doc(uid)
            .get()
            .timeout(const Duration(seconds: 10));
        final crops = farmer.data()?['crops'];
        cropCount =
            crops is List ? crops.whereType<Map<String, dynamic>>().length : 0;
      } catch (_) {
        /* A missing crop permission must not discard financial records. */
      }
      return AnalyticsData(merged.values.toList(), cropCount);
    } catch (_) {
      return AnalyticsData(
        local,
        null,
        notice: local.isEmpty
            ? 'Could not load farm records. Check your connection and access permissions, then retry.'
            : 'Showing saved records. Could not refresh from the server.',
      );
    }
  }
}
