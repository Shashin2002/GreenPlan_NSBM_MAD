import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_gebere/core/models/knowledge_article.dart';
import 'package:smart_gebere/core/services/connectivity_service.dart';
import 'package:smart_gebere/features/knowledge_base/data/sri_lanka_knowledge_articles.dart';
import 'package:smart_gebere/features/knowledge_base/knowledge_base_page.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/settings/app_settings.dart';

void main() {
  final builtIns = SriLankaKnowledgeArticles.all;

  test('built-in articles are complete, tagged Sri Lankan guides', () {
    expect(builtIns, hasLength(36));
    expect(builtIns.map((article) => article.id).toSet(), hasLength(36));
    for (final article in builtIns) {
      expect(article.summaryEn, isNotEmpty, reason: article.id);
      expect(article.tags, isNotEmpty, reason: article.id);
      expect(article.tags, contains('SriLanka'), reason: article.id);
      expect(article.contentEn, isNotEmpty, reason: article.id);
      expect(
        '${article.titleEn} ${article.summaryEn} ${article.contentEn} ${article.tags}'
            .toLowerCase(),
        isNot(contains(RegExp(r'teff|injera|ethiopia|\bmeher\b|\bbelg\b'))),
        reason: article.id,
      );
    }
    expect(
      builtIns.map((article) => article.category).toSet(),
      ArticleCategory.values.toSet(),
    );
    expect(builtIns.where((article) => article.isFeatured), isNotEmpty);
  });

  test('catalog replaces known legacy seeds and preserves other articles', () {
    final legacyTeff = _article(
      id: 'teff-guide',
      title: 'Complete Guide to Growing Teff',
      content: 'Teff is used to make injera.',
    );
    final previousArmyworm = _article(
      id: 'fall-armyworm',
      title: 'Managing Fall Armyworm in Maize',
      content: 'Old content',
      viewCount: 41,
    );
    final previousSoil = _article(
      id: 'soil-fertility',
      title: 'Improving Soil Fertility Naturally',
      content: 'Old content',
      viewCount: 12,
    );
    final userArticle = _article(
      id: 'farmer-written-article',
      title: 'My Farm Notes',
      content: 'User written content',
    );

    final merged = KnowledgeBaseCatalog.merge([
      legacyTeff,
      previousArmyworm,
      previousSoil,
      userArticle,
    ]);
    final byId = {for (final article in merged) article.id: article};

    expect(byId, isNot(contains('teff-guide')));
    expect(
      byId['fall-armyworm']!.titleEn,
      'Managing Fall Armyworm in Maize in Sri Lanka',
    );
    expect(byId['fall-armyworm']!.viewCount, 41);
    expect(
      byId['soil-fertility']!.titleEn,
      'Improving Soil Fertility Naturally in Sri Lanka',
    );
    expect(byId['soil-fertility']!.viewCount, 12);
    expect(byId['farmer-written-article']!.contentEn, 'User written content');
  });

  test('search matches titles, summaries, content and tags with categories',
      () {
    final matching = KnowledgeBaseCatalog.filter(
      articles: builtIns,
      query: 'whitefly',
      category: ArticleCategory.pestControl,
    );

    expect(
      matching.map((article) => article.id),
      contains('whitefly-greenhouse-control'),
    );
    expect(
      KnowledgeBaseCatalog.filter(
        articles: builtIns,
        query: 'root-zone moisture',
      ).map((article) => article.id),
      contains('tomato-capsicum-water-management'),
    );
  });

  test('article JSON round-trip keeps the card summary', () {
    final article = builtIns.first;
    final restored = KnowledgeArticle.fromJson(article.toJson());

    expect(restored.summaryEn, article.summaryEn);
    expect(restored.tags, article.tags);
    expect(restored.category, article.category);
  });

  testWidgets('knowledge base cards search and open Sri Lanka article details',
      (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AppSettings>.value(value: AppSettings()),
          ChangeNotifierProvider<ConnectivityService>.value(
            value: ConnectivityService(),
          ),
        ],
        child: MaterialApp(
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: KnowledgeBasePage(initialArticles: builtIns),
        ),
      ),
    );

    expect(find.text('Tomato Cultivation in Sri Lanka'), findsOneWidget);
    expect(find.textContaining('Featured'), findsWidgets);

    await tester.enterText(find.byType(TextField).first, 'cucumber');
    await tester.pumpAndSettle();
    expect(
      find.text('Cucumber Growing Guide for Greenhouse Farmers'),
      findsOneWidget,
    );
    expect(find.textContaining('Plan trellising'), findsOneWidget);
    expect(find.text('#SriLanka'), findsWidgets);

    await tester
        .tap(find.text('Cucumber Growing Guide for Greenhouse Farmers'));
    await tester.pumpAndSettle();
    final detail = tester.widget<MarkdownBody>(find.byType(MarkdownBody));
    expect(detail.data, contains('DOA HORDI Cucumber Guide'));
    expect(detail.data, isNot(contains('Ethiopia')));
  });
}

KnowledgeArticle _article({
  required String id,
  required String title,
  required String content,
  int viewCount = 0,
}) =>
    KnowledgeArticle(
      id: id,
      titleEn: title,
      contentEn: content,
      category: ArticleCategory.general,
      tags: const ['SriLanka'],
      viewCount: viewCount,
      createdAt: DateTime.utc(2026),
      updatedAt: DateTime.utc(2026),
    );
