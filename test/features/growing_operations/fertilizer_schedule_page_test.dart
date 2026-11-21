import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_gebere/features/greenhouse_designer/data/greenhouse_plan_repository.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_designer_module.dart';
import 'package:smart_gebere/features/growing_operations/data/in_memory_demo_fertilizer_recipe_repository.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_feeding_entry.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_mix_calculation.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_recipe.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_schedule_repository.dart';
import 'package:smart_gebere/features/growing_operations/presentation/fertilizer_growth_stage_panel.dart';
import 'package:smart_gebere/features/growing_operations/presentation/fertilizer_mix_calculator_page.dart';
import 'package:smart_gebere/features/growing_operations/presentation/fertilizer_schedule_page.dart';
import 'package:smart_gebere/features/growing_operations/presentation/fertilizer_schedule_widgets.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

FertilizerFeedingEntry _entry({String notes = ''}) => FertilizerFeedingEntry(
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
      notes: notes,
    );

class _DesignerRepository extends Mock implements GreenhousePlanRepository {}

class _FailingNavigator extends Navigator {
  const _FailingNavigator({required super.onGenerateRoute});

  @override
  NavigatorState createState() => _FailingNavigatorState();
}

class _FailingNavigatorState extends NavigatorState {
  @override
  Future<T?> push<T extends Object?>(Route<T> route) =>
      Future<T?>.error(StateError('Navigation failed'));
}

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
  Exception? loadError;
  Completer<List<FeedingCrop>>? cropLoading;
  bool failSave = false;
  Exception? saveError;
  bool cached = false;
  Completer<void>? pending;
  int calls = 0;
  int cropLoads = 0;
  int deleteCalls = 0;
  bool failDelete = false;
  Completer<void>? pendingDelete;
  FertilizerFeedingEntry? saved;
  @override
  Stream<String?> get authChanges => auth.stream;
  @override
  Future<List<FeedingCrop>> loadCrops() async {
    cropLoads++;
    if (loadError != null) throw loadError!;
    if (cropLoading != null) return cropLoading!.future;
    if (failLoad) throw StateError('load failed');
    return crops;
  }

  @override
  Stream<FeedingListing> watch() async* {
    yield FeedingListing(entries, fromCache: cached);
    yield* changes.stream;
  }

  int _nextId = 0;
  @override
  String newId() => 'new-entry-${_nextId++}';
  @override
  Future<void> save(FertilizerFeedingEntry entry, {bool create = false}) async {
    calls++;
    if (pending != null) await pending!.future;
    if (saveError != null) throw saveError!;
    if (failSave) throw StateError('save denied');
    saved = entry;
    entries = [
      for (final previous in entries)
        if (previous.id != entry.id) previous,
      entry,
    ];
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
  testWidgets('New Crop Plan navigation failure allows retry without success',
      (tester) async {
    final repo = _Repository();
    addTearDown(repo.dispose);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        home: _FailingNavigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => FertilizerSchedulePage(repository: repo),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('New Crop Plan'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not open or reload'), findsOneWidget);
    expect(find.text('Crop plan saved and selected.'), findsNothing);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'New Crop Plan'),
          )
          .onPressed,
      isNotNull,
    );
    expect(repo.cropLoads, 1);
    expect(repo.entries.single.id, 'one');
    expect(tester.takeException(), isNull);
  });
  for (final outcome in ['cancel', 'eligible', 'missing', 'load error']) {
    testWidgets('New Crop Plan return: $outcome preserves feeding records',
        (tester) async {
      tester.view.physicalSize = const Size(340, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = _Repository();
      addTearDown(repo.dispose);
      final designer = _DesignerRepository();
      when(() => designer.loadPlans(any())).thenAnswer(
        (_) async =>
            const GreenhousePlanLoadResult(plans: [], fromLocalCache: false),
      );
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [AppLocalizations.delegate],
          home: FertilizerSchedulePage(
            repository: repo,
            designerRepository: designer,
            initialCropId: 'crop-a',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('New Crop Plan'), findsOneWidget);
      expect(tester.takeException(), isNull);
      final createButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'New Crop Plan'),
      );
      createButton.onPressed!();
      createButton.onPressed!();
      await tester.pumpAndSettle();
      expect(find.byType(GreenhouseDesignerModule), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(
              find.ancestor(
                of: find.text('New Crop Plan', skipOffstage: false),
                matching: find.byType(FilledButton, skipOffstage: false),
              ),
            )
            .onPressed,
        isNull,
      );
      final module = tester.widget<GreenhouseDesignerModule>(
        find.byType(GreenhouseDesignerModule),
      );
      expect(module.openCreateFlow, isTrue);
      expect(module.onPlanSaved, isNotNull);
      final context = tester.element(find.byType(GreenhouseDesignerModule));
      if (outcome == 'eligible') {
        repo.crops = [
          ...repo.crops,
          const FeedingCrop(
            'new-plan:date',
            'New tomatoes',
            source: 'greenhousePlans',
          ),
        ];
      }
      if (outcome == 'load error') repo.failLoad = true;
      Navigator.of(context).pop(outcome == 'cancel' ? null : 'new-plan');
      await tester.pumpAndSettle();
      expect(repo.entries.map((e) => e.id), ['one']);
      expect(repo.calls, 0);
      final dropdown = tester.widget<DropdownButtonFormField<String>>(
        find.byType(DropdownButtonFormField<String>),
      );
      expect(
        dropdown.initialValue,
        outcome == 'eligible' ? 'new-plan:date' : 'crop-a',
      );
      expect(repo.cropLoads, outcome == 'cancel' ? 1 : 2);
      expect(
        find.text('Crop plan saved and selected.'),
        outcome == 'eligible' ? findsOneWidget : findsNothing,
      );
      if (outcome == 'missing') {
        expect(
          find.text("Plan saved. Pull to refresh if it isn't listed yet"),
          findsOneWidget,
        );
      }
      if (outcome == 'load error') {
        expect(find.textContaining('Could not open or reload'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  }
  for (final failure in <Exception>[
    FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
    FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
    const FormatException('Bad plan'),
  ]) {
    testWidgets('crop read failure $failure never shows empty state',
        (tester) async {
      final repo = _Repository()..loadError = failure;
      addTearDown(repo.dispose);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: const [AppLocalizations.delegate],
          home: FertilizerSchedulePage(repository: repo),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('No cloud-saved active crops'), findsNothing);
      expect(find.text('Add feeding'), findsNothing);
      final message = failure is FormatException
          ? 'format or ownership'
          : (failure as FirebaseException).code == 'permission-denied'
              ? 'Permission denied'
              : 'Check your connection';
      expect(find.textContaining(message), findsOneWidget);
    });
  }
  testWidgets('pending crop read is loading, not empty', (tester) async {
    final repo = _Repository()..cropLoading = Completer<List<FeedingCrop>>();
    addTearDown(repo.dispose);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        home: FertilizerSchedulePage(repository: repo),
      ),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.textContaining('No cloud-saved active crops'), findsNothing);
    repo.cropLoading!.complete([]);
    await tester.pumpAndSettle();
    expect(find.textContaining('No cloud-saved active crops'), findsOneWidget);
  });
  Future<void> open(
    WidgetTester tester,
    _Repository repo, {
    bool large = false,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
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
    final finder = find.byType(AlertDialog).evaluate().isEmpty
        ? find.text(text)
        : find
            .descendant(of: find.byType(AlertDialog), matching: find.text(text))
            .last;
    if (find.byType(AlertDialog).evaluate().isEmpty &&
        find.byType(ListView).evaluate().isNotEmpty) {
      await tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find
            .descendant(
              of: find.byType(ListView).last,
              matching: find.byType(Scrollable),
            )
            .first,
      );
    } else {
      await tester.ensureVisible(finder);
    }
    await tester.pump(const Duration(milliseconds: 350));
    await tester.ensureVisible(finder.last);
    await tester.pump();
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
    await tester.scrollUntilVisible(
      find.text('72 L'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('72 L'), findsOneWidget);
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
  testWidgets('desktop content is centered and related quantities share a row',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = _Repository();
    addTearDown(repo.dispose);
    await open(tester, repo);
    final panel = tester.getRect(find.byType(SchedulePanel).first);
    expect(panel.width, lessThanOrEqualTo(968));
    expect(panel.left, greaterThan(200));
    await tap(tester, 'Edit feeding');
    final plants =
        tester.getRect(find.widgetWithText(TextFormField, 'Plant count'));
    final water = tester
        .getRect(find.widgetWithText(TextFormField, 'Water per plant (ml)'));
    expect(plants.top, water.top);
    expect(water.left, greaterThan(plants.left));
    await tap(tester, 'Cancel');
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
    expect(
      find.descendant(
        of: find.byType(FeedingStatusLabel),
        matching: find.text('Completed'),
      ),
      findsOneWidget,
    );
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
    await tester.pumpAndSettle();
    await tap(tester, 'Save feeding');
    expect(repo.calls, 0);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Enter at least 1 plant.'), findsOneWidget);
    await tester.ensureVisible(plants);
    await tester.enterText(plants, '300');
    await tester.pumpAndSettle();
    repo.failSave = true;
    await tap(tester, 'Save feeding');
    await tap(tester, 'Confirm date and save');
    expect(find.textContaining('Save was not confirmed.'), findsOneWidget);
    expect(repo.calls, 1);
    repo.failSave = false;
    await tap(tester, 'Retry save');
    await tap(tester, 'Confirm date and save');
    expect(repo.saved!.parameters.plantCount, 300);
    expect(repo.saved!.utcOffsetMinutes, 330);
    expect(find.text('Fertilizer Schedule'), findsOneWidget);
  });
  testWidgets(
      'permission-denied is actionable and preserves values without claiming success',
      (tester) async {
    final repo = _Repository()
      ..saveError = FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
        message: 'private server detail',
      );
    addTearDown(repo.dispose);
    await open(tester, repo);
    await tap(tester, 'Edit feeding');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Plant count'),
      '300',
    );
    await tester.pumpAndSettle();
    await tap(tester, 'Save feeding');
    await tap(tester, 'Confirm date and save');
    expect(find.textContaining('permission-denied'), findsOneWidget);
    expect(
      find.textContaining('authorized project maintainer'),
      findsOneWidget,
    );
    expect(find.textContaining('private server detail'), findsNothing);
    expect(find.textContaining('Feeding saved.'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(
      tester
          .widget<TextFormField>(
            find.widgetWithText(TextFormField, 'Plant count'),
          )
          .controller!
          .text,
      '300',
    );
    repo.saveError = null;
    await tap(tester, 'Retry save');
    await tap(tester, 'Confirm date and save');
    expect(repo.calls, 2);
    expect(repo.saved!.parameters.plantCount, 300);
  });
  testWidgets(
      'create selects another Designer crop, handles picker cancellation and reveals acknowledged entry',
      (tester) async {
    final repo = _Repository()
      ..entries = []
      ..crops = [
        const FeedingCrop('crop-a', 'Tomatoes'),
        const FeedingCrop(
          'greenhouse-b:2026-11-05T10:00:00.000',
          'XYZ — Tomato',
          source: 'greenhousePlans',
        ),
      ];
    addTearDown(repo.dispose);
    await open(tester, repo);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Completed'));
    await tester.pumpAndSettle();
    await tap(tester, 'Add feeding');
    await tester.tap(find.byType(DropdownButtonFormField<String>).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('XYZ — Tomato').last);
    await tester.pumpAndSettle();
    final labels = [
      'Plant count',
      'Water per plant (ml)',
      'Concentration (g/L)',
      'Tank capacity (L)',
    ];
    final values = ['10', '250', '2', '100'];
    for (var i = 0; i < labels.length; i++) {
      final field = find.widgetWithText(TextFormField, labels[i]);
      await tester.ensureVisible(field);
      await tester.enterText(field, values[i]);
      await tester.pumpAndSettle();
    }
    await tester.drag(find.byType(ListView), const Offset(0, 2000));
    await tester.pumpAndSettle();
    await tap(tester, 'Choose date and time');
    await tester.tap(
      find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.text('Cancel'),
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, 'Save feeding');
    expect(repo.calls, 0);
    expect(find.text('Choose a scheduled date and time.'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, 2000));
    await tester.pumpAndSettle();
    await tap(tester, 'Choose date and time');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(TimePickerDialog),
        matching: find.text('Cancel'),
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, 'Retry save');
    expect(repo.calls, 0);
    await tester.drag(find.byType(ListView), const Offset(0, 2000));
    await tester.pumpAndSettle();
    await tap(tester, 'Choose date and time');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tap(tester, 'Retry save');
    repo.pending = Completer<void>();
    await tap(tester, 'Confirm date and save');
    expect(repo.calls, 1);
    expect(repo.saved, isNull);
    expect(find.textContaining('Feeding saved.'), findsNothing);
    repo.pending!.complete();
    await tester.pumpAndSettle();
    expect(repo.saved!.cropSource, 'greenhousePlans');
    expect(repo.saved!.cropId, repo.crops.last.id);
    expect(repo.saved!.scheduledAt.isUtc, true);
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'All'))
          .selected,
      true,
    );
    await tester.scrollUntilVisible(
      find.byType(FeedingStatusLabel),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byType(FeedingStatusLabel), findsOneWidget);
    expect(find.textContaining('Feeding saved.'), findsOneWidget);
  });
  testWidgets(
      'delete identifies feeding, Cancel preserves it, failure retries and waits for server',
      (tester) async {
    final repo = _Repository();
    addTearDown(repo.dispose);
    await open(tester, repo);
    await tap(tester, 'Delete feeding');
    final dialog = find.byType(AlertDialog);
    expect(
      find.descendant(of: dialog, matching: find.textContaining('Tomatoes')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: dialog,
        matching: find.textContaining('Calcium Nitrate'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: dialog,
        matching: find.textContaining('permanently deleted'),
      ),
      findsOneWidget,
    );
    await tap(tester, 'Cancel');
    expect(repo.deleteCalls, 0);
    repo.failDelete = true;
    await tap(tester, 'Delete feeding');
    await tap(tester, 'Delete');
    expect(repo.deleteCalls, 1);
    expect(find.textContaining('Deletion was not confirmed.'), findsOneWidget);
    repo
      ..failDelete = false
      ..pendingDelete = Completer<void>();
    await tap(tester, 'Retry delete feeding');
    await tap(tester, 'Delete');
    expect(repo.deleteCalls, 2);
    repo.changes.add(const FeedingListing([], hasPendingWrites: true));
    await tester.pump();
    expect(find.text('Deleting feeding…'), findsOneWidget);
    expect(find.text('Feeding deleted.'), findsNothing);
    expect(
      tester
          .widget<TextButton>(
            find.widgetWithText(TextButton, 'Delete feeding'),
          )
          .onPressed,
      isNull,
    );
    repo.pendingDelete!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Feeding deleted.'), findsOneWidget);
    expect(find.byType(FeedingStatusLabel), findsNothing);
  });
  for (final terminal in [FeedingStatus.completed, FeedingStatus.cancelled]) {
    testWidgets('$terminal can be deleted even without a crop', (tester) async {
      final repo = _Repository()
        ..entries = [_entry().transitionTo(terminal)]
        ..crops = [];
      addTearDown(repo.dispose);
      await open(tester, repo);
      await tap(tester, 'Delete feeding');
      await tap(tester, 'Delete');
      expect(repo.deleteCalls, 1);
      expect(find.text('Edit feeding'), findsNothing);
    });
  }
  testWidgets(
      'delete keeps its record through stream errors and restores retry after failure',
      (tester) async {
    final repo = _Repository()
      ..failDelete = true
      ..pendingDelete = Completer<void>();
    addTearDown(repo.dispose);
    await open(tester, repo);
    await tap(tester, 'Delete feeding');
    await tap(tester, 'Delete');
    repo.changes.addError(StateError('temporary read failure'));
    await tester.pump();
    expect(find.text('Deleting feeding…'), findsOneWidget);
    repo.pendingDelete!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Deleting feeding…'), findsNothing);
    expect(find.textContaining('Deletion was not confirmed.'), findsOneWidget);
    expect(
      tester
          .widget<TextButton>(
            find.widgetWithText(TextButton, 'Retry delete feeding'),
          )
          .onPressed,
      isNotNull,
    );
  });
  for (final pending in [false, true]) {
    testWidgets(
        'account switch during delete ${pending ? 'write' : 'confirmation'} hides old account',
        (tester) async {
      final repo = _Repository();
      addTearDown(repo.dispose);
      await open(tester, repo);
      await tap(tester, 'Delete feeding');
      if (pending) {
        repo.pendingDelete = Completer<void>();
        await tap(tester, 'Delete');
      }
      repo.isCurrentOwner = false;
      repo.auth.add('bob');
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.textContaining('Your account changed.'), findsOneWidget);
      if (pending) repo.pendingDelete!.complete();
      await tester.pumpAndSettle();
      expect(find.text('Feeding deleted.'), findsNothing);
      expect(repo.deleteCalls, pending ? 1 : 0);
    });
  }
  testWidgets('status chips filter entries locally and All restores the list',
      (tester) async {
    final repo = _Repository();
    addTearDown(repo.dispose);
    await open(tester, repo);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Completed'));
    await tester.pumpAndSettle();
    expect(find.byType(FeedingStatusLabel), findsNothing);
    expect(find.text('No feeding entries for this selection.'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();
    await tap(tester, 'Cancel feeding');
    await tap(tester, 'Cancel feeding');
    expect(repo.saved!.status, FeedingStatus.cancelled);
    expect(repo.calls, 1);
    expect(find.text('Edit feeding'), findsNothing);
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
    repo
      ..failLoad = false
      ..crops = [];
    await tap(tester, 'Retry');
    expect(find.text('Open Designer'), findsOneWidget);
    expect(find.textContaining('No cloud-saved active crops'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Crop plan unavailable'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Crop plan unavailable'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Add feeding'),
          )
          .onPressed,
      isNull,
    );
    expect(
      tester
          .widget<TextButton>(
            find.widgetWithText(TextButton, 'Edit feeding'),
          )
          .onPressed,
      isNull,
    );
  });
  testWidgets(
      '320px and twice text fit list and edit form; keyboard opens confirmation',
      (tester) async {
    tester.view.physicalSize = const Size(320, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repo = _Repository()
      ..cached = true
      ..crops = [FeedingCrop('crop-a', 'Long crop plan name ' * 20)]
      ..entries = [_entry(notes: 'Long notes\n' * 150)];
    addTearDown(repo.dispose);
    await open(tester, repo, large: true);
    await tester.scrollUntilVisible(
      find.textContaining('Cached schedule'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('Cached schedule'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Mark completed'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    var reached = false;
    for (var i = 0; i < 80; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus?.context;
      if (focused != null &&
          find
              .descendant(
                of: find.byWidget(focused.widget),
                matching: find.text('Mark completed'),
              )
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
    await tester.scrollUntilVisible(
      find.text('Save feeding'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'new entry requires explicit date and user quantities and prevents duplicate save',
      (tester) async {
    final repo = _Repository()..entries = [];
    addTearDown(repo.dispose);
    await open(tester, repo);
    await tap(tester, 'Add feeding');
    final labels = [
      'Plant count',
      'Water per plant (ml)',
      'Concentration (g/L)',
      'Tank capacity (L)',
    ];
    final values = ['288', '250', '2', '100'];
    for (var i = 0; i < labels.length; i++) {
      final field = find.widgetWithText(TextFormField, labels[i]);
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      await tester.enterText(field, values[i]);
    }
    await tap(tester, 'Save feeding');
    expect(find.text('Choose a scheduled date and time.'), findsOneWidget);
    expect(repo.calls, 0);
    await tester.drag(find.byType(ListView), const Offset(0, 1500));
    await tester.pumpAndSettle();
    await tap(tester, 'Choose date and time');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tap(tester, 'Retry save');
    expect(find.text('Confirm scheduled time'), findsOneWidget);
    repo.pending = Completer<void>();
    await tap(tester, 'Confirm date and save');
    expect(repo.calls, 1);
    expect(repo.saved, isNull);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(
              FilledButton,
              'Waiting for cloud confirmation…',
            ),
          )
          .onPressed,
      isNull,
    );
    repo.pending!.complete();
    await tester.pumpAndSettle();
    expect(repo.saved!.cropId, 'crop-a');
    expect(repo.saved!.calculation.waterLitres, 72);
  });

  testWidgets(
      'list stream failure retries; pending metadata is not presented as confirmed',
      (tester) async {
    final repo = _Repository();
    addTearDown(repo.dispose);
    await open(tester, repo);
    repo.changes.addError(StateError('permission denied'));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Schedule could not be loaded.'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Schedule could not be loaded.'), findsOneWidget);
    await tap(tester, 'Retry');
    repo.changes.add(FeedingListing(repo.entries, hasPendingWrites: true));
    await tester.pump();
    expect(find.textContaining('Pending changes'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Mark completed'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 350));
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, 'Mark completed'),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets(
      'logout during pending completion hides old view and ignores late result',
      (tester) async {
    final repo = _Repository();
    addTearDown(repo.dispose);
    await open(tester, repo);
    await tap(tester, 'Mark completed');
    repo.pending = Completer<void>();
    await tap(tester, 'Complete');
    repo.isCurrentOwner = false;
    repo.auth.add(null);
    await tester.pump();
    expect(find.textContaining('Your account changed.'), findsOneWidget);
    repo.pending!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(FeedingStatusLabel), findsNothing);
    expect(repo.calls, 1);
  });

  testWidgets('active Designer crop shows estimates separately from feedings',
      (tester) async {
    final repo = _Repository();
    addTearDown(repo.dispose);
    repo.crops = [
      FeedingCrop(
        'crop-a',
        'Tomatoes',
        source: 'greenhousePlans',
        plantedAt: DateTime.now().subtract(const Duration(days: 10)),
        durationDays: 40,
      ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: FertilizerSchedulePage(
          repository: repo,
          initialCropId: 'crop-a',
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(FertilizerGrowthStagePanel), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Growth-stage timeline'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Growth-stage timeline'));
    await tester.pumpAndSettle();
    expect(find.text('Growth-stage timeline'), findsOneWidget);
    expect(find.text('Sample recommendation'), findsOneWidget);
    expect(find.text('Feeding saved'), findsNothing);
    expect(repo.entries, hasLength(1));
    expect(tester.takeException(), isNull);
  });
}
