import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_gebere/features/greenhouse_designer/data/greenhouse_plan_repository.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_designer_module.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_location_page.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_materials_page.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_plan_success_page.dart';
import 'package:smart_gebere/features/growing_operations/data/firestore_fertilizer_schedule_repository.dart';
import 'package:smart_gebere/features/growing_operations/presentation/fertilizer_schedule_page.dart';
import 'package:smart_gebere/features/harvest/data/harvest_repository.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class _Auth extends Mock implements FirebaseAuth {}

class _User extends Mock implements User {}

class _FailingPlanRepository extends GreenhousePlanRepository {
  _FailingPlanRepository(
    FakeFirebaseFirestore firestore, {
    required this.throwError,
  }) : super(firestore: firestore, localStore: _MemoryPlanStore());
  final bool throwError;

  @override
  Future<GreenhousePlanSaveResult> savePlan(
    String ownerUid,
    GreenhousePlan plan,
  ) async {
    if (throwError) {
      throw FirebaseException(
        plugin: 'cloud_firestore',
        code: 'permission-denied',
      );
    }
    return GreenhousePlanSaveResult(
      plan: plan,
      cloudSynced: false,
      errorCode: 'unavailable',
    );
  }
}

// The Designer can open directly on its setup form or show an entry action.
// Accept both supported entry labels without skipping the setup assertions.
Future<void> _openPlanSetupIfNeeded(WidgetTester tester) async {
  if (find.byType(TextFormField).evaluate().length >= 5) return;

  for (final label in <String>[
    'New Greenhouse Plan',
    'Create greenhouse plan',
  ]) {
    final entry = find.text(label);
    if (entry.evaluate().isNotEmpty) {
      await tester.ensureVisible(entry);
      await tester.tap(entry);
      await tester.pumpAndSettle();
      return;
    }
  }

  final displayedTexts = tester
      .widgetList<Text>(find.byType(Text))
      .map((widget) => widget.data)
      .whereType<String>()
      .where((value) => value.isNotEmpty)
      .toList();
  fail('Designer setup entry not found. Rendered text: $displayedTexts');
}

Future<void> _revealCropButton(WidgetTester tester) async {
  final button = find.widgetWithText(TextButton, 'Select crop');
  for (var i = 0; i < 15 && button.hitTestable().evaluate().isEmpty; i++) {
    await tester.drag(find.byType(ListView).first, const Offset(0, -200));
    await tester.pumpAndSettle();
  }
  expect(button.hitTestable(), findsOneWidget);
}

Future<void> _fillSetup(WidgetTester tester) async {
  for (final item in [
    ('plan-name', 'North greenhouse'),
    ('plan-length', '12'),
    ('plan-width', '6'),
    ('plan-height', '2'),
  ]) {
    final field = find.byKey(Key(item.$1));
    await tester.scrollUntilVisible(
      field,
      100,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(field);
    await tester.enterText(field, item.$2);
  }
  await tester.ensureVisible(find.text('Additional settings'));
  await tester.tap(find.text('Additional settings'));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byKey(const Key('plan-budget')));
  await tester.enterText(find.byKey(const Key('plan-budget')), '250');
}

// A button at the bottom of a lazy scrollable may not exist in the widget
// tree yet, so scrollUntilVisible must run before ensureVisible / tap.
Future<void> _advanceToFarmLocation(WidgetTester tester) async {
  final continueButton = find.text('Next');
  if (continueButton.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      continueButton,
      240,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(continueButton);
  await tester.tap(continueButton);
  await tester.pumpAndSettle();
}

// Dropdown labels belong to InputDecoration rather than dedicated Text widgets.
// Use the actual typed controls and scroll inside the location page's ListView.
Future<void> _completeFarmLocation(WidgetTester tester) async {
  expect(find.byType(GreenhouseLocationPage), findsOneWidget);
  final pageScroll = find
      .descendant(
        of: find.byType(GreenhouseLocationPage),
        matching: find.byType(Scrollable),
      )
      .first;

  final climate = find.byType(DropdownButtonFormField<GreenhouseClimateZone>);
  await tester.scrollUntilVisible(climate, 180, scrollable: pageScroll);
  await tester.tap(climate);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Tropical').last);
  await tester.pumpAndSettle();

  final water = find.byType(DropdownButtonFormField<GreenhouseWaterSource>);
  await tester.scrollUntilVisible(water, 180, scrollable: pageScroll);
  await tester.tap(water);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Well').last);
  await tester.pumpAndSettle();

  final continueButton = find.text('Continue to greenhouse design');
  await tester.scrollUntilVisible(
    continueButton,
    180,
    scrollable: pageScroll,
  );
  await tester.tap(continueButton);
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.text('Growing details'));
  await tester.tap(find.text('Growing details'));
  await tester.pumpAndSettle();
}

