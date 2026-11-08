import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_gebere/features/growing_operations/data/firestore_fertilizer_schedule_repository.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_feeding_entry.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_mix_calculation.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_recipe.dart';

class _Auth extends Mock implements FirebaseAuth {}

class _User extends Mock implements User {}

void main() {
  late FakeFirebaseFirestore db;
  late _Auth auth;
  late FirestoreFertilizerScheduleRepository repo;
  FertilizerFeedingEntry entry({String id = 'entry', String crop = 'crop-a'}) =>
      FertilizerFeedingEntry(
        id: id,
        cropId: crop,
        product: FertilizerProduct.potassiumSulfate,
        parameters: const FertilizerMixParameters(
          plantCount: 288,
          waterPerPlantMl: 250,
          concentrationGramsPerLitre: 2,
          tankCapacityLitres: 100,
        ),
        scheduledAt: DateTime.utc(2026, 11, 2, 10),
        utcOffsetMinutes: 330,
      );
  setUp(() async {
    db = FakeFirebaseFirestore();
    auth = _Auth();
    final user = _User();
    when(() => user.uid).thenReturn('alice');
    when(() => auth.currentUser).thenReturn(user);
    repo = FirestoreFertilizerScheduleRepository(
      ownerUid: 'alice',
      firestore: db,
      auth: auth,
    );
    await db.doc('Farmers/alice').set({
      'crops': [
        {'id': 'crop-a', 'name': 'Tomatoes'},
      ],
    });
  });
  test(
      'save, list, recreate repository, edit and complete retain original product and inputs',
      () async {
    expect((await repo.loadCrops()).single.name, 'Tomatoes');
    await repo.save(entry(), create: true);
    final restarted = FirestoreFertilizerScheduleRepository(
      ownerUid: 'alice',
      firestore: db,
      auth: auth,
    );
    final loaded = (await restarted.watch().first).entries.single;
    expect(loaded.product, FertilizerProduct.potassiumSulfate);
    expect(loaded.calculation.waterLitres, 72);
    expect(loaded.calculation.fertilizerGrams, 144);
    expect(loaded.scheduledAt.toUtc(), DateTime.utc(2026, 11, 2, 10));
    await restarted.save(loaded);
    await restarted.save(loaded.transitionTo(FeedingStatus.completed));
    expect(
      (await restarted.watch().first).entries.single.status,
      FeedingStatus.completed,
    );
    await expectLater(restarted.save(loaded), throwsStateError);
    final data =
        (await db.doc('Farmers/alice/fertilizer_entries/entry').get()).data()!;
    expect(data['completedAt'], isNotNull);
    expect(data.containsKey('fertilizerGrams'), false);
    expect((await db.doc('Farmers/alice').get()).data()!['crops'], [
      {'id': 'crop-a', 'name': 'Tomatoes'},
    ]);
  });
  test(
      'legacy crop metadata exposes an optional growth cycle without changing ids',
      () async {
    final plantedAt = DateTime.utc(2026).toIso8601String();
    await db.doc('Farmers/alice').update({
      'crops': [
        {
          'id': 'crop-a',
          'name': 'Tomatoes',
          'plantedAt': plantedAt,
          'durationDays': 90,
        },
      ],
    });

    final crop = (await repo.loadCrops()).single;
    expect(crop.id, 'crop-a');
    expect(crop.plantedAt, DateTime.parse(plantedAt));
    expect(crop.durationDays, 90);
    expect(crop.hasGrowthCycle, isTrue);
  });
  test(
      'resolves original unfiltered array index after reordering and rejects missing crop',
      () async {
    await db.doc('Farmers/alice').update({
      'crops': [
        null,
        {'id': 'crop-a', 'name': 'Tomatoes'},
      ],
    });
    await repo.save(entry(), create: true);
    expect(
      (await db.doc('Farmers/alice/fertilizer_entries/entry').get())
          .data()!['cropIndex'],
      1,
    );
    await db.doc('Farmers/alice').update({'crops': []});
    await expectLater(repo.save(entry()), throwsStateError);
    await expectLater(
      repo.save(entry(id: 'missing', crop: 'bob-crop'), create: true),
      throwsStateError,
    );
  });
  test(
      'cancel affects selected entry only; duplicate creation and crop reassignment fail',
      () async {
    await repo.save(entry(), create: true);
    await repo.save(entry(id: 'other'), create: true);
    await expectLater(repo.save(entry(), create: true), throwsStateError);
    await db.doc('Farmers/alice').update({
      'crops': [
        {'id': 'crop-a'},
        {'id': 'crop-b'},
      ],
    });
    await expectLater(repo.save(entry(crop: 'crop-b')), throwsStateError);
    await repo.save(entry().transitionTo(FeedingStatus.cancelled));
    final entries = (await repo.watch().first).entries;
    expect(
      entries.singleWhere((e) => e.id == 'entry').status,
      FeedingStatus.cancelled,
    );
    expect(
      entries.singleWhere((e) => e.id == 'other').status,
      FeedingStatus.scheduled,
    );
  });
  test(
      'account switch prevents old repository reads and writes to either account',
      () async {
    final bob = _User();
    when(() => bob.uid).thenReturn('bob');
    when(() => auth.currentUser).thenReturn(bob);
    await expectLater(repo.save(entry(), create: true), throwsStateError);
    await expectLater(repo.loadCrops(), throwsStateError);
    expect(() => repo.watch(), throwsStateError);
    expect(
      (await db.collection('Farmers/bob/fertilizer_entries').get()).docs,
      isEmpty,
    );
    expect(
      (await db.collection('Farmers/alice/fertilizer_entries').get()).docs,
      isEmpty,
    );
  });
  test('malformed crop arrays are errors, missing arrays are genuinely empty',
      () async {
    for (final malformed in <Map<String, dynamic>>[
      {'crops': 'bad'},
      {
        'crops': [
          {'name': 'Missing ID'},
        ],
      },
      {'greenhousePlans': 'bad'},
      {
        'greenhousePlans': [
          {'id': 'broken'},
        ],
      },
    ]) {
      await db.doc('Farmers/alice').set(malformed);
      await expectLater(repo.loadCrops(), throwsFormatException);
    }
    await db.doc('Farmers/alice').set({});
    expect(await repo.loadCrops(), isEmpty);
  });
  test(
      'owner deletes scheduled and terminal records only, even after crop removal',
      () async {
    for (final status in FeedingStatus.values) {
      final value = entry(id: status.name);
      await repo.save(value, create: true);
      if (status != FeedingStatus.scheduled) {
        await repo.save(value.transitionTo(status));
      }
    }
    await db.doc('Farmers/alice').update({'crops': []});
    await db.doc('users/alice/fertilizer_recipes/keep').set({'sentinel': true});
    for (final status in FeedingStatus.values) {
      await repo.delete(status.name);
      expect(
        (await db.doc('Farmers/alice/fertilizer_entries/${status.name}').get())
            .exists,
        false,
      );
    }
    expect((await db.doc('Farmers/alice').get()).exists, true);
    expect(
      (await db.doc('users/alice/fertilizer_recipes/keep').get()).exists,
      true,
    );
    await expectLater(repo.delete('absent'), throwsStateError);
    await expectLater(repo.delete('../other'), throwsArgumentError);
    when(() => auth.currentUser).thenReturn(null);
    await expectLater(repo.delete('completed'), throwsStateError);
  });
}
