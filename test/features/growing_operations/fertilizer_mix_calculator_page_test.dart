import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/growing_operations/data/in_memory_demo_fertilizer_recipe_repository.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_mix_calculation.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_recipe.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_recipe_repository.dart';
import 'package:smart_gebere/features/growing_operations/presentation/fertilizer_mix_calculator_page.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class _FailingRepository implements FertilizerRecipeRepository {
  @override
  Future<void> save(FertilizerRecipe recipe) async =>
      throw StateError('demo failure');
}

void main() {
  const fixture = FertilizerMixParameters(
    plantCount: 288,
    waterPerPlantMl: 250,
    concentrationGramsPerLitre: 2,
    tankCapacityLitres: 100,
  );

  Future<void> pumpCalculator(
    WidgetTester tester, {
    required FertilizerRecipeRepository repository,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: FertilizerMixCalculatorPage(
          recipeRepository: repository,
          initialValues: fixture,
          isDevelopmentPreview: true,
        ),
      ),
    );
  }

  testWidgets('shows calculated values, supports choices, and saves recipe', (
    tester,
  ) async {
    final repository = InMemoryDemoFertilizerRecipeRepository();
    await pumpCalculator(tester, repository: repository);

    expect(find.text('144 g'), findsOneWidget);
    expect(find.text('72 L'), findsOneWidget);
    expect(find.text('250 ml'), findsOneWidget);
    expect(find.textContaining('0 additional refill'), findsOneWidget);

    final calciumNitrateOption =
        find.byKey(const Key('fertilizer-option-calciumNitrate'));
    await tester.ensureVisible(calciumNitrateOption);
    await tester.pumpAndSettle();
    await tester.tap(calciumNitrateOption);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('save-recipe-button')));
    await tester.tap(find.byKey(const Key('save-recipe-button')));
    await tester.pumpAndSettle();
    expect(repository.recipes, hasLength(1));
    expect(repository.recipes.single.product, FertilizerProduct.calciumNitrate);
    expect(find.text('Recipe saved in this demo session.'), findsOneWidget);
  });

  testWidgets('recalculates the mix when the plant input changes', (
    tester,
  ) async {
    await pumpCalculator(
      tester,
      repository: InMemoryDemoFertilizerRecipeRepository(),
    );

    await tester.enterText(find.byKey(const Key('plants-input')), '300');
    await tester.pump();

    expect(find.text('75 L'), findsOneWidget);
    expect(find.text('150 g'), findsOneWidget);
    expect(find.text('1 batch | 0 additional refills'), findsOneWidget);
  });

  testWidgets('reports recipe save failure and opens optional timer checklist',
      (
    tester,
  ) async {
    await pumpCalculator(tester, repository: _FailingRepository());
    await tester.ensureVisible(find.byKey(const Key('save-recipe-button')));
    await tester.tap(find.byKey(const Key('save-recipe-button')));
    await tester.pumpAndSettle();
    expect(
      find.text('Could not save the recipe. Please try again.'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.byKey(const Key('start-mixing-button')));
    await tester.tap(find.byKey(const Key('start-mixing-button')));
    await tester.pumpAndSettle();
    expect(find.text('Mixing checklist'), findsOneWidget);
    expect(find.textContaining('Set a per-batch timer'), findsOneWidget);
    expect(find.byKey(const Key('checklist-step-0')), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Mix Calculator'), findsOneWidget);
    expect(find.text('Mixing checklist'), findsNothing);
    expect(find.text('144 g'), findsOneWidget);
  });
}