// The current Designer separates review/materials, saving and the success
// screen. This helper deliberately does not bypass any of those screens.
Future<void> _reviewMaterialsAndSave(WidgetTester tester) async {
  final reviewAction = find.text('Next');
  await tester.scrollUntilVisible(
    reviewAction,
    240,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(reviewAction);
  await tester.pumpAndSettle();
  expect(find.byType(GreenhouseMaterialsPage), findsOneWidget);

  final saveAction = find.text('Next: Save');
  await tester.scrollUntilVisible(
    saveAction,
    240,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(saveAction);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final scenario in [
    'legacy',
    'new',
    'ineligible',
    'cloud error',
    'save error',
  ]) {
    final createNew = scenario != 'legacy';
    testWidgets('Schedule production Designer flow: $scenario', (tester) async {
      await HarvestRepository.instance.loadCropLibrary();
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final firestore = FakeFirebaseFirestore();
      final repository = scenario.contains('error')
          ? _FailingPlanRepository(
              firestore,
              throwError: scenario == 'save error',
            )
          : GreenhousePlanRepository(
              firestore: firestore,
              localStore: _MemoryPlanStore(),
            );
      final auth = _Auth();
      final user = _User();
      when(() => user.uid).thenReturn('owner-1');
      when(() => auth.currentUser).thenReturn(user);
      when(auth.authStateChanges).thenAnswer((_) => const Stream.empty());
      final schedule = FirestoreFertilizerScheduleRepository(
        ownerUid: 'owner-1',
        firestore: firestore,
        auth: auth,
      );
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
            repository: schedule,
            designerRepository: repository,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('No cloud-saved active crops'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Add feeding'),
            )
            .onPressed,
        isNull,
      );
      await tester
          .tap(find.text(createNew ? 'New Crop Plan' : 'Open Designer'));
      await tester.pumpAndSettle();
      expect(find.byType(GreenhouseDesignerModule), findsOneWidget);

      await _openPlanSetupIfNeeded(tester);
      await _fillSetup(tester);
      await _advanceToFarmLocation(tester);

      final locationFields = find.byType(TextFormField);
      await tester.enterText(locationFields.at(0), '6.9271');
      await tester.enterText(locationFields.at(1), '79.8612');
      await _completeFarmLocation(tester);

      expect(find.text('Length: 12.0 m'), findsOneWidget);
      expect(find.text('Growing details'), findsOneWidget);
      if (scenario != 'ineligible') {
        await tester.scrollUntilVisible(
          find.text('Select crop'),
          240,
          scrollable: find.byType(Scrollable).first,
        );
        await _revealCropButton(tester);
        await tester.tap(find.widgetWithText(TextButton, 'Select crop'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.tap(find.text('Tomato').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Use crop in this greenhouse'));
        await tester.pumpAndSettle();
        expect(find.text('Start Tomato cycle'), findsOneWidget);
        await tester.tap(find.text('Start crop'));
        await tester.pumpAndSettle();
      }
      await _reviewMaterialsAndSave(tester);
      if (!createNew && !scenario.contains('error')) {
        // Legacy entry has no completion callback; its successful save shows
        // the Success page until the farmer opens the dashboard.
        expect(find.byType(GreenhousePlanSuccessPage), findsOneWidget);
        await tester.tap(find.text('View Plan Details'));
        await tester.pumpAndSettle();
      }

      if (scenario.contains('error')) {
        expect(find.byType(GreenhouseDesignerModule), findsOneWidget);
        expect(
          find.textContaining(
            scenario == 'save error'
                ? 'Could not save this plan'
                : 'cloud sync failed',
          ),
          findsWidgets,
        );
        expect(find.text('Crop plan saved and selected.'), findsNothing);
        expect(await schedule.loadCrops(), isEmpty);
        // The Materials page's back arrow returns to Design; system back
        // leaves the Designer route and restores the Schedule screen.
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(FertilizerSchedulePage), findsOneWidget);
        expect(find.text('Crop plan saved and selected.'), findsNothing);
        await tester.pumpWidget(const SizedBox());
        return;
      }
      if (scenario == 'ineligible') {
        expect(find.byType(GreenhouseDesignerModule), findsNothing);
        expect(
          find.textContaining('No cloud-saved active crops yet.'),
          findsWidgets,
        );
        expect(find.text('Crop plan saved and selected.'), findsNothing);
        expect(await schedule.loadCrops(), isEmpty);
        expect(
          tester
              .widget<DropdownButtonFormField<String>>(
                find.byType(DropdownButtonFormField<String>),
              )
              .initialValue,
          isNull,
        );
        await tester.pumpWidget(const SizedBox());
        return;
      }

      if (!createNew) {
        expect(find.text('Greenhouse dashboard'), findsOneWidget);
        expect(find.textContaining('LKR 250000.00'), findsOneWidget);
        expect(find.text('Plant positions'), findsOneWidget);
        expect(find.text('8 rows × 26 × 2 tiers'), findsOneWidget);
        expect(find.text('Tomato'), findsOneWidget);
      } else {
        expect(find.text('Crop plan saved and selected.'), findsOneWidget);
        expect(find.byType(GreenhouseDesignerModule), findsNothing);
        expect(find.text('North greenhouse — Tomato'), findsOneWidget);
      }
      final stored = await firestore.collection('Farmers').doc('owner-1').get();
      final planData =
          (stored.data()!['greenhousePlans'] as List).single as Map;
      expect(planData['name'], 'North greenhouse');
      expect(planData['lengthMeters'], 12);
      expect(planData['widthMeters'], 6);
      expect(planData['budgetLkr'], 250000);
      expect(stored.data()!.containsKey('crops'), false);
      final eligible = (await schedule.loadCrops()).single;
      expect(eligible.source, 'greenhousePlans');
      expect(
        eligible.id,
        '${planData['id']}:${(planData['activeCrop'] as Map)['plantedAt']}',
      );
      if (!createNew) {
        await tester.tap(find.byTooltip('Return to Schedule'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('No cloud-saved active crops'),
          findsNothing,
        );
        await tester.tap(find.text('All crop plans'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('North greenhouse — Tomato').last);
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Add feeding'));
      await tester.pumpAndSettle();
      expect(find.text('North greenhouse — Tomato'), findsOneWidget);
      expect(find.text('Add feeding'), findsOneWidget);
      final fields = [
        'Plant count',
        'Water per plant (ml)',
        'Concentration (g/L)',
        'Tank capacity (L)',
      ];
      final values = ['10', '250', '2', '100'];
      for (var i = 0; i < fields.length; i++) {
        final field = find.widgetWithText(TextFormField, fields[i]);
        await tester.scrollUntilVisible(
          field,
          100,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(field);
        await tester.enterText(field, values[i]);
      }
      await tester.scrollUntilVisible(
        find.text('Choose date and time'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Choose date and time'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Save feeding'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Save feeding'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm date and save'));
      await tester.pumpAndSettle();
      final entries = await firestore
          .collection('Farmers/owner-1/fertilizer_entries')
          .get();
      expect(entries.docs.single.data()['cropSource'], 'greenhousePlans');
      expect(entries.docs.single.data()['cropId'], eligible.id);
      expect(entries.docs.single.data()['cropIndex'], 0);
      final loaded = (await schedule.watch().first).entries.single;
      final parent = firestore.doc('Farmers/owner-1');
      await parent.update({
        'greenhousePlans': [
          {...planData, 'id': 'other-plan'},
          planData,
        ],
      });
      await schedule.save(loaded);
      expect(
        (await entries.docs.single.reference.get()).data()!['cropIndex'],
        1,
      );
      final active = Map<String, dynamic>.from(planData['activeCrop'] as Map);
      await parent.update({
        'greenhousePlans': [
          {
            ...planData,
            'activeCrop': {...active, 'plantedAt': '2027-01-01T00:00:00.000'},
          }
        ],
      });
      await expectLater(schedule.save(loaded), throwsStateError);
      expect((await schedule.loadCrops()).single.id, isNot(loaded.cropId));
      await parent.update({
        'greenhousePlans': [
          {...planData, 'ownerUid': 'other-user'},
        ],
      });
      await expectLater(schedule.loadCrops(), throwsFormatException);
      final noCrop = Map<String, dynamic>.from(planData)..remove('activeCrop');
      await parent.update({
        'greenhousePlans': [noCrop],
      });
      expect(await schedule.loadCrops(), isEmpty);
      await parent.update({
        'greenhousePlans': [
          {
            ...planData,
            'activeCrop': {...active, 'endedAt': '2026-11-05T00:00:00.000'},
          }
        ],
      });
      expect(await schedule.loadCrops(), isEmpty);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('Designer wizard completes setup, location, crop and dashboard',
      (tester) async {
    await HarvestRepository.instance.loadCropLibrary();
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final firestore = FakeFirebaseFirestore();
    final repository = GreenhousePlanRepository(
      firestore: firestore,
      localStore: _MemoryPlanStore(),
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: GreenhouseDesignerModule(
          ownerUid: 'owner-1',
          repository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _openPlanSetupIfNeeded(tester);
    await _fillSetup(tester);
    await _advanceToFarmLocation(tester);

    final locationFields = find.byType(TextFormField);
    await tester.enterText(locationFields.at(0), '6.9271');
    await tester.enterText(locationFields.at(1), '79.8612');
    await _completeFarmLocation(tester);

    expect(find.text('Length: 12.0 m'), findsOneWidget);
    expect(find.text('Growing details'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Select crop'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await _revealCropButton(tester);
    await tester.tap(find.widgetWithText(TextButton, 'Select crop'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Tomato').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use crop in this greenhouse'));
    await tester.pumpAndSettle();
    expect(find.text('Start Tomato cycle'), findsOneWidget);
    await tester.tap(find.text('Start crop'));
    await tester.pumpAndSettle();
    await _reviewMaterialsAndSave(tester);
    expect(find.byType(GreenhousePlanSuccessPage), findsOneWidget);
    await tester.tap(find.text('View Plan Details'));
    await tester.pumpAndSettle();

    expect(find.text('Greenhouse dashboard'), findsOneWidget);
    expect(find.textContaining('LKR 250000.00'), findsOneWidget);
    expect(find.text('Plant positions'), findsOneWidget);
    expect(find.text('8 rows × 26 × 2 tiers'), findsOneWidget);
    expect(find.text('Tomato'), findsOneWidget);
    final stored = await firestore.collection('Farmers').doc('owner-1').get();
    final planData = (stored.data()!['greenhousePlans'] as List).single as Map;
    expect(stored.data()!['greenhousePlans'], hasLength(1));
    expect(planData['name'], 'North greenhouse');
    expect(planData['lengthMeters'], 12);
    expect(planData['widthMeters'], 6);
    expect(planData['budgetLkr'], 250000);
  });
}

class _MemoryPlanStore implements GreenhousePlanLocalStore {
  final Map<String, List<GreenhousePlan>> _plans = {};

  @override
  Future<List<GreenhousePlan>> load(String ownerUid) async =>
      List<GreenhousePlan>.of(_plans[ownerUid] ?? const []);

  @override
  Future<void> save(String ownerUid, List<GreenhousePlan> plans) async {
    if (plans.any((plan) => plan.ownerUid != ownerUid)) {
      throw ArgumentError('Owner mismatch');
    }
    _plans[ownerUid] = List<GreenhousePlan>.of(plans);
  }
}
