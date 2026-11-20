import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_mix_calculation.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_recipe.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_recipe_repository.dart';
import 'package:smart_gebere/features/growing_operations/presentation/fertilizer_mix_calculator_page.dart';
import 'package:smart_gebere/features/growing_operations/presentation/saved_fertilizer_recipes_page.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class _Library implements FertilizerRecipeLibrary {
  @override
  String get ownerUid => 'alice';
  String? uid = 'alice';
  @override
  bool get isCurrentOwner => uid == ownerUid;
  final auth = StreamController<String?>.broadcast();
  final listings = StreamController<FertilizerRecipeListing>.broadcast();
  final Completer<void> saving = Completer<void>();
  int writes = 0;
  @override
  Stream<String?> get authChanges => auth.stream;
  @override
  Stream<FertilizerRecipeListing> watch() => listings.stream;
  @override
  Future<void> save(FertilizerRecipe recipe) {
    writes++;
    return saving.future;
  }

  @override
  Future<void> delete(FertilizerRecipe recipe) async =>
      throw UnimplementedError('This save fixture does not delete recipes.');

  void switchTo(String? value) {
    uid = value;
    auth.add(value);
  }

  Future<void> close() async {
    await auth.close();
    await listings.close();
  }
}

const inputs = FertilizerMixParameters(
  plantCount: 288,
  waterPerPlantMl: 250,
  concentrationGramsPerLitre: 2,
  tankCapacityLitres: 100,
);
FertilizerRecipe fixture({bool pending = false}) => FertilizerRecipe(
      id: 'saved',
      product: FertilizerProduct.potassiumSulfate,
      parameters: inputs,
      calculation: FertilizerMixCalculation.calculate(inputs),
      savedAt: DateTime(2026),
      hasPendingWrites: pending,
    );

void main() {
  Future<void> press(WidgetTester tester, String key) async {
    final button = find.byKey(Key(key));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
  }

  testWidgets(
      'save blocks duplicate taps and waits for confirmation; failure permits retry',
      (tester) async {
    final library = _Library();
    addTearDown(library.close);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: FertilizerMixCalculatorPage(
          recipeRepository: library,
          initialValues: inputs,
        ),
      ),
    );
    await press(tester, 'save-recipe-button');
    expect(library.writes, 1);
    expect(
      tester
          .widget<OutlinedButton>(find.byKey(const Key('save-recipe-button')))
          .onPressed,
      isNull,
    );
    await tester.tap(find.byKey(const Key('save-recipe-button')));
    expect(library.writes, 1);
    expect(find.text('Recipe saved to cloud.'), findsNothing);
    library.saving.completeError(StateError('denied'));
    await tester.pumpAndSettle();
    expect(
      find.text('Could not save the recipe. Please try again.'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<OutlinedButton>(find.byKey(const Key('save-recipe-button')))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets(
      'list loading, error retry, cache empty, pending and reopen original values',
      (tester) async {
    final library = _Library();
    addTearDown(library.close);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: FertilizerMixCalculatorPage(recipeRepository: library),
      ),
    );
    await press(tester, 'saved-recipes-button');
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    library.listings.addError(StateError('offline'));
    await tester.pump();
    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    library.listings
        .add(const FertilizerRecipeListing(recipes: [], isFromCache: true));
    await tester.pump();
    expect(find.text('No cached recipes available.'), findsOneWidget);
    library.listings.add(
      FertilizerRecipeListing(
        recipes: [fixture(pending: true)],
        isFromCache: true,
      ),
    );
    await tester.pump();
    expect(find.text('Pending cloud confirmation'), findsOneWidget);
    await press(tester, 'reopen-saved');
    await tester.pumpAndSettle();
    expect(find.byType(SavedFertilizerRecipesPage), findsNothing);
    expect(find.text('144 g'), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('plants-input')))
          .controller!
          .text,
      '288',
    );
    await press(tester, 'start-mixing-button');
    await tester.pumpAndSettle();
    expect(find.text('Product: Potassium Sulfate'), findsOneWidget);
  });

  for (final uid in <String?>[null, 'bob']) {
    testWidgets('account change $uid clears open library and calculator state',
        (tester) async {
      final library = _Library();
      addTearDown(library.close);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [AppLocalizations.delegate],
          supportedLocales: AppLocalizations.supportedLocales,
          home: FertilizerMixCalculatorPage(
            recipeRepository: library,
            initialValues: inputs,
          ),
        ),
      );
      await press(tester, 'save-recipe-button');
      await press(tester, 'saved-recipes-button');
      await tester.pump(const Duration(seconds: 1));
      library.listings.add(
        FertilizerRecipeListing(recipes: [fixture()], isFromCache: false),
      );
      await tester.pump();
      expect(find.text('Potassium Sulfate'), findsOneWidget);
      library.switchTo(uid);
      await tester.pumpAndSettle();
      library.saving.complete();
      await tester.pumpAndSettle();
      expect(find.text('Recipe saved to cloud.'), findsNothing);
      expect(find.text('Potassium Sulfate'), findsNothing);
      expect(find.byType(TextFormField), findsNothing);
      expect(find.textContaining('Your account changed'), findsOneWidget);
    });
  }

  testWidgets('successful save and invalid input do not claim success early',
      (tester) async {
    final library = _Library();
    addTearDown(library.close);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: FertilizerMixCalculatorPage(recipeRepository: library),
      ),
    );
    await press(tester, 'save-recipe-button');
    await tester.pumpAndSettle();
    expect(library.writes, 0);
    await tester.enterText(find.byKey(const Key('plants-input')), '288');
    await tester.enterText(
      find.byKey(const Key('water-per-plant-input')),
      '250',
    );
    await tester.enterText(find.byKey(const Key('tank-capacity-input')), '100');
    await press(tester, 'save-recipe-button');
    library.saving.complete();
    await tester.pumpAndSettle();
    expect(find.text('Recipe saved to cloud.'), findsOneWidget);
  });

  testWidgets(
      'saved recipes supports narrow large text and keyboard activation',
      (tester) async {
    tester.view.physicalSize = const Size(320, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final library = _Library();
    addTearDown(library.close);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: SavedFertilizerRecipesPage(library: library),
      ),
    );
    library.listings
        .add(FertilizerRecipeListing(recipes: [fixture()], isFromCache: false));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.byKey(const Key('reopen-saved')),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    expect(FocusManager.instance.primaryFocus, isNotNull);
    expect(tester.takeException(), isNull);
  });
  testWidgets('calculator at 320px and 2x text supports keyboard save',
      (tester) async {
    tester.view.physicalSize = const Size(320, 850);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final library = _Library();
    addTearDown(library.close);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: FertilizerMixCalculatorPage(
          recipeRepository: library,
          initialValues: inputs,
        ),
      ),
    );
    final save = find.byKey(const Key('save-recipe-button'));
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    Focus.of(tester.element(find.text('Save recipe'))).requestFocus();
    await tester.pump();
    final focusedSave = FocusManager.instance.primaryFocus;
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    expect(FocusManager.instance.primaryFocus, isNot(focusedSave));
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    Focus.of(tester.element(find.text('Save recipe'))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(library.writes, 1);

    library.saving.complete();
    await tester.pumpAndSettle();
    expect(find.text('Recipe saved to cloud.'), findsOneWidget);
  });
}
