import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_collection.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';

void main() {
  final now = DateTime(2026, 6);
  final growing = _plan(
    id: 'growing',
    name: 'North greenhouse',
    createdAt: now,
    activeCrop: GreenhouseCropCycle(
      name: 'Tomato',
      plantedAt: now,
      durationDays: 60,
    ),
    lifecycle: GreenhousePlanLifecycle.completed,
  );
  final planned = _plan(
    id: 'planned',
    name: 'South greenhouse',
    createdAt: now.add(const Duration(days: 1)),
  );
  final ended = _plan(
    id: 'ended',
    name: 'East greenhouse',
    createdAt: now.add(const Duration(days: 2)),
    activeCrop: GreenhouseCropCycle(
      name: 'Pepper',
      plantedAt: now.subtract(const Duration(days: 40)),
      durationDays: 30,
      endedAt: now,
    ),
  );

  test('search trims and ignores case across stored plan details', () {
    expect(
      GreenhouseCollection.search([planned, growing], '  NORTH  ').single.id,
      growing.id,
    );
    expect(
      GreenhouseCollection.search([planned], 'tropical').single.id,
      planned.id,
    );
    expect(
      GreenhouseCollection.search([growing], 'tomato').single.id,
      growing.id,
    );
    expect(GreenhouseCollection.search([planned], 'not a match'), isEmpty);
  });

  test('filters and counts are based on the searched plans', () {
    final searched = GreenhouseCollection.search(
      [planned, growing, ended],
      'greenhouse',
    );
    expect(
      GreenhouseCollection.counts(searched),
      {
        GreenhouseListFilter.all: 3,
        GreenhouseListFilter.drafts: 2,
        GreenhouseListFilter.completed: 1,
      },
    );
    expect(
      GreenhouseCollection.filter(searched, GreenhouseListFilter.completed)
          .map((plan) => plan.id),
      [growing.id],
    );
    expect(
      GreenhouseCollection.filter(searched, GreenhouseListFilter.drafts)
          .map((plan) => plan.id),
      [ended.id, planned.id],
    );
  });

  test('sorts plans by name without changing the source iterable', () {
    final unsorted = [planned, growing, ended];
    final sorted = GreenhouseCollection.search(unsorted, '');

    expect(sorted.map((plan) => plan.name), [
      'East greenhouse',
      'North greenhouse',
      'South greenhouse',
    ]);
    expect(unsorted.first.id, planned.id);
  });

  test('uses persisted lifecycle independently of crop state', () {
    expect(
      GreenhouseCollection.lifecycleOf(ended),
      GreenhousePlanLifecycle.draft,
    );
    expect(
      GreenhouseCollection.lifecycleOf(growing),
      GreenhousePlanLifecycle.completed,
    );
  });

  test('counts only future greenhouse task activities', () {
    final plan = growing.copyWith(
      activities: [
        GreenhouseActivity(
          id: 'future-task',
          type: 'task',
          title: 'Water plants',
          description: '',
          occurredAt: now.add(const Duration(days: 1)),
        ),
        GreenhouseActivity(
          id: 'past-task',
          type: 'task',
          title: 'Past task',
          description: '',
          occurredAt: now.subtract(const Duration(days: 1)),
        ),
        GreenhouseActivity(
          id: 'future-note',
          type: 'note',
          title: 'Note',
          description: '',
          occurredAt: now.add(const Duration(days: 1)),
        ),
      ],
    );

    expect(GreenhouseCollection.pendingTaskCount(plan, now: now), 1);
  });
}

GreenhousePlan _plan({
  required String id,
  required String name,
  required DateTime createdAt,
  GreenhouseCropCycle? activeCrop,
  GreenhousePlanLifecycle lifecycle = GreenhousePlanLifecycle.draft,
}) =>
    GreenhousePlan(
      id: id,
      ownerUid: 'owner-1',
      name: name,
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
        latitude: 6.9271,
        longitude: 79.8612,
        climateZone: GreenhouseClimateZone.tropical,
        waterSource: GreenhouseWaterSource.well,
      ),
      createdAt: createdAt,
      updatedAt: createdAt,
      activeCrop: activeCrop,
      lifecycle: lifecycle,
    );
