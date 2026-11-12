import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'private_cache_session.dart';

/// Offline-first storage service using Hive.
/// Provides local caching with sync queue for when connectivity returns.
class OfflineStorage {
  static const String _cropSuggestionsBox = 'crop_suggestions';
  static const String _diseaseResultsBox = 'disease_results';
  static const String _weatherCacheBox = 'weather_cache';
  static const String _marketPricesBox = 'market_prices';
  static const String _farmProfileBox = 'farm_profile';
  static const String _farmRecordsBox = 'farm_records';
  static const String _knowledgeBaseBox = 'knowledge_base';
  static const String _syncQueueBox = 'sync_queue';
  static const String _userPrefsBox = 'user_prefs';

  static bool _initialized = false;

  /// Initialize Hive for Flutter
  static Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();

    // Open all boxes
    await Future.wait([
      Hive.openBox<String>(_cropSuggestionsBox),
      Hive.openBox<String>(_diseaseResultsBox),
      Hive.openBox<String>(_weatherCacheBox),
      Hive.openBox<String>(_marketPricesBox),
      Hive.openBox<String>(_farmProfileBox),
      Hive.openBox<String>(_farmRecordsBox),
      Hive.openBox<String>(_knowledgeBaseBox),
      Hive.openBox<String>(_syncQueueBox),
      Hive.openBox<String>(_userPrefsBox),
    ]);

    _initialized = true;
    debugPrint('[OfflineStorage] Initialized all Hive boxes');
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Generic CRUD
  // ─────────────────────────────────────────────────────────────────────────

  static Future<void> save(
    String boxName,
    String key,
    Map<String, dynamic> data,
  ) async {
    final box = Hive.box<String>(boxName);
    await box.put(key, jsonEncode(data));
  }

  static Map<String, dynamic>? get(String boxName, String key) {
    final box = Hive.box<String>(boxName);
    final raw = box.get(key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } on Object catch (_) {
      return null;
    }
  }

  static List<Map<String, dynamic>> getAll(String boxName) {
    final box = Hive.box<String>(boxName);
    final results = <Map<String, dynamic>>[];
    for (final key in box.keys) {
      final raw = box.get(key);
      if (raw != null) {
        try {
          results.add(jsonDecode(raw) as Map<String, dynamic>);
        } on Object catch (_) {}
      }
    }
    return results;
  }

  static Future<void> delete(String boxName, String key) async {
    final box = Hive.box<String>(boxName);
    await box.delete(key);
  }

  static Future<void> clearBox(String boxName) async {
    final box = Hive.box<String>(boxName);
    await box.clear();
  }

  // Market Prices Cache (non-personal, unverified estimates)

  static Future<void> cacheMarketPrices(
    String regionKey,
    List<Map<String, dynamic>> prices,
  ) async {
    await save(_marketPricesBox, regionKey, {
      'prices': prices,
      'cachedAt': DateTime.now().toUtc().toIso8601String(),
    });
  }

