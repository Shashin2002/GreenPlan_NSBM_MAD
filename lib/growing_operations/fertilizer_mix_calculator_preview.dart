import 'package:flutter/material.dart';

import '../features/growing_operations/data/in_memory_demo_fertilizer_recipe_repository.dart';
import '../features/growing_operations/domain/fertilizer_mix_calculation.dart';
import '../features/growing_operations/presentation/fertilizer_mix_calculator_page.dart';

void main() {
  runApp(const FertilizerMixCalculatorPreviewApp());
}

class FertilizerMixCalculatorPreviewApp extends StatelessWidget {
  const FertilizerMixCalculatorPreviewApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GreenPlan · Fertilizer Calculator DEMO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: const Color(0xFF2E7D32)),
      home: FertilizerMixCalculatorPage(
        recipeRepository: InMemoryDemoFertilizerRecipeRepository(),
        initialValues: const FertilizerMixParameters(
          plantCount: 288,
          waterPerPlantMl: 250,
          concentrationGramsPerLitre: 2,
          tankCapacityLitres: 100,
        ),
        isDevelopmentPreview: true,
      ),
    );
  }
}
