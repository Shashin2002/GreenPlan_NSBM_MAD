import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/models/farm_profile.dart';
import '../../core/services/offline_storage.dart';
import '../../core/services/private_cache_session.dart';

/// The existing Hive/Firestore profile architecture, with session-bound I/O.
class FarmProfileRepository {
  FarmProfileRepository({
    FirebaseFirestore? firestore,
    Future<Map<String, dynamic>?> Function(String uid)? remoteLoader,
  })  : _firestore = firestore,
        _remoteLoader = remoteLoader;

  final FirebaseFirestore? _firestore;
  final Future<Map<String, dynamic>?> Function(String uid)? _remoteLoader;

  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  FarmProfile? cached(PrivateCacheLease lease) {
    lease.check();
    final data = OfflineStorage.getFarmProfile(session: lease.session);
    return data == null ? null : FarmProfile.fromJson(data);
  }

  Future<FarmProfile?> load(
    PrivateCacheLease lease, {
    bool online = true,
  }) async {
    var profile = cached(lease);
    // Copy an explicitly owner-matched legacy profile to the new key, keeping
    // the original intact. No anonymous or foreign record is migrated.
    if (profile != null &&
        OfflineStorage.get(
              OfflineStorage.farmProfileBox,
              OfflineStorage.farmProfileKey(lease.uid),
            ) ==
            null) {
      await OfflineStorage.saveFarmProfile(profile.toJson(), lease: lease);
    }
    lease.check();
    if (!online) return profile;
    try {
      final data = _remoteLoader == null
          ? (await _db.collection('farmers').doc(lease.uid).get()).data()
          : await _remoteLoader(lease.uid);
      lease.check();
      // The document path authenticates the owner, but do not adopt a payload
      // which explicitly belongs to somebody else or has no owner.
      if (data != null && data['userId'] == lease.uid) {
        profile = FarmProfile.fromJson(data);
        await OfflineStorage.saveFarmProfile(profile.toJson(), lease: lease);
      }
    } on PrivateCacheSessionChanged {
      rethrow;
    } on Object {
      lease.check();
      // Offline/permission failures retain only this session's verified cache.
    }
    lease.check();
    return profile;
  }

  Future<void> save(
    PrivateCacheLease lease,
    FarmProfile profile, {
    required bool online,
  }) async {
    lease.check();
    final data = profile.toJson();
    await OfflineStorage.saveFarmProfile(data, lease: lease);
    if (online) {
      try {
        lease.check();
        await _db.collection('farmers').doc(lease.uid).set(
              data,
              SetOptions(merge: true),
            );
        lease.check();
        return;
      } on PrivateCacheSessionChanged {
        rethrow;
      } on Object {
        lease.check();
      }
    }
    lease.check();
    await OfflineStorage.addToSyncQueue('farm_profile', data);
    lease.check();
  }
}
