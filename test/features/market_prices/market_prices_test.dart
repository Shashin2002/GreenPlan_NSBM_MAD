import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:smart_gebere/core/models/market_price.dart';
import 'package:smart_gebere/core/services/connectivity_service.dart';
import 'package:smart_gebere/features/market_prices/market_prices_gateway.dart';
import 'package:smart_gebere/features/market_prices/market_prices_page.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/settings/app_settings.dart';

MarketPrice price(String crop, double amount) => MarketPrice(
      id: crop,
      cropName: crop,
      price: amount,
      unit: 'kg',
      market: 'Test market',
      region: 'Ethiopia',
      trend: PriceTrend.stable,
      recordedAt: DateTime(2026, 10, 27),
    );

SellRecommendation recommendation(String crop) => SellRecommendation(
      cropName: crop,
      recommendation: 'hold',
      reason: 'Suggestion for $crop',
      confidenceScore: 0,
      generatedAt: DateTime(2026, 10, 27),
    );

class FakeMarketGateway implements MarketPricesGateway {
  List<MarketPrice> cached = [];
  Future<List<MarketPrice>> Function()? fetch;
  Future<SellRecommendation> Function(MarketPrice)? suggest;
  final saved = <List<MarketPrice>>[];
  final requestedCrops = <String>[];
  @override
  bool isConfigured = true;
  @override
  List<MarketPrice> readCached() => cached;
  @override
  Future<List<MarketPrice>> fetchPrices(String language) async =>
      fetch == null ? cached : await fetch!();
  @override
  Future<void> savePrices(List<MarketPrice> prices) async => saved.add(prices);
  @override
  Future<SellRecommendation> recommend(
    MarketPrice price,
    String language,
  ) async {
    requestedCrops.add(price.cropName);
    return suggest == null
        ? recommendation(price.cropName)
        : await suggest!(price);
  }

  @override
  void dispose() {}
}

Widget subject(FakeMarketGateway gateway) => MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppSettings()),
        ChangeNotifierProvider.value(value: ConnectivityService()),
      ],
      child: MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        home: MarketPricesPage(gateway: gateway),
      ),
    );

void main() {
  test('rejects malformed responses and filters invalid prices', () {
    expect(
      () => GeminiMarketPricesGateway.parsePrices('not JSON'),
      throwsFormatException,
    );
    expect(
      () => GeminiMarketPricesGateway.parsePrices('[]'),
      throwsFormatException,
    );
    final prices = GeminiMarketPricesGateway.parsePrices('''
[
  {"cropName":"Teff","price":"65","source":"Invented live feed"},
  {"cropName":"Wheat","price":-5},
  {"cropName":"Maize","price":12,"grade":42},
  {"cropName":"","price":10},
  "bad row"
]
''');
    expect(prices, hasLength(1));
    expect(prices.single.price, 65);
    expect(prices.single.source, 'AI estimate (unverified)');
  });

  testWidgets('failed refresh preserves cached prices and offers recovery',
      (tester) async {
    tester.view.physicalSize = const Size(1000, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final gateway = FakeMarketGateway()
      ..cached = [price('Teff', 123)]
      ..fetch = () async => throw const FormatException('Bad provider reply');
    await tester.pumpWidget(subject(gateway));
    await tester.pumpAndSettle();
    expect(find.text('ETB 123.00/kg'), findsOneWidget);
    expect(
      find.textContaining('Keeping the displayed estimates'),
      findsOneWidget,
    );
    gateway.fetch = () async => [price('Teff', 124)];
    await tester.tap(find.byIcon(Icons.refresh));
    await tester.pumpAndSettle();
    expect(find.text('ETB 124.00/kg'), findsOneWidget);
    expect(gateway.saved.single.single.price, 124);
    expect(tester.takeException(), isNull);
  });

  testWidgets('old recommendation cannot replace the newly selected crop',
      (tester) async {
    final first = Completer<SellRecommendation>();
    final second = Completer<SellRecommendation>();
    final gateway = FakeMarketGateway()
      ..cached = [price('Teff', 65), price('Wheat', 40)]
      ..suggest =
          (price) => price.cropName == 'Teff' ? first.future : second.future;
    await tester.pumpWidget(subject(gateway));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byIcon(Icons.lightbulb_outline));
    await tester.tap(find.byIcon(Icons.lightbulb_outline));
    await tester.pump();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Wheat'));
    await tester.pump();
    expect(gateway.requestedCrops, ['Teff', 'Wheat']);
    second.complete(recommendation('Wheat'));
    await tester.pumpAndSettle();
    first.complete(recommendation('Teff'));
    await tester.pumpAndSettle();
    expect(find.text('Suggestion for Wheat'), findsOneWidget);
    expect(find.text('Suggestion for Teff'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('leaving during a request does not update a disposed page',
      (tester) async {
    final pending = Completer<List<MarketPrice>>();
    final gateway = FakeMarketGateway()..fetch = () => pending.future;
    await tester.pumpWidget(subject(gateway));
    await tester.pump();
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    pending.complete([price('Teff', 65)]);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('unconfigured AI shows samples and a useful recommendation error',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final gateway = FakeMarketGateway()..isConfigured = false;
    await tester.pumpWidget(subject(gateway));
    await tester.pumpAndSettle();
    expect(find.textContaining('AI is not configured'), findsOneWidget);
    await tester.ensureVisible(find.byIcon(Icons.lightbulb_outline));
    await tester.tap(find.byIcon(Icons.lightbulb_outline));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('recommendation-error')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
