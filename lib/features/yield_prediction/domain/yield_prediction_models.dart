import 'dart:convert';

enum LandAreaUnit { squareMeter, hectare, acre, perch }

extension LandAreaUnitLabel on LandAreaUnit {
  String get label => switch (this) {
        LandAreaUnit.squareMeter => 'm²',
        LandAreaUnit.hectare => 'hectare',
        LandAreaUnit.acre => 'acre',
        LandAreaUnit.perch => 'perch',
      };
}

/// Keeps limits explicit and injectable instead of silently coercing input.
class LandAreaLimits {
  const LandAreaLimits({this.maximumSquareMeters = 100000000});

  final double maximumSquareMeters;
}

class LandArea {
  const LandArea._({required this.value, required this.unit});

  static const squareMetersPerHectare = 10000.0;
  static const squareMetersPerAcre = 4046.8564224;
  static const squareMetersPerPerch = 25.29285264;

  final double value;
  final LandAreaUnit unit;

  double get squareMeters =>
      value *
      switch (unit) {
        LandAreaUnit.squareMeter => 1,
        LandAreaUnit.hectare => squareMetersPerHectare,
        LandAreaUnit.acre => squareMetersPerAcre,
        LandAreaUnit.perch => squareMetersPerPerch,
      };

  double get hectares => squareMeters / squareMetersPerHectare;

  static LandArea parse(
    String raw,
    LandAreaUnit unit, {
    LandAreaLimits limits = const LandAreaLimits(),
  }) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      throw const LandAreaValidationException('Enter a land size.');
    }
    final value = double.tryParse(trimmed);
    if (value == null || !value.isFinite) {
      throw const LandAreaValidationException(
        'Enter a finite numeric land size.',
      );
    }
    if (value <= 0) {
      throw const LandAreaValidationException(
        'Land size must be greater than zero.',
      );
    }
    final area = LandArea._(value: value, unit: unit);
    if (area.squareMeters > limits.maximumSquareMeters) {
      throw LandAreaValidationException(
        'Land size exceeds the configured maximum of '
        '${limits.maximumSquareMeters.toStringAsFixed(0)} m².',
      );
    }
    return area;
  }
}

class LandAreaValidationException implements Exception {
  const LandAreaValidationException(this.message);

  final String message;
}

class YieldPredictionInput {
  const YieldPredictionInput({
    required this.cropId,
    required this.cropName,
    required this.landArea,
    required this.growingWeeks,
    this.seedAmount = '',
    this.fertilizer = '',
    this.greenhousePlanId,
    this.province = '',
    this.district = '',
    this.agroClimateZone = '',
    this.growingSeason = '',
    this.growingMedium = '',
    this.irrigationMethod = '',
    this.cultivationEnvironment = 'Open field',
  });

  final String cropId;
  final String cropName;
  final LandArea landArea;
  final int growingWeeks;
  final String seedAmount;
  final String fertilizer;
  final String? greenhousePlanId;
  final String province;
  final String district;
  final String agroClimateZone;
  final String growingSeason;
  final String growingMedium;
  final String irrigationMethod;
  final String cultivationEnvironment;
}

/// Provisional trusted-backend response contract. It deliberately excludes
/// uncalibrated confidence and market-price claims.
class YieldPredictionResult {
  const YieldPredictionResult({
    required this.estimatedYieldMinKg,
    required this.estimatedYieldMaxKg,
    required this.yieldPerHectareKg,
    required this.factors,
    required this.recommendations,
    required this.harvestQuality,
    required this.optimalHarvestTiming,
  });
  factory YieldPredictionResult.fromJsonString(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic>) {
      throw const YieldPredictionResponseException(
        'Response must be a JSON object.',
      );
    }
    return YieldPredictionResult.fromJson(decoded);
  }

  factory YieldPredictionResult.fromJson(Map<String, dynamic> json) {
    double requiredNumber(String key) {
      final value = json[key];
      if (value is! num || !value.isFinite || value < 0) {
        throw YieldPredictionResponseException('Invalid $key.');
      }
      return value.toDouble();
    }

    List<String> requiredStrings(String key) {
      final value = json[key];
      if (value is! List ||
          value.isEmpty ||
          value.any((item) => item is! String || item.trim().isEmpty)) {
        throw YieldPredictionResponseException('Invalid $key.');
      }
      return value.cast<String>();
    }

    String requiredString(String key) {
      final value = json[key];
      if (value is! String || value.trim().isEmpty) {
        throw YieldPredictionResponseException('Invalid $key.');
      }
      return value;
    }

    final min = requiredNumber('estimated_yield_min_kg');
    final max = requiredNumber('estimated_yield_max_kg');
    final perHectare = requiredNumber('yield_per_hectare_kg');
    if (min > max || perHectare <= 0) {
      throw const YieldPredictionResponseException('Yield ranges are invalid.');
    }
    return YieldPredictionResult(
      estimatedYieldMinKg: min,
      estimatedYieldMaxKg: max,
      yieldPerHectareKg: perHectare,
      factors: requiredStrings('factors_affecting_yield'),
      recommendations: requiredStrings('recommendations'),
      harvestQuality: requiredString('harvest_quality_prediction'),
      optimalHarvestTiming: requiredString('optimal_harvest_timing'),
    );
  }

  final double estimatedYieldMinKg;
  final double estimatedYieldMaxKg;
  final double yieldPerHectareKg;
  final List<String> factors;
  final List<String> recommendations;
  final String harvestQuality;
  final String optimalHarvestTiming;
}

class YieldPredictionResponseException implements Exception {
  const YieldPredictionResponseException(this.message);

  final String message;
}
