import 'custom_fertilizer.dart';
import 'fertilizer_mix_calculation.dart';

enum FertilizerProduct {
  npk202020(
    displayName: 'NPK 20-20-20',
    description: 'Balanced fertilizer',
  ),
  calciumNitrate(
    displayName: 'Calcium Nitrate',
    description: 'Blossom-end rot guard',
  ),
  potassiumSulfate(
    displayName: 'Potassium Sulfate',
    description: 'Fruit size & sweetness',
  );

  const FertilizerProduct({
    required this.displayName,
    required this.description,
  });

  final String displayName;
  final String description;
}

class FertilizerRecipe {
  const FertilizerRecipe({
    required this.id,
    required this.product,
    required this.parameters,
    required this.calculation,
    required this.savedAt,
    this.hasPendingWrites = false,
    this.customFertilizer,
  });

  final String id;
  final FertilizerProduct product;
  final FertilizerMixParameters parameters;
  final FertilizerMixCalculation calculation;
  final DateTime savedAt;
  final bool hasPendingWrites;
  final CustomFertilizer? customFertilizer;

  String get displayName => customFertilizer?.name ?? product.displayName;
  String get displayDescription =>
      customFertilizer?.description.isNotEmpty ?? false
          ? customFertilizer!.description
          : product.description;
}
