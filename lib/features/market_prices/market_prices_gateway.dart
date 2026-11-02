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

  final AIClient _client = AIClient();
  GenerativeModel? _model;

  @override
  bool get isConfigured => _model != null;

  @override
  List<MarketPrice> readCached() =>
      (OfflineStorage.getCachedMarketPrices('ethiopia') ?? [])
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
        final price = MarketPrice.fromJson({
          ...row,
          'source': 'AI estimate (unverified)',
        });
        if (_validPrice(price)) prices[price.cropName.toLowerCase()] = price;
      } on Object {
        // Ignore malformed rows without discarding valid estimates.
      }
    }
    if (prices.isEmpty) {
      throw const FormatException('No valid prices returned.');
    }
    return prices.values.toList();
  }

  @override
  Future<List<MarketPrice>> fetchPrices(String language) async {
    final model = _model;
    if (model == null) throw StateError('AI is not configured.');
    final response = await model.generateContent([
      Content.text('''
Produce illustrative, unverified agricultural price estimates for an Ethiopian
market demo. These are not current observed prices or a live feed. Do not invent
named sources or claim verification. Respond in $language, but preserve the crop
names Teff, Wheat, Maize, Sorghum, Barley, Coffee, Sesame, Chickpea, Lentil,
and Faba Bean as stable identifiers.
Return only a JSON array. Each item needs id, cropName, price (positive ETB/kg),
unit (kg), currency (ETB), market (Illustrative market), region (Ethiopia), and
trend (stable). Do not invent measured price changes.
'''),
    ]);
    return parsePrices(response.text ?? '');
  }

  @override
  Future<void> savePrices(List<MarketPrice> prices) =>
      OfflineStorage.cacheMarketPrices(
        'ethiopia',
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
Illustrative price: ${price.formattedPrice}
Region: ${price.region}
Source label: ${price.source}
These are unverified estimates, not current market observations. Do not invent
seasonal conditions, measured trends, or storage costs. State what the farmer
should verify locally before making a selling decision.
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
