import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

import '../../core/config/service_environment.dart';
import '../../core/models/market_price.dart';
import '../../core/services/ai_client.dart';
import '../../core/services/ai_guidance.dart';
import '../../core/services/ai_reliability.dart';
import '../../core/services/offline_storage.dart';

abstract interface class MarketPricesGateway {
  bool get isConfigured;
  List<MarketPrice> readCached();
  Future<List<MarketPrice>> fetchPrices(String language);
  Future<void> savePrices(List<MarketPrice> prices);
  Future<SellRecommendation> recommend(MarketPrice price, String language);
  void dispose();
}

class GeminiMarketPricesGateway implements MarketPricesGateway {
  GeminiMarketPricesGateway() {
    final settings = serviceEnvironment(dotenv.env);
    final key = settings['GEMINI_API_KEY']!;
    if (key.isNotEmpty) {
      _model = GenerativeModel(
        apiKey: key,
        model: settings['GEMINI_MODEL']!,
        httpClient: _client,
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
          temperature: 0.2,
        ),
        systemInstruction: Content.text(agriculturalAIGuidance),
      );
    }
  }

  // Separate demonstration estimates for Sri Lanka from older Ethiopian data.
  static const String _cacheKey = 'sri_lanka_illustrative_v1';

  final AIClient _client = AIClient();
  GenerativeModel? _model;

  @override
  bool get isConfigured => _model != null;

  @override
  List<MarketPrice> readCached() =>
      (OfflineStorage.getCachedMarketPrices(_cacheKey) ?? [])
          .map(MarketPrice.fromJson)
          .where(_validPrice)
          .toList();

  static bool _validPrice(MarketPrice price) =>
      price.cropName.trim().isNotEmpty &&
      price.price.isFinite &&
      price.price > 0;

  static List<MarketPrice> parsePrices(String text) {
    final rows = AIReliability.extractJsonArray(text);
    if (rows == null) throw const FormatException('Invalid price response.');
    final prices = <String, MarketPrice>{};
    for (final row in rows.whereType<Map<String, dynamic>>()) {
      try {
        // Do not mix estimates for a different country or currency.
        final currency = row['currency']?.toString().trim().toUpperCase();
        final region = row['region']?.toString().trim().toLowerCase();
        if (currency != 'LKR' || region != 'sri lanka') continue;

        final price = MarketPrice.fromJson({
          ...row,
          'source': 'AI illustrative estimate (unverified)',
        });
        if (_validPrice(price)) prices[price.cropName.toLowerCase()] = price;
      } on Object {
        // Ignore malformed rows without discarding valid estimates.
      }
    }
    if (prices.isEmpty) {
      throw const FormatException('No valid Sri Lankan estimates returned.');
    }
    return prices.values.toList();
  }

  @override
  Future<List<MarketPrice>> fetchPrices(String language) async {
    final model = _model;
    if (model == null) throw StateError('AI is not configured.');
    final response = await model.generateContent([
      Content.text('''
Produce strictly illustrative, unverified agricultural price estimates for a
Sri Lankan farming app DEMO. You do not have a live market data feed. Do not
claim that any price is current, measured, reliable, or verified. Never invent
named data sources, observed dates, price changes, or real market observations.
Respond in $language, but preserve these crop names as English identifiers:
Tomato, Cucumber, Chilli, Brinjal, Capsicum, Okra, Beans, Carrot, Cabbage,
Lettuce. Use plausible demo-only figures, not claims about actual prices.
Return only a JSON array. Each item must contain:
id, cropName, price (positive illustrative LKR per kg), unit (kg),
currency (LKR), market (Illustrative Sri Lankan market),
region (Sri Lanka), and trend (stable).
These values must not be represented as actual market quotations.
'''),
    ]);
    return parsePrices(response.text ?? '');
  }

  @override
  Future<void> savePrices(List<MarketPrice> prices) =>
      OfflineStorage.cacheMarketPrices(
        _cacheKey,
        prices.map((price) => price.toJson()).toList(),
      );

  @override
  Future<SellRecommendation> recommend(
    MarketPrice price,
    String language,
  ) async {
    final model = _model;
    if (model == null) throw StateError('AI is not configured.');
    final response = await model.generateContent([
      Content.text('''
Give a conditional agricultural selling suggestion in $language.
Crop: ${price.cropName}
Illustrative, unverified price: ${price.formattedPrice}
Region: ${price.region}
Source label: ${price.source}
This price is an AI-generated demonstration estimate, not a live quotation.
Do not invent verified price trends, seasonal conditions, market sources, or
storage costs. Tell the farmer to check actual Sri Lankan local wholesale or
retail quotations before making any sale decision.
Return only JSON: {"recommendation":"sell_now" or "hold" or "wait",
"reason":"brief conditional explanation"}.
'''),
    ]);
    final parsed = AIReliability.extractJson(response.text ?? '');
    final recommendation = parsed?['recommendation'];
    final reason = parsed?['reason'];
    if (!['sell_now', 'hold', 'wait'].contains(recommendation) ||
        reason is! String ||
        reason.trim().isEmpty) {
      throw const FormatException('Invalid recommendation response.');
    }
    return SellRecommendation(
      cropName: price.cropName,
      recommendation: recommendation as String,
      reason: reason.trim(),
      confidenceScore: 0,
      generatedAt: DateTime.now(),
    );
  }

  @override
  void dispose() => _client.close();
}
