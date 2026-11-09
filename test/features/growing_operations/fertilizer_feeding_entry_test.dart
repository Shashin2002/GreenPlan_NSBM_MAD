import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_feeding_entry.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_mix_calculation.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_recipe.dart';

void main() {
  FertilizerFeedingEntry entry(
    DateTime date, {
    String cropId = 'crop-1',
    String notes = '',
    int plants = 288,
  }) =>
      FertilizerFeedingEntry(
        id: 'feeding-1',
        cropId: cropId,
        product: FertilizerProduct.calciumNitrate,
        parameters: FertilizerMixParameters(
          plantCount: plants,
          waterPerPlantMl: 250,
          concentrationGramsPerLitre: 2,
          tankCapacityLitres: 100,
        ),
        scheduledAt: date,
        utcOffsetMinutes: 330,
        notes: notes,
      );

  test('reuses calculator values and selected product', () {
    final value = entry(DateTime(2026, 11));
    expect(value.calculation.waterLitres, 72);
    expect(value.calculation.fertilizerGrams, 144);
    expect(value.calculation.totalBatches, 1);
    expect(value.calculation.additionalRefills, 0);
    expect(value.product, FertilizerProduct.calciumNitrate);
    final multiple = entry(DateTime(2026, 11), plants: 900);
    expect(
      multiple.calculation.batches.map((b) => b.waterLitres),
      [100, 100, 25],
    );
  });
  test('validates crop, notes and calculator inputs', () {
    expect(() => entry(DateTime.now(), cropId: ''), throwsArgumentError);
    expect(() => entry(DateTime.now(), plants: 0), throwsArgumentError);
    expect(() => entry(DateTime.now(), notes: 'x' * 2001), throwsArgumentError);
  });
  test('overdue boundary uses instant and excludes terminal entries', () {
    final now = DateTime.utc(2026, 11, 1, 12);
    expect(entry(now).labelAt(now), 'Upcoming');
    final overdue = entry(now.subtract(const Duration(microseconds: 1)));
    expect(overdue.labelAt(now), 'Overdue');
    expect(
      overdue.transitionTo(FeedingStatus.completed).labelAt(now),
      'Completed',
    );
    expect(overdue.transitionTo(FeedingStatus.cancelled).isOverdue(now), false);
  });
  test('terminal transitions cannot repeat or reopen', () {
    final value = entry(DateTime.now());
    expect(() => value.transitionTo(FeedingStatus.scheduled), throwsStateError);
    final completed = value.transitionTo(FeedingStatus.completed);
    expect(
      () => completed.transitionTo(FeedingStatus.cancelled),
      throwsStateError,
    );
    expect(
      () => completed.transitionTo(FeedingStatus.scheduled),
      throwsStateError,
    );
  });
  test('local calendar week includes Monday and excludes next Monday', () {
    final sunday = DateTime(2026, 11, 1, 23, 59);
    expect(entry(DateTime(2026, 10, 26)).isInLocalWeek(sunday), true);
    expect(entry(sunday).isInLocalWeek(sunday), true);
    expect(entry(DateTime(2026, 11, 2)).isInLocalWeek(sunday), false);
    expect(entry(DateTime(2026, 10, 25, 23, 59)).isInLocalWeek(sunday), false);
  });
}
