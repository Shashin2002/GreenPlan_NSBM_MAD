import 'dart:math' as math;

/// Values supplied by the person preparing a mix.
class FertilizerMixParameters {
  const FertilizerMixParameters({
    required this.plantCount,
    required this.waterPerPlantMl,
    required this.concentrationGramsPerLitre,
    required this.tankCapacityLitres,
  });

  final int plantCount;
  final double waterPerPlantMl;
  final double concentrationGramsPerLitre;
  final double tankCapacityLitres;
}

/// A single tank fill. The final batch may be smaller than tank capacity.
class FertilizerMixBatch {
  const FertilizerMixBatch({
    required this.waterLitres,
    required this.fertilizerGrams,
  });

  final double waterLitres;
  final double fertilizerGrams;
}

/// Pure calculations for the fertilizer calculator.
class FertilizerMixCalculation {
  const FertilizerMixCalculation._({
    required this.parameters,
    required this.waterLitres,
    required this.fertilizerGrams,
    required this.batches,
  });

  factory FertilizerMixCalculation.calculate(
    FertilizerMixParameters parameters,
  ) {
    if (parameters.plantCount <= 0) {
      throw ArgumentError.value(parameters.plantCount, 'plantCount');
    }
    if (!parameters.waterPerPlantMl.isFinite ||
        parameters.waterPerPlantMl <= 0) {
      throw ArgumentError.value(parameters.waterPerPlantMl, 'waterPerPlantMl');
    }
    if (!parameters.concentrationGramsPerLitre.isFinite ||
        parameters.concentrationGramsPerLitre <
            minimumConcentrationGramsPerLitre ||
        parameters.concentrationGramsPerLitre >
            maximumConcentrationGramsPerLitre) {
      throw ArgumentError.value(
        parameters.concentrationGramsPerLitre,
        'concentrationGramsPerLitre',
      );
    }
    if (!parameters.tankCapacityLitres.isFinite ||
        parameters.tankCapacityLitres <= 0) {
      throw ArgumentError.value(
        parameters.tankCapacityLitres,
        'tankCapacityLitres',
      );
    }

    final waterLitres =
        parameters.plantCount * parameters.waterPerPlantMl / 1000;
    final fertilizerGrams = parameters.concentrationGramsPerLitre * waterLitres;
    final batchCount = (waterLitres / parameters.tankCapacityLitres).ceil();
    final batches = List<FertilizerMixBatch>.generate(
      batchCount,
      (index) {
        final remainingLitres =
            waterLitres - index * parameters.tankCapacityLitres;
        final batchWaterLitres =
            math.min(parameters.tankCapacityLitres, remainingLitres);
        return FertilizerMixBatch(
          waterLitres: batchWaterLitres,
          fertilizerGrams:
              parameters.concentrationGramsPerLitre * batchWaterLitres,
        );
      },
      growable: false,
    );

    return FertilizerMixCalculation._(
      parameters: parameters,
      waterLitres: waterLitres,
      fertilizerGrams: fertilizerGrams,
      batches: batches,
    );
  }

  static const double minimumConcentrationGramsPerLitre = 0.5;
  static const double maximumConcentrationGramsPerLitre = 4;

  final FertilizerMixParameters parameters;
  final double waterLitres;
  final double fertilizerGrams;
  final List<FertilizerMixBatch> batches;

  int get totalBatches => batches.length;

  int get additionalRefills => totalBatches > 1 ? totalBatches - 1 : 0;

  double get solutionMillilitresPerPlant => parameters.waterPerPlantMl;
}

class FertilizerMixValidator {
  const FertilizerMixValidator._();

  static String? plantCount(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter the number of plants.';
    final count = int.tryParse(text);
    if (count == null) return 'Enter a whole number of plants.';
    if (count <= 0) return 'Enter at least 1 plant.';
    return null;
  }

  static String? positiveDecimal(String? value, {required String fieldName}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Enter $fieldName.';
    final amount = double.tryParse(text);
    if (amount == null || !amount.isFinite) {
      return 'Enter a valid number for $fieldName.';
    }
    if (amount <= 0) return 'Enter an amount greater than 0.';
    return null;
  }
}
