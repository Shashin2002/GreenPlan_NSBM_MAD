import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_gebere/features/farming_calendar/farming_activity.dart';
import 'package:smart_gebere/features/farming_calendar/farming_calendar_gateway.dart';
import 'package:smart_gebere/features/harvest/data/harvest_models.dart';
import 'package:smart_gebere/features/harvest/data/harvest_prediction_engine.dart';
import 'package:smart_gebere/features/harvest/data/harvest_repository.dart';

Harvest record(
  String id,
  DateTime date, {
  String plot = 'North',
  String? plotId = 'p1',
  double weight = 18,
}) =>
    Harvest.fromMap(id, {
      'userId': 'alice',
      'cropType': 'Tomato',
      'cropId': 'seed-tomato',
      'plotName': plot,
      'plotId': plotId,
      'dateTime': date.toIso8601String(),
      'weightKg': weight,
      'crates': 2,
      'notes': 'Morning harvest',
      'status': 'Collected',
    });

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test(
      'editing harvest updates both stores and moves one calendar event to the new date',
      () async {
    final db = FakeFirebaseFirestore();
    final repository =
        HarvestRepository(firestore: db, currentUserId: () => 'alice');
    final gateway = FirestoreFarmingCalendarGateway(
      firestore: db,
      currentUserId: () => 'alice',
    );
    final before =
        await repository.saveHarvest(record('h1', DateTime(2026, 11, 14)));
    final initial =
        await gateway.watch('alice').firstWhere((data) => !data.loading);
    expect(
      initial.activities.where((a) => a.origin == FarmingOrigin.harvest),
      hasLength(1),
    );
    final changes = gateway.watch('alice');
    final updated = changes.firstWhere(
      (data) =>
          data.activities.any((a) => a.sourceId == 'h1' && a.date.day == 18),
    );
    await repository.saveHarvest(
      before.copyWith(
        dateTime: DateTime(2026, 11, 18),
        notes: 'Updated notes',
        weightKg: 22,
        cropType: 'Cucumber',
        cropId: 'seed-cucumber',
        plotId: 'p2',
        plotName: 'South',
      ),
    );
    final after = await updated;
    final event = after.activities.singleWhere((a) => a.sourceId == 'h1');
    expect(event.title, 'Cucumber');
    expect(event.cropId, 'seed-cucumber');
    expect(event.subject, 'South');
    expect(event.notes, 'Updated notes');
    expect(
      after.activities.where((a) => a.origin == FarmingOrigin.harvest),
      hasLength(1),
    );
    final saved = (await repository.loadHarvests()).single;
    expect(saved.plotId, 'p2');
    expect(saved.weightKg, 22);
    final legacy =
        (await db.collection('farmers/alice/records').doc('h1').get()).data()!;
    expect(legacy['plotId'], 'p2');
    expect(legacy['plotName'], 'South');
    expect(legacy['notes'], 'Updated notes');
    await repository.deleteHarvest(saved);
    final deleted =
        await gateway.watch('alice').firstWhere((data) => !data.loading);
    expect(
      deleted.activities.where((a) => a.origin == FarmingOrigin.harvest),
      isEmpty,
    );
  });

  test('designer active crops are available as distinct harvest plots',
      () async {
    final db = FakeFirebaseFirestore();
    final repository =
        HarvestRepository(firestore: db, currentUserId: () => 'alice');
    await db.collection('Farmers').doc('alice').set({
      'greenhousePlans': [
        {
          'id': 'g1',
          'ownerUid': 'alice',
          'name': 'House',
          'activeCrop': {'name': 'Tomato'},
          'layout': {'rows': 4, 'columns': 5, 'tiers': 2},
        },
        {
          'id': 'g2',
          'ownerUid': 'alice',
          'name': 'House',
          'activeCrop': {'name': 'Cucumber'},
        },
        {
          'id': 'foreign',
          'ownerUid': 'bob',
          'name': 'Private',
          'activeCrop': {'name': 'Tomato'},
        },
        {
          'id': 'ended',
          'ownerUid': 'alice',
          'name': 'Old',
          'activeCrop': {'name': 'Tomato', 'endedAt': '2026-01-01'},
        },
      ],
    });
    final plots =
        await repository.watchPlots().firstWhere((plots) => plots.length == 2);
    expect(plots.map((p) => p.id).toSet(), {'designer:g1', 'designer:g2'});
    expect(plots.first.plantCount, 40);
    expect(plots.last.cropType, 'Cucumber');
  });

  test('existing farm crops can be selected as linked harvest sources', () {
    final plots = HarvestRepository.designerHarvestPlots('alice', {
      'crops': [
        {
          'id': 'crop-1',
          'name': 'Cherry Tomato',
          'plotName': 'North Bed',
          'plantCount': 24,
        },
        {'name': 'Unidentified crop'},
      ],
    });
    expect(plots, hasLength(1));
    expect(plots.single.id, 'crop:crop-1');
    expect(plots.single.cropType, 'Cherry Tomato');
    expect(plots.single.name, 'North Bed');
    expect(plots.single.plantCount, 24);
  });

  test('forecasts separate same-name plots and survive source renames', () {
    final first = record('a', DateTime(2026, 11));
    final renamed = record('b', DateTime(2026, 11, 8), plot: 'Renamed House');
    final other = record('c', DateTime(2026, 11), plotId: 'p2', weight: 100);
    final forecasts = HarvestPredictionEngine.forecast([first, renamed, other]);
    expect(forecasts, hasLength(1));
    expect(forecasts.single.averageYieldKg, 18);
    expect(forecasts.single.plotId, 'p1');
    expect(forecasts.single.matches(first), isTrue);
    expect(forecasts.single.matches(other), isFalse);
    expect(first.sameGrowingSource(other), isFalse);
    expect(first.sameGrowingSource(renamed), isTrue);
  });
}
