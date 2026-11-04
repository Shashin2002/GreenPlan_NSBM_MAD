import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:smart_gebere/features/growing_operations/data/in_memory_demo_fertilizer_recipe_repository.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_feeding_entry.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_mix_calculation.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_recipe.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_schedule_repository.dart';
import 'package:smart_gebere/features/growing_operations/presentation/fertilizer_mix_calculator_page.dart';
import 'package:smart_gebere/features/growing_operations/presentation/fertilizer_schedule_page.dart';

FertilizerFeedingEntry _entry() => FertilizerFeedingEntry(
      id: 'one',
      cropId: 'crop-a',
      product: FertilizerProduct.calciumNitrate,
      parameters: const FertilizerMixParameters(
        plantCount: 288,
        waterPerPlantMl: 250,
        concentrationGramsPerLitre: 2,
        tankCapacityLitres: 100,
      ),
      scheduledAt: DateTime(2026, 11, 2, 10),
      utcOffsetMinutes: 330,
    );

class _Repository implements FertilizerScheduleRepository {
  @override
  final ownerUid = 'alice';
  @override
  bool isCurrentOwner = true;
  final auth = StreamController<String?>.broadcast();
  final changes = StreamController<FeedingListing>.broadcast();
  List<FeedingCrop> crops = [const FeedingCrop('crop-a', 'Tomatoes')];
  List<FertilizerFeedingEntry> entries = [_entry()];
  bool failLoad = false;
  bool failSave = false;
  bool cached = false;
  Completer<void>? pending;
  int calls = 0;
  int deleteCalls = 0;
  bool failDelete = false;
  Completer<void>? pendingDelete;
  FertilizerFeedingEntry? saved;
  @override
  Stream<String?> get authChanges => auth.stream;
  @override
  Future<List<FeedingCrop>> loadCrops() async {
    if (failLoad) throw StateError('load failed');
    return crops;
  }

  @override
  Stream<FeedingListing> watch() async* {
    yield FeedingListing(entries, fromCache: cached);
    yield* changes.stream;
  }

  @override
  String newId() => 'new-entry';
  @override
  Future<void> save(FertilizerFeedingEntry entry, {bool create = false}) async {
    calls++;
    if (pending != null) await pending!.future;
    if (failSave) throw StateError('save denied');
    saved = entry;
    entries = [entry];
    changes.add(FeedingListing(entries));
  }

  @override
  Future<void> delete(String entryId) async {
    deleteCalls++;
    if (pendingDelete != null) await pendingDelete!.future;
    if (failDelete) throw StateError('delete denied');
    entries = entries.where((e) => e.id != entryId).toList();
    changes.add(FeedingListing(entries));
  }

  Future<void> dispose() async {
    await auth.close();
    await changes.close();
  }
}

