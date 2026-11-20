import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../features/knowledge_base/data/sri_lanka_knowledge_articles.dart';
import '../models/knowledge_article.dart';
import 'offline_storage.dart';

/// Content Service for dynamic content updates without app release.
/// Fetches content from Firestore and caches locally for offline access.
class ContentService {
  factory ContentService() => _instance;
  ContentService._internal();
  static final ContentService _instance = ContentService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ─────────────────────────────────────────────────────────────────────────
  // App Configuration (Remote Config)
  // ─────────────────────────────────────────────────────────────────────────

  Map<String, dynamic> _appConfig = {};

  /// Fetch app configuration from Firestore
  Future<void> fetchAppConfig() async {
    try {
      final doc = await _firestore.collection('config').doc('app').get();
      if (doc.exists && doc.data() != null) {
        _appConfig = doc.data()!;
        debugPrint('[ContentService] App config loaded: ${_appConfig.keys}');
      }
    } on Object catch (e) {
      debugPrint('[ContentService] Error fetching app config: $e');
    }
  }

  /// Get a config value with fallback
  T getConfig<T>(String key, T fallback) {
    return _appConfig[key] as T? ?? fallback;
  }

  /// Feature flags
  bool isFeatureEnabled(String feature) {
    return _appConfig['features']?[feature] == true;
  }

  /// Get AI model name from config
  String get aiModelName => getConfig('aiModel', 'gemini-3.5-flash-lite');

  /// Get supported languages
  List<String> get supportedLanguages => List<String>.from(
        getConfig('supportedLanguages', ['en', 'am', 'om', 'ta']),
      );

  /// Get minimum app version for force update
  String get minAppVersion => getConfig('minAppVersion', '1.0.0');

  /// Get app update message
  String get updateMessage =>
      getConfig('updateMessage', 'Please update to the latest version.');

  /// Check if maintenance mode is enabled
  bool get isMaintenanceMode => getConfig('maintenanceMode', false);

  // ─────────────────────────────────────────────────────────────────────────
  // Knowledge Base Articles
  // ─────────────────────────────────────────────────────────────────────────

  /// Fetch latest knowledge articles from Firestore
  Future<List<KnowledgeArticle>> fetchKnowledgeArticles({
    bool forceRefresh = false,
  }) async {
    // Check cache first unless force refresh
    if (!forceRefresh) {
      final cached = OfflineStorage.getAllKnowledgeArticles();
      if (cached.isNotEmpty) {
        return KnowledgeBaseCatalog.merge(
          cached.map(KnowledgeArticle.fromJson),
        );
      }
    }

    try {
      final snapshot = await _firestore
          .collection('knowledge_base')
          .orderBy('updatedAt', descending: true)
          .get();

      final remoteArticles = snapshot.docs
          .map(
            (doc) => KnowledgeArticle.fromJson({...doc.data(), 'id': doc.id}),
          )
          .toList();
      final articles = KnowledgeBaseCatalog.merge(remoteArticles);

      // Cache locally
      for (final article in articles) {
        await OfflineStorage.cacheKnowledgeArticle(
          article.id,
          article.toJson(),
        );
      }

      return articles;
    } on Object catch (e) {
      debugPrint('[ContentService] Error fetching articles: $e');
      // Return cached articles if available
      return KnowledgeBaseCatalog.merge(
        OfflineStorage.getAllKnowledgeArticles().map(KnowledgeArticle.fromJson),
      );
    }
  }

  /// Fetch a single article by ID
  Future<KnowledgeArticle?> fetchArticle(String id) async {
    try {
      final doc = await _firestore.collection('knowledge_base').doc(id).get();
      if (doc.exists && doc.data() != null) {
        final article =
            KnowledgeArticle.fromJson({...doc.data()!, 'id': doc.id});
        for (final resolved in KnowledgeBaseCatalog.merge([article])) {
          if (resolved.id == article.id) {
            await OfflineStorage.cacheKnowledgeArticle(
              resolved.id,
              resolved.toJson(),
            );
            return resolved;
          }
        }
      }
    } on Object catch (e) {
      debugPrint('[ContentService] Error fetching article $id: $e');
    }
    return null;
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Announcements / Alerts
  // ─────────────────────────────────────────────────────────────────────────

  /// Fetch active announcements
  Future<List<Map<String, dynamic>>> fetchAnnouncements() async {
    try {
      final now = DateTime.now();
      final snapshot = await _firestore
          .collection('announcements')
          .where('active', isEqualTo: true)
          .where('startDate', isLessThanOrEqualTo: now)
          .orderBy('startDate', descending: true)
          .limit(5)
          .get();

      return snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
    } on Object catch (e) {
      debugPrint('[ContentService] Error fetching announcements: $e');
      return [];
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Crop Recommendations Templates
  // ─────────────────────────────────────────────────────────────────────────

  /// Fetch crop templates for a specific region/climate
  Future<List<Map<String, dynamic>>> fetchCropTemplates(String region) async {
    try {
      final snapshot = await _firestore
          .collection('crop_templates')
          .where('regions', arrayContains: region)
          .get();

      return snapshot.docs.map((doc) => doc.data()).toList();
    } on Object catch (e) {
      debugPrint('[ContentService] Error fetching crop templates: $e');
      return [];
    }
  }

  // ─────────────────────────────────────────────────────────────────────────
  // AI Prompt Templates
  // ─────────────────────────────────────────────────────────────────────────

  /// Fetch AI prompt templates (for consistent AI responses)
  Future<Map<String, String>> fetchAIPromptTemplates() async {
    try {
      final doc = await _firestore.collection('config').doc('ai_prompts').get();
      if (doc.exists && doc.data() != null) {
        return Map<String, String>.from(doc.data()!);
      }
    } on Object catch (e) {
      debugPrint('[ContentService] Error fetching AI prompts: $e');
    }
    return {};
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Admin Functions (for authorized admin users)
  // ─────────────────────────────────────────────────────────────────────────

  /// Publish a new knowledge article
  Future<void> publishArticle(KnowledgeArticle article) async {
    await _firestore
        .collection('knowledge_base')
        .doc(article.id)
        .set(article.toJson());
  }

  /// Update app configuration
  Future<void> updateAppConfig(Map<String, dynamic> config) async {
    await _firestore.collection('config').doc('app').update(config);
    _appConfig = {..._appConfig, ...config};
  }

  /// Create announcement
  Future<void> createAnnouncement({
    required String title,
    required String message,
    required DateTime startDate,
    DateTime? endDate,
    String? imageUrl,
    String? actionUrl,
    String priority = 'normal',
  }) async {
    await _firestore.collection('announcements').add({
      'title': title,
      'message': message,
      'startDate': startDate,
      'endDate': endDate,
      'imageUrl': imageUrl,
      'actionUrl': actionUrl,
      'priority': priority,
      'active': true,
      'createdAt': DateTime.now(),
    });
  }
}
