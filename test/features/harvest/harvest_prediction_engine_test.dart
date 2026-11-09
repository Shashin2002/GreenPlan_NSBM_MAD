import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/harvest/data/harvest_models.dart';
import 'package:smart_gebere/features/harvest/data/harvest_prediction_engine.dart';

void main() {
  Harvest record(String id, int day, double weight, {String plot = 'North'}) =>
      Harvest(
        id: id,
        userId: 'owner',
        cropType: 'Tomato',
        plotName: plot,
        dateTime: DateTime(2026, 1, day),
        weightKg: weight,
        crates: 1,
        quality: 'Good',
        grade: 'B',
        notes: '',
        photoUrls: const [],
        status: 'Collected',
        buyerId: null,
        pricePerKg: 0,
        totalValue: 0,
        paymentStatus: 'Pending',
        paymentMethod: '',
        cycleNumber: 0,
        avgPerPlantGrams: 0,
        createdAt: DateTime(2026, 1, day),
        updatedAt: DateTime(2026, 1, day),
      );

  test('forecasts the next date and yield from same-plot history', () {
    final forecasts = HarvestPredictionEngine.forecast([
      record('1', 1, 10),
      record('2', 8, 12),
      record('3', 16, 14),
      record('other-plot-1', 1, 100, plot: 'South'),
    ]);

    expect(forecasts, hasLength(1));
    expect(forecasts.single.nextDate, DateTime(2026, 1, 24));
    expect(forecasts.single.intervalDays, 8);
    expect(forecasts.single.averageYieldKg, 12);
    expect(forecasts.single.sampleCount, 3);
    expect(forecasts.single.confidence, inInclusiveRange(50, 90));
  });

  test('does not fabricate a prediction without repeated harvests', () {
    expect(
      HarvestPredictionEngine.forecast([record('1', 1, 10)]),
      isEmpty,
    );
    expect(
      HarvestPredictionEngine.forecast([
        record('north', 1, 10),
        record('south', 8, 12, plot: 'South'),
      ]),
      isEmpty,
    );
  });

  test('back-tests date and yield accuracy against later harvests', () {
    final accuracy = HarvestPredictionEngine.historicalAccuracy([
      record('1', 1, 10),
      record('2', 8, 12),
      record('3', 16, 14),
      record('4', 24, 12),
    ]);

    expect(accuracy, isNotNull);
    expect(accuracy!, greaterThan(0));
    expect(accuracy, lessThanOrEqualTo(100));
  });
}
