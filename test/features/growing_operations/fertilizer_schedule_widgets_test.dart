import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_feeding_entry.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_mix_calculation.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_recipe.dart';
import 'package:smart_gebere/features/growing_operations/presentation/fertilizer_schedule_widgets.dart';

void main() {
  FertilizerMixCalculation calculate(int plants, double water, double tank) =>
      FertilizerMixCalculation.calculate(
        FertilizerMixParameters(
          plantCount: plants,
          waterPerPlantMl: water,
          concentrationGramsPerLitre: 2,
          tankCapacityLitres: tank,
        ),
      );
  Future<void> open(WidgetTester tester, FertilizerMixCalculation c) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        home: Scaffold(
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: FeedingBatchSummary(calculation: c),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('53 batches stay compact with precise full and partial amounts',
      (tester) async {
    final c = calculate(8489, 525, 85);
    expect(c.waterLitres, closeTo(4456.725, 1e-9));
    expect(c.fertilizerGrams, closeTo(8913.45, 1e-9));
    await open(tester, c);
    expect(find.text('4,456.725 L'), findsOneWidget);
    expect(find.text('8,913.45 g'), findsOneWidget);
    expect(find.text('53 batches · 52 additional refills'), findsOneWidget);
    expect(
      find.text('52 full batches: 85 L water · 170 g fertilizer each.'),
      findsOneWidget,
    );
    expect(
      find.text('Final partial batch: 36.725 L water · 73.45 g fertilizer.'),
      findsOneWidget,
    );
    expect(find.textContaining('Batch 1:'), findsNothing);
    await tester.tap(find.text('View batch details'));
    await tester.pumpAndSettle();
    expect(find.text('Batch 1: 85 L water · 170 g fertilizer'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Batch 53: 36.725 L water · 73.45 g fertilizer'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(
      find.text('Batch 53: 36.725 L water · 73.45 g fertilizer'),
      findsOneWidget,
    );
    await tester.tap(find.text('View batch details'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Batch 53:'), findsNothing);
  });
  testWidgets('single partial and exact-full batches do not repeat totals',
      (tester) async {
    for (final c in [calculate(10, 250, 85), calculate(340, 250, 85)]) {
      await open(tester, c);
      expect(find.text('1 batch · 0 additional refills'), findsOneWidget);
      expect(find.textContaining('full batches:'), findsNothing);
      expect(find.textContaining('Final partial batch:'), findsNothing);
    }
    await open(tester, calculate(680, 250, 85));
    expect(
      find.text('2 full batches: 85 L water · 170 g fertilizer each.'),
      findsOneWidget,
    );
    expect(find.textContaining('Final partial batch:'), findsNothing);
  });
  testWidgets('320px at twice text handles large totals and expansion',
      (tester) async {
    tester.view.physicalSize = const Size(320, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        builder: (_, child) => MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: child!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: FeedingBatchSummary(
                calculation: calculate(8489, 525, 85),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('View batch details'));
    await tester.tap(find.text('View batch details'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
  test('filter boundary uses scheduled instant and terminal status precedence',
      () {
    final now = DateTime.utc(2026, 11, 4, 12);
    FertilizerFeedingEntry e(DateTime at) => FertilizerFeedingEntry(
          id: 'e',
          cropId: 'c',
          product: FertilizerProduct.npk202020,
          parameters: calculate(10, 250, 85).parameters,
          scheduledAt: at,
          utcOffsetMinutes: 330,
        );
    expect(FeedingFilter.upcoming.matches(e(now), now), true);
    expect(FeedingFilter.overdue.matches(e(now), now), false);
    final old = e(now.subtract(const Duration(microseconds: 1)));
    expect(FeedingFilter.overdue.matches(old, now), true);
    expect(FeedingFilter.upcoming.matches(old, now), false);
    final done = old.transitionTo(FeedingStatus.completed);
    expect(FeedingFilter.overdue.matches(done, now), false);
    expect(FeedingFilter.completed.matches(done, now), true);
    expect(
      FeedingFilter.cancelled
          .matches(old.transitionTo(FeedingStatus.cancelled), now),
      true,
    );
  });
}
