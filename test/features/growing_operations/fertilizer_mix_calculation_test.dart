import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_mix_calculation.dart';

void main() {
  group('FertilizerMixCalculation', () {
    test('calculates the documented 288 plant example', () {
      final result = FertilizerMixCalculation.calculate(
        const FertilizerMixParameters(
          plantCount: 288,
          waterPerPlantMl: 250,
          concentrationGramsPerLitre: 2,
          tankCapacityLitres: 100,
        ),
      );

      expect(result.waterLitres, 72);
      expect(result.fertilizerGrams, 144);
      expect(result.solutionMillilitresPerPlant, 250);
      expect(result.totalBatches, 1);
      expect(result.additionalRefills, 0);
      expect(result.batches.single.waterLitres, 72);
    });

    test('tracks multiple tank fills and a partial final batch', () {
      final result = FertilizerMixCalculation.calculate(
        const FertilizerMixParameters(
          plantCount: 1000,
          waterPerPlantMl: 250,
          concentrationGramsPerLitre: 1.5,
          tankCapacityLitres: 100,
        ),
      );

      expect(result.waterLitres, 250);
      expect(result.totalBatches, 3);
      expect(result.additionalRefills, 2);
      expect(result.batches.map((batch) => batch.waterLitres), [100, 100, 50]);
      expect(
        result.batches.map((batch) => batch.fertilizerGrams),
        [150, 150, 75],
      );
    });

    test('rejects an invalid dose rate and invalid setup values', () {
      expect(
        () => FertilizerMixCalculation.calculate(
          const FertilizerMixParameters(
            plantCount: 1,
            waterPerPlantMl: 250,
            concentrationGramsPerLitre: 4.1,
            tankCapacityLitres: 100,
          ),
        ),
        throwsArgumentError,
      );
      expect(FertilizerMixValidator.plantCount('0'), isNotNull);
      expect(
        FertilizerMixValidator.positiveDecimal('', fieldName: 'tank capacity'),
        isNotNull,
      );
      expect(
        FertilizerMixValidator.positiveDecimal('NaN', fieldName: 'water'),
        isNotNull,
      );
    });
  });
}
