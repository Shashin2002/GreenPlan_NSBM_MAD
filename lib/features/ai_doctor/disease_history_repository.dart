import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/models/detection_history.dart';
import '../../core/services/private_cache_session.dart';

class DiseaseHistoryRepository {
  DiseaseHistoryRepository({Future<SharedPreferences> Function()? preferences})
      : _preferences = preferences ?? SharedPreferences.getInstance;

  final Future<SharedPreferences> Function() _preferences;

  static String keyFor(String uid) =>
      'detection_history.v2.${Uri.encodeComponent(uid)}';

  Future<List<DetectionEntry>> load(PrivateCacheLease lease) async {
    lease.check();
    final prefs = await _preferences();
    lease.check();
    final raw = prefs.getString(keyFor(lease.uid));
    // Legacy detection_history has no trustworthy owner. Leave it untouched,
    // but never load or copy it into a signed-in account's history.
    if (raw == null) return [];
    try {
      final envelope = jsonDecode(raw);
      if (envelope is! Map<String, dynamic> ||
          envelope['ownerUid'] != lease.uid ||
          envelope['version'] != 2 ||
          envelope['entries'] is! List<dynamic>) {
        return [];
      }
      final entries = (envelope['entries'] as List<dynamic>)
          .whereType<Map<String, dynamic>>()
          .map(DetectionEntry.fromJson)
          .toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
      return entries.take(20).toList();
    } on Object {
      return [];
    }
  }

  Future<void> save(
    PrivateCacheLease lease,
    List<DetectionEntry> entries,
  ) async {
    lease.check();
    final snapshot = jsonEncode({
      'version': 2,
      'ownerUid': lease.uid,
      'entries': entries.take(20).map((entry) => entry.toJson()).toList(),
    });
    final prefs = await _preferences();
    lease.check();
    if (!await prefs.setString(keyFor(lease.uid), snapshot)) {
      throw StateError('Disease history could not be saved.');
    }
    lease.check();
  }

  Future<void> clear(PrivateCacheLease lease) async {
    lease.check();
    final prefs = await _preferences();
    lease.check();
    if (!await prefs.remove(keyFor(lease.uid))) {
      throw StateError('Disease history could not be cleared.');
    }
    lease.check();
  }
}
