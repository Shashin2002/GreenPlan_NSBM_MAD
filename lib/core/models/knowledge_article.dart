/// Knowledge base article model.
class KnowledgeArticle {
  KnowledgeArticle({
    required this.id,
    required this.titleEn,
    required this.contentEn,
    required this.category,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
    this.summaryEn = '',
    this.titleAm = '',
    this.titleOm = '',
    this.titleTa = '',
    this.contentAm = '',
    this.contentOm = '',
    this.contentTa = '',
    this.imageUrl,
    this.videoUrl,
    this.viewCount = 0,
    this.isFeatured = false,
  });

  factory KnowledgeArticle.fromJson(Map<String, dynamic> json) {
    return KnowledgeArticle(
      id: _asString(json['id'], ''),
      titleEn: _asString(json['titleEn'] ?? json['title'], ''),
      titleAm: _asString(json['titleAm'], ''),
      titleOm: _asString(json['titleOm'], ''),
      titleTa: _asString(json['titleTa'], ''),
      contentEn: _asString(json['contentEn'] ?? json['content'], ''),
      summaryEn: _asString(json['summaryEn'], ''),
      contentAm: _asString(json['contentAm'], ''),
      contentOm: _asString(json['contentOm'], ''),
      contentTa: _asString(json['contentTa'], ''),
      category:
          ArticleCategory.fromString(_asString(json['category'], 'general')),
      tags: _asStringList(json['tags']),
      imageUrl: json['imageUrl'] as String?,
      videoUrl: json['videoUrl'] as String?,
      viewCount: _asInt(json['viewCount'], 0),
      isFeatured: _asBool(json['isFeatured'], false),
      createdAt: _asDateTime(json['createdAt']),
      updatedAt: _asDateTime(json['updatedAt']),
    );
  }
  final String id;
  final String titleEn;
  final String titleAm;
  final String titleOm;
  final String titleTa;
  final String contentEn;
  final String summaryEn;
  final String contentAm;
  final String contentOm;
  final String contentTa;
  final ArticleCategory category;
  final List<String> tags;
  final String? imageUrl;
  final String? videoUrl;
  final int viewCount;
  final bool isFeatured;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Get title by language code
  String getTitle(String languageCode) {
    switch (languageCode) {
      case 'am':
        return titleAm.isNotEmpty ? titleAm : titleEn;
      case 'om':
        return titleOm.isNotEmpty ? titleOm : titleEn;
      case 'ta':
        return titleTa.isNotEmpty ? titleTa : titleEn;
      default:
        return titleEn;
    }
  }

  /// Get content by language code
  String getContent(String languageCode) {
    switch (languageCode) {
      case 'am':
        return contentAm.isNotEmpty ? contentAm : contentEn;
      case 'om':
        return contentOm.isNotEmpty ? contentOm : contentEn;
      case 'ta':
        return contentTa.isNotEmpty ? contentTa : contentEn;
      default:
        return contentEn;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titleEn': titleEn,
      'titleAm': titleAm,
      'titleOm': titleOm,
      'titleTa': titleTa,
      'contentEn': contentEn,
      'summaryEn': summaryEn,
      'contentAm': contentAm,
      'contentOm': contentOm,
      'contentTa': contentTa,
      'category': category.name,
      'tags': tags,
      'imageUrl': imageUrl,
      'videoUrl': videoUrl,
      'viewCount': viewCount,
      'isFeatured': isFeatured,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  KnowledgeArticle copyWith({int? viewCount}) => KnowledgeArticle(
        id: id,
        titleEn: titleEn,
        titleAm: titleAm,
        titleOm: titleOm,
        titleTa: titleTa,
        contentEn: contentEn,
        contentAm: contentAm,
        contentOm: contentOm,
        contentTa: contentTa,
        summaryEn: summaryEn,
        category: category,
        tags: tags,
        imageUrl: imageUrl,
        videoUrl: videoUrl,
        viewCount: viewCount ?? this.viewCount,
        isFeatured: isFeatured,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  // Helper converters
  static String _asString(dynamic value, String fallback) {
    if (value == null) return fallback;
    if (value is String) return value;
    return value.toString();
  }

  static int _asInt(dynamic value, int fallback) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  static bool _asBool(dynamic value, bool fallback) {
    if (value == null) return fallback;
    if (value is bool) return value;
    if (value is String) return value.toLowerCase() == 'true';
    return fallback;
  }

  static List<String> _asStringList(dynamic value) {
    if (value == null) return [];
    if (value is List) return value.map((e) => e.toString()).toList();
    return [];
  }

  static DateTime _asDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}

enum ArticleCategory {
  cropGuide('Crop Guide'),
  pestControl('Pest Control'),
  diseaseManagement('Disease Management'),
  soilHealth('Soil Health'),
  irrigation('Irrigation'),
  fertilizer('Fertilizer'),
  harvesting('Harvesting'),
  storage('Storage'),
  marketing('Marketing'),
  weather('Weather'),
  general('General');

  const ArticleCategory(this.displayName);

  final String displayName;

  static ArticleCategory fromString(String value) {
    return ArticleCategory.values.firstWhere(
      (e) => e.name.toLowerCase() == value.toLowerCase(),
      orElse: () => ArticleCategory.general,
    );
  }
}
