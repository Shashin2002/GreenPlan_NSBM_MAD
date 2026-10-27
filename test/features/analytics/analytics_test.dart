import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/core/models/farm_record.dart';
import 'package:smart_gebere/features/analytics/analytics_page.dart';
import 'package:smart_gebere/features/analytics/analytics_repository.dart';
import 'package:smart_gebere/features/analytics/analytics_summary.dart';

FarmRecord record(String id, DateTime date, RecordType type,
        {double? amount,
        String currency = 'LKR',
        double? kg,
        String unit = 'kg',
        String crop = 'Tomato'}) =>
    FarmRecord(
      id: id,
      userId: 'farmer',
      type: type,
      cropName: crop,
      date: date,
      description: '',
      amount: amount,
      currency: currency,
      harvestQuantity: kg,
      harvestUnit: unit,
      createdAt: date,
      updatedAt: date,
    );

void main() {
  final now = DateTime(2026, 10, 26, 14);
  test('rolling period boundaries, currency isolation and weight conversion',
      () {
    final s = AnalyticsSummary([
      record('today', now, RecordType.harvest, kg: 2000, unit: 'g'),
      record('start', DateTime(2026, 10, 20), RecordType.harvest, kg: 3),
      record('prev', DateTime(2026, 10, 19), RecordType.harvest, kg: 10),
      record('future', DateTime(2026, 10, 27), RecordType.harvest, kg: 900),
      record('unsupported', now, RecordType.harvest, kg: 3, unit: 'bags'),
      record('income', now, RecordType.income, amount: 300),
      record('expense', now, RecordType.expense, amount: 100),
      record('loss', now, RecordType.loss, kg: 4),
      record('other', now, RecordType.income, amount: 999, currency: 'ETB'),
    ], AnalyticsPeriod.week, 'LKR', now);
    expect(s.yieldKg, 5);
    expect(s.previousYield, 10);
    expect(s.excludedUnits, 1);
    expect(s.revenue, 300);
    expect(s.profit, 200);
    expect(s.lossKg, 4);
    expect(s.roi, 200);
    expect(s.buckets.fold(0.0, (sum, b) => sum + b.kg), 5);
  });
  test('CSV escapes fields and neutralizes spreadsheet formulas', () {
    final s = AnalyticsSummary(
        [record('1', now, RecordType.income, crop: '=SUM(1,2)', amount: 3)],
        AnalyticsPeriod.week,
        'LKR',
        now);
    expect(s.toCsv(), contains('"\'=SUM(1,2)"'));
  });
  test('all windows preserve bucket totals and empty data has no invented score', () {
    for (final period in AnalyticsPeriod.values) {
      final s = AnalyticsSummary([
        record('1', now, RecordType.harvest, kg: 5),
        record('2', now.subtract(const Duration(days: 20)), RecordType.harvest, kg: 6),
        record('3', now, RecordType.input, amount: 20),
        record('4', now, RecordType.labor, amount: 30),
      ], period, 'LKR', now);
      expect(s.buckets.fold(0.0, (sum, b) => sum + b.kg), s.yieldKg);
      expect(s.costs, 50);
      expect(s.qualityScore, isNull);
    }
  });
  testWidgets(
      'small phone renders, period filter changes totals and chart responds',
      (tester) async {
    tester.view.physicalSize = const Size(640, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: AnalyticsPage(
                now: now,
                loader: () async => AnalyticsData([
                      record('1', now, RecordType.harvest, kg: 12),
                      record('2', now.subtract(const Duration(days: 15)),
                          RecordType.harvest,
                          kg: 8),
                    ], 3)))));
    await tester.pumpAndSettle();
    expect(find.text('12 kg'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('This month'));
    await tester.pumpAndSettle();
    expect(find.text('20 kg'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text('Yield trend'), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(find.text('Yield trend'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
