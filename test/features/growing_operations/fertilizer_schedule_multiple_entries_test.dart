import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_gebere/features/greenhouse_designer/data/greenhouse_plan_repository.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';
import 'package:smart_gebere/features/growing_operations/data/firestore_fertilizer_schedule_repository.dart';
import 'package:smart_gebere/features/growing_operations/data/in_memory_demo_fertilizer_recipe_repository.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_feeding_entry.dart';
import 'package:smart_gebere/features/growing_operations/presentation/fertilizer_schedule_page.dart';
import 'package:smart_gebere/features/growing_operations/presentation/fertilizer_schedule_widgets.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class _Auth extends Mock implements FirebaseAuth {}

class _User extends Mock implements User {}

class _LocalPlans implements GreenhousePlanLocalStore {
  List<GreenhousePlan> plans = [];
  @override
  Future<List<GreenhousePlan>> load(String ownerUid) async => plans;
  @override
  Future<void> save(String ownerUid, List<GreenhousePlan> value) async {
    plans = value;
  }
}

void main() {
  testWidgets(
      'two form creations for the same Designer crop retain independent IDs and dates after reload',
      (tester) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final db = FakeFirebaseFirestore();
    final auth = _Auth();
    final user = _User();
    when(() => user.uid).thenReturn('fixture-owner');
    when(() => auth.currentUser).thenReturn(user);
    when(auth.authStateChanges).thenAnswer((_) => const Stream.empty());
    final now = DateTime.now();
    final plan = GreenhousePlan(
      id: 'one-greenhouse',
      ownerUid: 'fixture-owner',
      name: 'One greenhouse',
      lengthMeters: 12,
      widthMeters: 6,
      heightMeters: 2,
      budgetLkr: 250000,
      orientation: GreenhouseOrientation.northSouth,
      irrigationMethod: GreenhouseIrrigationMethod.drip,
      layout: const GreenhouseLayout(
        rows: 8,
        columns: 18,
        tiers: 2,
        plantSpacingMeters: 0.5,
        rowSpacingMeters: 0.75,
      ),
      location: const GreenhouseFarmLocation(
        latitude: 6.9,
        longitude: 79.8,
        climateZone: GreenhouseClimateZone.tropical,
        waterSource: GreenhouseWaterSource.well,
      ),
      createdAt: now,
      updatedAt: now,
      activeCrop: GreenhouseCropCycle(
        name: 'Tomato',
        plantedAt: DateTime(2026, 11),
        durationDays: 90,
      ),
    );
    final result =
        await GreenhousePlanRepository(firestore: db, localStore: _LocalPlans())
            .savePlan('fixture-owner', plan);
    expect(result.cloudSynced, true);
    FirestoreFertilizerScheduleRepository repository() =>
        FirestoreFertilizerScheduleRepository(
          ownerUid: 'fixture-owner',
          firestore: db,
          auth: auth,
        );
    final repo = repository();
    final crop = (await repo.loadCrops()).single;
    Future<void> open(FirestoreFertilizerScheduleRepository source) async {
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
            key: UniqueKey(),
            repository: source,
            initialCropId: crop.id,
            recipeRepository: InMemoryDemoFertilizerRecipeRepository(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tap(String label) async {
      final dialog = find.byType(AlertDialog);
      final target = dialog.evaluate().isNotEmpty
          ? find.descendant(of: dialog, matching: find.text(label)).last
          : find.text(label);
      if (dialog.evaluate().isEmpty) {
        await tester.scrollUntilVisible(
          target,
          200,
          scrollable: find
              .descendant(
                of: find.byType(ListView).last,
                matching: find.byType(Scrollable),
              )
              .first,
        );
      } else {
        await tester.ensureVisible(target);
      }
      await tester.pumpAndSettle();
      await tester.tap(target.last);
      await tester.pumpAndSettle();
    }

    Future<void> create(int day) async {
      await tap('Add feeding');
      expect(find.widgetWithText(TextFormField, 'Plant count'), findsOneWidget);
      await tap('Choose date and time');
      await tester.tap(
        find
            .descendant(
              of: find.byType(CalendarDatePicker),
              matching: find.text('$day'),
            )
            .last,
      );
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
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
      await tap('Save feeding');
      await tap('Confirm date and save');
      expect(find.text('Fertilizer Schedule'), findsOneWidget);
    }

    await open(repo);
    await create(10);
    final first = (await repo.watch().first).entries.single;
    await create(11);
    final two = (await repo.watch().first).entries;
    expect(two.length, 2);
    expect(two.map((e) => e.id).toSet().length, 2);
    expect(two.map((e) => e.cropId).toSet(), {crop.id});
    expect(two.map((e) => e.scheduledAt.toLocal().day), [10, 11]);
    expect(two.first.id, first.id);
    expect(
      find
          .descendant(
            of: find.byKey(ValueKey('feeding-${two.last.id}')),
            matching: find.byType(FeedingStatusLabel),
          )
          .hitTestable(),
      findsOneWidget,
      reason:
          'The later second save must be visible without scrolling past the earlier feeding.',
    );
    expect(find.text('2 feedings'), findsOneWidget);
    expect(find.text('Just saved'), findsOneWidget);
    final restarted = repository();
    await open(restarted);
    await tap('Refresh');
    expect(find.text('2 feedings'), findsOneWidget);
    expect(find.text('Just saved'), findsNothing);
    final reloaded = (await restarted.watch().first).entries;
    expect(reloaded.map((e) => e.id), two.map((e) => e.id));
    expect(reloaded.map((e) => e.scheduledAt), two.map((e) => e.scheduledAt));
    for (final entry in reloaded) {
      final card = find.byKey(ValueKey('feeding-${entry.id}'));
      await tester.scrollUntilVisible(
        card,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(card, findsOneWidget);
    }
    // Mutations target an entry ID, never the shared plan/crop ID.
    final a = reloaded.first;
    final b = reloaded.last;
    final edited = FertilizerFeedingEntry(
      id: a.id,
      cropId: a.cropId,
      cropSource: a.cropSource,
      product: a.product,
      parameters: a.parameters,
      scheduledAt: a.scheduledAt,
      utcOffsetMinutes: a.utcOffsetMinutes,
      notes: 'Only this feeding changed',
    );
    await restarted.save(edited);
    await restarted.save(edited.transitionTo(FeedingStatus.completed));
    expect(
      FirestoreFertilizerScheduleRepository.decode(
        b.id,
        (await db.doc('Farmers/fixture-owner/fertilizer_entries/${b.id}').get())
            .data()!,
      ).status,
      FeedingStatus.scheduled,
    );
    await restarted.save(b.transitionTo(FeedingStatus.cancelled));
    expect(
      FirestoreFertilizerScheduleRepository.decode(
        a.id,
        (await db.doc('Farmers/fixture-owner/fertilizer_entries/${a.id}').get())
            .data()!,
      ).status,
      FeedingStatus.completed,
    );
    await restarted.delete(a.id);
    final remaining = (await restarted.watch().first).entries.single;
    expect(remaining.id, b.id);
    expect(remaining.status, FeedingStatus.cancelled);
    expect(remaining.scheduledAt, b.scheduledAt);
    expect(remaining.notes, '');
    expect(
      (await db.doc('Farmers/fixture-owner').get()).data()!['greenhousePlans'],
      [result.plan.toJson()],
    );
    await tester.pumpWidget(const SizedBox());
  });
}
