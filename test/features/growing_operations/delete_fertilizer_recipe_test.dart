import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_mix_calculation.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_recipe.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_recipe_repository.dart';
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
  final calls = <String>[];
  final attempts = <Completer<void>>[];
  @override
  Stream<String?> get authChanges => auth.stream;
  @override
  Stream<FertilizerRecipeListing> watch() => listings.stream;
  @override
  Future<void> save(FertilizerRecipe recipe) async {}
  @override
  Future<void> delete(FertilizerRecipe recipe) {
    calls.add(recipe.id);
    final attempt = Completer<void>();
    attempts.add(attempt);
    return attempt.future;
  }

  void emit(
    List<FertilizerRecipe> recipes, {
    Map<String, FertilizerRecipeDeletionState> deletions = const {},
    bool cached = false,
  }) =>
      listings.add(
        FertilizerRecipeListing(
          recipes: recipes,
          isFromCache: cached,
          deletions: deletions,
        ),
      );
  void switchTo(String? value) {
    uid = value;
    auth.add(value);
  }

  Future<void> close() async {
    await auth.close();
    await listings.close();
  }
}

FertilizerRecipe recipe(String id) {
  const parameters = FertilizerMixParameters(
    plantCount: 288,
    waterPerPlantMl: 250,
    concentrationGramsPerLitre: 2,
    tankCapacityLitres: 100,
  );
  return FertilizerRecipe(
    id: id,
    product: id == 'first'
        ? FertilizerProduct.calciumNitrate
        : FertilizerProduct.potassiumSulfate,
    parameters: parameters,
    calculation: FertilizerMixCalculation.calculate(parameters),
    savedAt: DateTime(2026, 11, 1, 10),
  );
}

void main() {
  Future<void> show(
    WidgetTester tester,
    _Library library,
    List<FertilizerRecipe> recipes,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: SavedFertilizerRecipesPage(library: library),
      ),
    );
    library.emit(recipes);
    await tester.pump();
  }

  Future<void> press(
    WidgetTester tester,
    String key, {
    bool settle = true,
  }) async {
    final target = find.byKey(Key(key));
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.tap(target);
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
    }
  }

  testWidgets(
      'confirmation identifies selected recipe and Cancel leaves it unchanged',
      (tester) async {
    final library = _Library();
    addTearDown(library.close);
    await show(tester, library, [recipe('first'), recipe('second')]);
    await press(tester, 'delete-first');
    expect(
      find.text('Delete this recipe? This cannot be undone.'),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.textContaining('Calcium Nitrate'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.textContaining('288 plants'),
      ),
      findsOneWidget,
    );
    await press(tester, 'cancel-delete-recipe');
    expect(library.calls, isEmpty);
    expect(find.byKey(const Key('delete-first')), findsOneWidget);
    expect(find.byKey(const Key('reopen-second')), findsOneWidget);
  });

  testWidgets(
      'selected recipe stays pending through local removal, then acknowledgement shows empty',
      (tester) async {
    final library = _Library();
    addTearDown(library.close);
    await show(tester, library, [recipe('first'), recipe('second')]);
    await press(tester, 'delete-first');
    await press(tester, 'confirm-delete-recipe', settle: false);
    await tester.pump(const Duration(milliseconds: 400));
    expect(library.calls, ['first']);
    expect(
      tester
          .widget<OutlinedButton>(find.byKey(const Key('delete-first')))
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<OutlinedButton>(find.byKey(const Key('reopen-first')))
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<OutlinedButton>(find.byKey(const Key('delete-second')))
          .onPressed,
      isNotNull,
    );
    library.emit(
      [recipe('first'), recipe('second')],
      deletions: {'first': FertilizerRecipeDeletionState.pending},
      cached: true,
    );
    await tester.pump();
    expect(
      find.textContaining('Deletion pending cloud confirmation'),
      findsOneWidget,
    );
    expect(find.textContaining('deleted from cloud'), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('delete-first')));
    await tester.tap(find.byKey(const Key('delete-first')));
    expect(library.calls, ['first']);
    library.emit([recipe('second')]);
    library.attempts.single.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('delete-first')), findsNothing);
    expect(find.byKey(const Key('reopen-second')), findsOneWidget);
    expect(
      find.text('Calcium Nitrate recipe deleted from cloud.'),
      findsOneWidget,
    );
    await press(tester, 'delete-second');
    await press(tester, 'confirm-delete-recipe', settle: false);
    library.emit([]);
    library.attempts.last.complete();
    await tester.pumpAndSettle();
    expect(library.calls, ['first', 'second']);
    expect(find.text('No saved recipes yet.'), findsOneWidget);
  });

  testWidgets(
      'rejection restores recipe with retry and retry asks for confirmation again',
      (tester) async {
    final library = _Library();
    addTearDown(library.close);
    await show(tester, library, [recipe('first')]);
    await press(tester, 'delete-first');
    await press(tester, 'confirm-delete-recipe', settle: false);
    library.emit(
      [recipe('first')],
      deletions: {'first': FertilizerRecipeDeletionState.failed},
    );
    library.attempts.single.completeError(StateError('denied'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Deletion was not confirmed'), findsOneWidget);
    expect(find.text('Retry delete'), findsOneWidget);
    expect(find.textContaining('deleted from cloud'), findsNothing);
    await press(tester, 'delete-first');
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(library.calls, ['first']);
    await press(tester, 'cancel-delete-recipe');
    expect(library.calls, ['first']);
  });

  for (final uid in <String?>[null, 'bob']) {
    testWidgets('account change $uid closes dialog without issuing deletion',
        (tester) async {
      final library = _Library();
      addTearDown(library.close);
      await show(tester, library, [recipe('first')]);
      await press(tester, 'delete-first');
      library.switchTo(uid);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(library.calls, isEmpty);
      expect(find.textContaining('Calcium Nitrate'), findsNothing);
      expect(find.textContaining('Your account changed'), findsOneWidget);
    });
    testWidgets(
        'account change $uid while pending suppresses old success and clears recipe view',
        (tester) async {
      final library = _Library();
      addTearDown(library.close);
      await show(tester, library, [recipe('first')]);
      await press(tester, 'delete-first');
      await press(tester, 'confirm-delete-recipe', settle: false);
      library.switchTo(uid);
      await tester.pumpAndSettle();
      library.attempts.single.complete();
      await tester.pumpAndSettle();
      expect(library.calls, ['first']);
      expect(find.textContaining('deleted from cloud'), findsNothing);
      expect(find.textContaining('Calcium Nitrate'), findsNothing);
    });
  }

  testWidgets(
      '320px double text dialog and actions support keyboard and semantics',
      (tester) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final semantics = tester.ensureSemantics();
    try {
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
      library.emit([recipe('first')]);
      await tester.pump();
      final delete = find.byKey(const Key('delete-first'));
      await tester.scrollUntilVisible(
        delete,
        200,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(delete);
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel('Delete Calcium Nitrate recipe for 288 plants'),
        findsOneWidget,
      );
      Focus.of(tester.element(find.text('Delete recipe'))).requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.byKey(const Key('cancel-delete-recipe')));
      Focus.of(tester.element(find.text('Cancel'))).requestFocus();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(library.calls, isEmpty);
      expect(tester.takeException(), isNull);
    } finally {
      semantics.dispose();
    }
  });
}
