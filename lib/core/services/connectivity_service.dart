import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

// Conditional imports for platform-specific connectivity
import 'connectivity_stub.dart'
    if (dart.library.io) 'connectivity_io.dart'
    if (dart.library.html) 'connectivity_web.dart' as platform;
import 'offline_storage.dart';
import 'private_cache_session.dart';

/// Connectivity service that monitors network status and syncs data when online.
class ConnectivityService with ChangeNotifier {
  factory ConnectivityService() => _instance;
  ConnectivityService._internal();
  static final ConnectivityService _instance = ConnectivityService._internal();

  StreamSubscription<bool>? _subscription;

  bool _isOnline = true;
  bool _isSyncing = false;

  bool get isOnline => _isOnline;
  bool get isSyncing => _isSyncing;

  /// Initialize connectivity monitoring
  Future<void> init() async {
    try {
      // Check initial status
      _isOnline = await platform.checkConnectivity();
      debugPrint('[Connectivity] Initial status: $_isOnline');

      // Listen for changes
      _subscription = platform.onConnectivityChanged().listen((isOnline) {
        final wasOnline = _isOnline;
        _isOnline = isOnline;

        debugPrint(
          '[Connectivity] Status changed: $_isOnline (was: $wasOnline)',
        );

        if (_isOnline && !wasOnline) {
          // Came back online - trigger sync
          syncPendingData();
        }

        notifyListeners();
      });
    } on Object catch (e) {
      debugPrint('[Connectivity] Error initializing: $e');
      // Assume online if we can't check
      _isOnline = true;
    }
  }

  /// Sync all pending data to Firestore when online
  Future<void> syncPendingData({
    PrivateCacheSession? cacheSession,
    FirebaseFirestore? firestore,
  }) async {
    if (!_isOnline || _isSyncing) return;

    _isSyncing = true;
    notifyListeners();

    debugPrint('[Connectivity] Starting sync of pending data...');

    try {
      final queue = OfflineStorage.getSyncQueue();

      for (final item in queue) {
        final type = item['type'] as String?;
        final data = item['data'] as Map<String, dynamic>?;

        if (type == null || data == null) continue;

        PrivateCacheLease? profileLease;
        if (type == 'farm_profile') {
          profileLease =
              (cacheSession ?? PrivateCacheSession.firebase).capture();
          if (profileLease == null || data['userId'] != profileLease.uid) {
            continue;
          }
        }

        try {
          await _syncItem(
            type,
            data,
            profileLease: profileLease,
            firestore: firestore,
          );
          profileLease?.check();
          // Remove from queue after successful sync
          final id = item['queueKey'] as String? ??
              '${type}_${DateTime.parse(item['createdAt'] as String).millisecondsSinceEpoch}';
          await OfflineStorage.removeFromSyncQueue(id);
        } on Object catch (e) {
          debugPrint('[Connectivity] Failed to sync $type: $e');
        }
      }

      debugPrint('[Connectivity] Sync complete');
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<void> _syncItem(
    String type,
    Map<String, dynamic> data, {
    PrivateCacheLease? profileLease,
    FirebaseFirestore? firestore,
  }) async {
    final db = firestore ?? FirebaseFirestore.instance;

    switch (type) {
      case 'farm_record':
        await db
            .collection('farmers')
            .doc(data['userId'] as String?)
            .collection('records')
            .doc(data['id'] as String?)
            .set(data);
        break;
      case 'disease_result':
        await db
            .collection('farmers')
            .doc(data['userId'] as String?)
            .collection('disease_results')
            .add(data);
        break;
      case 'farm_profile':
        if (profileLease == null) throw const PrivateCacheSessionChanged();
        profileLease.check();
        await db
            .collection('farmers')
            .doc(profileLease.uid)
            .set(data, SetOptions(merge: true));
        break;
      default:
        debugPrint('[Connectivity] Unknown sync type: $type');
    }
  }

  /// Dispose subscription
  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