void main() {
  setUp(() => GoogleFonts.config.allowRuntimeFetching = false);
  Future<void> open(
    WidgetTester tester,
    _Repository repo, {
    bool large = false,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(colorSchemeSeed: const Color(0xFF2E7D32)),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(large ? 2 : 1)),
          child: child!,
        ),
        home: FertilizerSchedulePage(
          repository: repo,
          initialCropId: 'crop-a',
          recipeRepository: InMemoryDemoFertilizerRecipeRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    final finder = find.text(text);
    if (find.byType(AlertDialog).evaluate().isEmpty &&
        find.byType(Scrollable).evaluate().isNotEmpty) {
      await tester.scrollUntilVisible(finder, 200,
          scrollable: find.descendant(of: find.byType(ListView).last, matching: find.byType(Scrollable)).first);
    } else {
      await tester.ensureVisible(finder);
    }
    await tester.pump(const Duration(milliseconds: 350));
    await tester.tap(finder.last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
  }

  testWidgets(
      'lists exact inputs; calculator handoff and back preserve schedule without completing',
      (tester) async {
    final repo = _Repository();
    addTearDown(repo.dispose);
    await open(tester, repo);
    expect(find.textContaining('72.0 L water'), findsWidgets);
    await tap(tester, 'Open mix calculator');
    final calculator = tester.widget<FertilizerMixCalculatorPage>(
      find.byType(FertilizerMixCalculatorPage),
    );
    expect(calculator.initialProduct, FertilizerProduct.calciumNitrate);
    expect(calculator.initialValues!.plantCount, 288);
    expect(calculator.initialValues!.concentrationGramsPerLitre, 2);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Fertilizer Schedule'), findsOneWidget);
    expect(repo.calls, 0);
  });
  testWidgets(
      'cancel confirmation leaves unchanged; explicit completion waits for server and prevents duplicates',
      (tester) async {
    final repo = _Repository();
    addTearDown(repo.dispose);
    await open(tester, repo);
    await tap(tester, 'Cancel feeding');
    await tap(tester, 'Go back');
    expect(repo.calls, 0);
    await tap(tester, 'Mark completed');
    repo.pending = Completer<void>();
    await tap(tester, 'Complete');
    expect(repo.calls, 1);
    expect(repo.saved, isNull);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Mark completed'),
          )
          .onPressed,
      isNull,
    );
    repo.pending!.complete();
    await tester.pumpAndSettle();
    expect(repo.saved!.status, FeedingStatus.completed);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Edit feeding'), findsNothing);
  });
  testWidgets('save failure keeps form and values; retry and edit work',
      (tester) async {
    final repo = _Repository();
    addTearDown(repo.dispose);
    await open(tester, repo);
    await tap(tester, 'Edit feeding');
    final plants = find.widgetWithText(TextFormField, 'Plant count');
    await tester.enterText(plants, '0');
    await tap(tester, 'Save feeding');
    expect(repo.calls, 0);
    await tester.ensureVisible(plants);
    await tester.enterText(plants, '300');
    repo.failSave = true;
    await tap(tester, 'Save feeding');
    await tap(tester, 'Confirm date and save');
    expect(find.textContaining('Save was not confirmed.'), findsOneWidget);
    expect(repo.calls, 1);
    repo.failSave = false;
    await tap(tester, 'Retry save');
    await tap(tester, 'Confirm date and save');
    expect(repo.saved!.parameters.plantCount, 300);
    expect(find.text('Fertilizer Schedule'), findsOneWidget);
  });
  testWidgets(
      'account switch while confirmation open clears old data and cannot act for new user',
      (tester) async {
    final repo = _Repository();
    addTearDown(repo.dispose);
    await open(tester, repo);
    await tap(tester, 'Mark completed');
    repo.isCurrentOwner = false;
    repo.auth.add('bob');
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.textContaining('Your account changed.'), findsOneWidget);
    expect(find.text('Calcium Nitrate'), findsNothing);
    expect(repo.calls, 0);
  });
  testWidgets(
      'crop loading failure has retry and no-plan state uses existing Designer',
      (tester) async {
    final repo = _Repository()..failLoad = true;
    addTearDown(repo.dispose);
    await open(tester, repo);
    expect(
      find.textContaining('Crop plans could not be loaded'),
      findsOneWidget,
    );
    repo.failLoad = false;
    repo.crops = [];
    await tap(tester, 'Retry');
    expect(find.text('Open Designer'), findsOneWidget);
    expect(find.textContaining('No saved crop plans'), findsOneWidget);
  });
  testWidgets(
      '320px and twice text fit list and edit form; keyboard opens confirmation',
      (tester) async {
    tester.view.physicalSize = const Size(320, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = _Repository()..cached = true;
    addTearDown(repo.dispose);
    await open(tester, repo, large: true);
    expect(find.textContaining('Cached schedule'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Mark completed'), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    var reached = false;
    for (var i = 0; i < 30; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus?.context;
      if (focused != null &&
          find
              .descendant(
                  of: find.byWidget(focused.widget),
                  matching: find.text('Mark completed'))
              .evaluate()
              .isNotEmpty) {
        reached = true;
        break;
      }
    }
    expect(reached, true);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(AlertDialog), findsOneWidget);
    await tap(tester, 'Go back');
    expect(tester.takeException(), isNull);
    await tap(tester, 'Edit feeding');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Save feeding'), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('new entry requires explicit date and user quantities and prevents duplicate save', (tester) async {
    final repo = _Repository()..entries = []; addTearDown(repo.dispose);
    await open(tester, repo);
    await tap(tester, 'Add feeding');
    final labels = ['Plant count', 'Water per plant (ml)', 'Concentration (g/L)', 'Tank capacity (L)'];
    final values = ['288', '250', '2', '100'];
    for (var i = 0; i < labels.length; i++) {
      final field = find.widgetWithText(TextFormField, labels[i]);
      await tester.ensureVisible(field); await tester.pumpAndSettle();
      await tester.enterText(field, values[i]);
    }
    await tap(tester, 'Save feeding');
    expect(find.text('Choose a scheduled date and time.'), findsOneWidget);
    expect(repo.calls, 0);
    await tester.drag(find.byType(ListView), const Offset(0, 1500)); await tester.pumpAndSettle();
    await tap(tester, 'Choose date and time');
    await tester.tap(find.text('OK')); await tester.pumpAndSettle();
    await tester.tap(find.text('OK')); await tester.pumpAndSettle();
    await tap(tester, 'Retry save');
    expect(find.text('Confirm scheduled time'), findsOneWidget);
    repo.pending = Completer<void>();
    await tap(tester, 'Confirm date and save');
    expect(repo.calls, 1); expect(repo.saved, isNull);
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Waiting for cloud confirmation…')).onPressed, isNull);
    repo.pending!.complete(); await tester.pumpAndSettle();
    expect(repo.saved!.cropId, 'crop-a');
    expect(repo.saved!.calculation.waterLitres, 72);
  });

  testWidgets('list stream failure retries; pending metadata is not presented as confirmed', (tester) async {
    final repo = _Repository(); addTearDown(repo.dispose);
    await open(tester, repo);
    repo.changes.addError(StateError('permission denied')); await tester.pump();
    expect(find.text('Schedule could not be loaded.'), findsOneWidget);
    await tap(tester, 'Retry');
    repo.changes.add(FeedingListing(repo.entries, hasPendingWrites: true)); await tester.pump();
    expect(find.textContaining('Pending changes'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Mark completed'), 200, scrollable: find.byType(Scrollable).first);
    await tester.pump(const Duration(milliseconds: 350));
    expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Mark completed')).onPressed, isNull);
  });

  testWidgets('logout during pending completion hides old view and ignores late result', (tester) async {
    final repo = _Repository(); addTearDown(repo.dispose);
    await open(tester, repo);
    await tap(tester, 'Mark completed');
    repo.pending = Completer<void>();
    await tap(tester, 'Complete');
    repo.isCurrentOwner = false; repo.auth.add(null); await tester.pump();
    expect(find.textContaining('Your account changed.'), findsOneWidget);
    repo.pending!.complete(); await tester.pumpAndSettle();
    expect(find.text('Completed'), findsNothing);
    expect(repo.calls, 1);
  });
}