  static List<Map<String, dynamic>>? getCachedMarketPrices(
    String regionKey, {
    Duration maxAge = const Duration(hours: 24),
  }) {
    final data = get(_marketPricesBox, regionKey);

    if (data == null) return null;

    final now = DateTime.now().toUtc();
    final cachedAt = DateTime.tryParse(
      data['cachedAt']?.toString() ?? '',
    );

    if (cachedAt == null ||
        cachedAt.isAfter(now) ||
        now.difference(cachedAt) > maxAge) {
      return null;
    }

    final prices = data['prices'];

    if (prices is! List) return null;

    return prices
        .whereType<Map<String, dynamic>>()
        .map(Map<String, dynamic>.from)
        .toList();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Crop Suggestions Cache
  // ─────────────────────────────────────────────────────────────────────────

  static Future<void> cacheCropSuggestions(
    String locationKey,
    List<Map<String, dynamic>> crops,
  ) async {
    await save(_cropSuggestionsBox, locationKey, {
      'crops': crops,
      'cachedAt': DateTime.now().toIso8601String(),
    });
  }

  static List<Map<String, dynamic>>? getCachedCropSuggestions(
    String locationKey, {
    Duration maxAge = const Duration(hours: 24),
  }) {
    final data = get(_cropSuggestionsBox, locationKey);
    if (data == null) return null;

    final cachedAt = DateTime.tryParse(data['cachedAt'] as String? ?? '');
    if (cachedAt == null || DateTime.now().difference(cachedAt) > maxAge) {
      return null; // Expired
    }

    return (data['crops'] as List?)?.cast<Map<String, dynamic>>();
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Disease Results Cache
  // ─────────────────────────────────────────────────────────────────────────

  static Future<void> cacheDiseaseResult(
    String id,
    Map<String, dynamic> result, {
    required PrivateCacheLease lease,
  }) async {
    lease.check();
    if (result['userId'] != lease.uid) {
      throw ArgumentError('Disease result owner does not match the session.');
    }
    await save(_diseaseResultsBox, '${Uri.encodeComponent(lease.uid)}:$id', {
      ...result,
      'cachedAt': DateTime.now().toIso8601String(),
    });
    lease.check();
  }

  static List<Map<String, dynamic>> getAllDiseaseResults({
    PrivateCacheSession? session,
  }) {
    final lease = (session ?? PrivateCacheSession.firebase).capture();
    if (lease == null) return [];
    return getAll(_diseaseResultsBox)
        .where((record) => record['userId'] == lease.uid)
        .toList();
  }

  static Future<void> clearDiseaseResults(PrivateCacheLease lease) async {
    lease.check();
    final box = Hive.box<String>(_diseaseResultsBox);
    for (final key in box.keys.toList()) {
      lease.check();
      if (get(_diseaseResultsBox, key.toString())?['userId'] == lease.uid) {
        await box.delete(key);
      }
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Weather Cache
  // ─────────────────────────────────────────────────────────────────────────

  static Future<void> cacheWeather(
    String locationKey,
    Map<String, dynamic> weather,
  ) async {
    await save(_weatherCacheBox, locationKey, {
      ...weather,
      'cachedAt': DateTime.now().toIso8601String(),
    });
  }

  static Map<String, dynamic>? getCachedWeather(
    String locationKey, {
    Duration maxAge = const Duration(hours: 3),
  }) {
    final data = get(_weatherCacheBox, locationKey);
    if (data == null) return null;

    final cachedAt = DateTime.tryParse(data['cachedAt'] as String? ?? '');
    if (cachedAt == null || DateTime.now().difference(cachedAt) > maxAge) {
      return null;
    }

    return data;
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Farm Profile
  // ─────────────────────────────────────────────────────────────────────────

  static String farmProfileKey(String uid) =>
      'profile.v2.${Uri.encodeComponent(uid)}';

  static Future<void> saveFarmProfile(
    Map<String, dynamic> profile, {
    required PrivateCacheLease lease,
  }) async {
    lease.check();
    if (profile['userId'] != lease.uid) {
      throw ArgumentError('Farm profile owner does not match the session.');
    }
    await save(_farmProfileBox, farmProfileKey(lease.uid), profile);
    lease.check();
  }

  static Map<String, dynamic>? getFarmProfile({PrivateCacheSession? session}) {
    final lease = (session ?? PrivateCacheSession.firebase).capture();
    if (lease == null) return null;
    final scoped = get(_farmProfileBox, farmProfileKey(lease.uid));
    if (scoped != null) {
      return scoped['userId'] == lease.uid ? scoped : null;
    }
    // The old profile contains an explicit UID. Never assign unknown legacy
    // data to whoever signs in next; an owner-matched record can be recovered.
    final legacy = get(_farmProfileBox, 'current');
    return legacy?['userId'] == lease.uid ? legacy : null;
  }

  static Future<void> clearFarmProfile(PrivateCacheLease lease) async {
    lease.check();
    await delete(_farmProfileBox, farmProfileKey(lease.uid));
    lease.check();
    if (get(_farmProfileBox, 'current')?['userId'] == lease.uid) {
      await delete(_farmProfileBox, 'current');
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Knowledge Base
  // ─────────────────────────────────────────────────────────────────────────

  static Future<void> cacheKnowledgeArticle(
    String id,
    Map<String, dynamic> article,
  ) async {
    await save(_knowledgeBaseBox, id, article);
  }

  static List<Map<String, dynamic>> getAllKnowledgeArticles() {
    return getAll(_knowledgeBaseBox);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Sync Queue (for offline-created data to sync when online)
  // ─────────────────────────────────────────────────────────────────────────

  static Future<void> addToSyncQueue(
    String type,
    Map<String, dynamic> data,
  ) async {
    final id = '${type}_${DateTime.now().millisecondsSinceEpoch}';
    await save(_syncQueueBox, id, {
      'type': type,
      'data': data,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  static List<Map<String, dynamic>> getSyncQueue() {
    final box = Hive.box<String>(_syncQueueBox);
    return [
      for (final key in box.keys)
        if (get(_syncQueueBox, key.toString()) case final item?)
          {...item, 'queueKey': key.toString()},
    ];
  }

  static Future<void> removeFromSyncQueue(String id) async {
    await delete(_syncQueueBox, id);
  }

  static Future<void> clearSyncQueue() async {
    await clearBox(_syncQueueBox);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Farm Records Storage
  // ─────────────────────────────────────────────────────────────────────────

  static Future<void> saveFarmRecord(
    String id,
    Map<String, dynamic> record,
  ) async {
    await save(_farmRecordsBox, id, record);
  }

  static List<Map<String, dynamic>> getAllFarmRecords() {
    return getAll(_farmRecordsBox);
  }

  static Future<void> deleteFarmRecord(String id) async {
    await delete(_farmRecordsBox, id);
  }

  static Future<void> clearFarmRecords() async {
    await clearBox(_farmRecordsBox);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // User Preferences
  // ─────────────────────────────────────────────────────────────────────────

  static Future<void> setUserPref(String key, dynamic value) async {
    await save(_userPrefsBox, key, {'value': value});
  }

  static T? getUserPref<T>(String key) {
    final data = get(_userPrefsBox, key);
    return data?['value'] as T?;
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Box names for external access
  // ─────────────────────────────────────────────────────────────────────────

  static String get cropSuggestionsBox => _cropSuggestionsBox;
  static String get diseaseResultsBox => _diseaseResultsBox;
  static String get weatherCacheBox => _weatherCacheBox;
  static String get farmProfileBox => _farmProfileBox;
  static String get farmRecordsBox => _farmRecordsBox;
  static String get knowledgeBaseBox => _knowledgeBaseBox;
  static String get syncQueueBox => _syncQueueBox;
}
