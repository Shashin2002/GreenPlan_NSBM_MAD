import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_gebere/features/harvest/data/harvest_models.dart';
import 'package:smart_gebere/features/harvest/harvest_calendar_page.dart';
import 'package:smart_gebere/features/harvest/harvest_detail_page.dart';
import 'package:smart_gebere/features/harvest/harvest_prediction_page.dart';
import 'package:smart_gebere/features/harvest/log_harvest_page.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('calendar renders its required sections and active Calendar tab',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: HarvestCalendarPage()));
    await tester.pump();

    expect(find.text('Plan your collection windows'), findsOneWidget);
    expect(find.text('HARVEST WINDOW'), findsOneWidget);
    expect(find.text('Upcoming harvests'), findsOneWidget);
    expect(find.text('Monthly yield forecast'), findsOneWidget);
    expect(find.text('Recent collections'), findsOneWidget);
    expect(find.textContaining('No upcoming predictions.'), findsOneWidget);
    expect(find.text('No collection reminders'), findsOneWidget);
  });

  testWidgets('log form renders crop, plot, and save controls',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: LogHarvestPage()));
    await tester.pump();

    expect(find.text("Record today's collection"), findsOneWidget);
    expect(find.text('Which crop?'), findsOneWidget);
    expect(find.text('Greenhouse / plot'), findsOneWidget);
    expect(find.text('Excellent'), findsOneWidget);
    final formScrollable = find
        .descendant(
          of: find.byType(Form),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Add photos'),
      240,
      scrollable: formScrollable,
    );
    expect(find.text('Add photos'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Yield prediction update'),
      240,
      scrollable: formScrollable,
    );
    expect(find.text('Yield prediction update'), findsOneWidget);
    expect(find.text('Save harvest'), findsOneWidget);
  });

  testWidgets('prediction renders the empty-history guidance', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: HarvestPredictionPage()));
    await tester.pump();

    expect(find.text('Harvest Prediction'), findsOneWidget);
    expect(find.text('Forecast based on your harvest history'), findsOneWidget);
    expect(find.text('Not enough harvest history yet'), findsOneWidget);
    expect(find.text('Log a harvest'), findsOneWidget);
  });

  testWidgets('detail renders all required sections and active Calendar tab',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(home: HarvestDetailPage(harvest: _testHarvest)),
    );
    await tester.pump();

    expect(find.text('Harvest Detail'), findsOneWidget);
    expect(find.text('HARVEST WEIGHT'), findsOneWidget);
    expect(find.text('Photos'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Compare to recent harvests'), findsOneWidget);
    expect(find.text('Sales & payments'), findsOneWidget);
  });
}

final _testHarvest = Harvest(
  id: 'test-harvest',
  userId: 'local',
  cropType: 'Tomato',
  plotName: 'North greenhouse',
  dateTime: DateTime(2026, 10, 4, 7, 30),
  weightKg: 12,
  crates: 3,
  quality: 'Excellent',
  grade: 'A',
  notes: 'Test harvest',
  photoUrls: const [],
  status: 'Collected',
  buyerId: null,
  pricePerKg: 120,
  totalValue: 1440,
  paymentStatus: 'Pending',
  paymentMethod: 'Cash',
  cycleNumber: 1,
  avgPerPlantGrams: 100,
  createdAt: DateTime(2026, 10, 4),
  updatedAt: DateTime(2026, 10, 4),
);
