import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/yield_prediction/domain/yield_prediction_models.dart';

void main() {
  group('LandArea', () {
    test('converts hectares, acres, and perches precisely to square metres',
        () {
      expect(
        LandArea.parse('1.25', LandAreaUnit.hectare).squareMeters,
        12500,
      );
      expect(
        LandArea.parse('1', LandAreaUnit.acre).squareMeters,
        LandArea.squareMetersPerAcre,
      );
      expect(
        LandArea.parse('1', LandAreaUnit.perch).squareMeters,
        LandArea.squareMetersPerPerch,
      );
    });

    test('converts areas back to hectares without changing their meaning', () {
      final area = LandArea.parse('4', LandAreaUnit.perch);
      expect(
        area.hectares * LandArea.squareMetersPerHectare,
        closeTo(area.squareMeters, 0.000001),
      );
    });

    for (final value in ['', '0', '-1', 'not a number', 'NaN', 'Infinity']) {
      test('rejects invalid land size "$value"', () {
        expect(
          () => LandArea.parse(value, LandAreaUnit.hectare),
          throwsA(isA<LandAreaValidationException>()),
        );
      });
    }

    test('uses an explicit configurable maximum', () {
      expect(
        () => LandArea.parse(
          '2',
          LandAreaUnit.hectare,
          limits: const LandAreaLimits(maximumSquareMeters: 10000),
        ),
        throwsA(isA<LandAreaValidationException>()),
      );
    });
  });

  group('YieldPredictionResult JSON contract', () {
    const validJson = '''
{
      "estimated_yield_min_kg": 10,
      "estimated_yield_max_kg": 20,
      "yield_per_hectare_kg": 1000,
      "factors_affecting_yield": ["soil"],
      "recommendations": ["monitor water"],
      "harvest_quality_prediction": "good",
      "optimal_harvest_timing": "when ripe"
    }''';

    test('accepts the provisional structured backend contract', () {
      final result = YieldPredictionResult.fromJsonString(validJson);
      expect(result.estimatedYieldMaxKg, 20);
      expect(result.recommendations, ['monitor water']);
    });

    test('rejects malformed JSON and missing required fields', () {
      expect(
        () => YieldPredictionResult.fromJsonString('not JSON'),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => YieldPredictionResult.fromJsonString(
          '{"estimated_yield_min_kg": 10}',
        ),
        throwsA(isA<YieldPredictionResponseException>()),
      );
    });
  });
}
