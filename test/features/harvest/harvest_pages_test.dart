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

  testWidgets('calendar renders live-data sections without shell navigation',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: HarvestCalendarPage()));
    await tester.pumpAndSettle();

    expect(find.text('Plan your collection windows'), findsOneWidget);
    expect(find.text('HARVEST WINDOW'), findsOneWidget);
    expect(find.text('Upcoming harvests'), findsOneWidget);
    expect(find.text('Monthly yield forecast'), findsOneWidget);
    expect(find.text('Recent collections'), findsOneWidget);
    expect(find.textContaining('No upcoming predictions.'), findsOneWidget);
    expect(find.text('No collection reminders'), findsOneWidget);
    expect(find.byKey(const Key('greenPlanNav3')), findsNothing);
  });

  testWidgets('log form renders editable crop and save controls without nav',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: LogHarvestPage()));
    await tester.pumpAndSettle();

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
    expect(find.byKey(const Key('greenPlanNav2')), findsNothing);
  });

  testWidgets('crop picker searches the library and selects a new custom crop',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: LogHarvestPage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.text('Browse all crops'), findsOneWidget);
    expect(find.text('Strawberry'), findsOneWidget);

    await tester.tap(find.byKey(const Key('cropLibrarySearch')).first);
    await tester.enterText(
      find.byKey(const Key('cropLibrarySearch')).first,
      'not in library',
    );
    await tester.pumpAndSettle();
    expect(find.text('No crops found'), findsOneWidget);
    await tester.tap(find.text('Add custom crop').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('customCropName')),
      'Dragon Fruit',
    );
    await tester.tap(find.text('Save crop'));
    await tester.pumpAndSettle();

    expect(find.text('Dragon Fruit'), findsOneWidget);
  });

  testWidgets('crop picker selects a crop outside the first three cards',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: LogHarvestPage()));
    await tester.pumpAndSettle();

    expect(find.text('More'), findsOneWidget);
    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.text('Strawberry'), findsOneWidget);

    await tester.tap(find.text('Strawberry').last);
    await tester.pumpAndSettle();
    expect(find.text('Strawberry'), findsOneWidget);
    expect(find.text('More'), findsOneWidget);

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    final strawberryTile = tester.widget<ListTile>(
      find
          .ancestor(
            of: find.text('Strawberry').last,
            matching: find.byType(ListTile),
          )
          .last,
    );
    expect(strawberryTile.trailing, isA<Icon>());
    expect((strawberryTile.trailing! as Icon).icon, Icons.check_circle);
  });

  testWidgets('prediction renders empty-history guidance without shell nav',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: HarvestPredictionPage()));
    await tester.pumpAndSettle();

    expect(find.text('Harvest Prediction'), findsOneWidget);
    expect(find.text('Forecast based on your harvest history'), findsOneWidget);
    expect(find.text('Not enough harvest history yet'), findsOneWidget);
    expect(find.text('Log a harvest'), findsOneWidget);
    expect(find.byKey(const Key('greenPlanNav3')), findsNothing);
  });

  testWidgets('detail renders stored data instead of a sample record',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(home: HarvestDetailPage(harvest: _testHarvest)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Harvest Detail'), findsOneWidget);
    expect(find.text('HARVEST WEIGHT'), findsOneWidget);
    expect(find.textContaining('TOMATO'), findsOneWidget);
    expect(find.text('Photos'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Harvested after morning inspection.'), findsOneWidget);
    expect(find.text('Compare to recent harvests'), findsOneWidget);
    expect(find.text('Sales & payments'), findsOneWidget);
    expect(find.text('Kandy Central Market'), findsNothing);
    expect(find.byKey(const Key('greenPlanNav3')), findsNothing);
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
  notes: 'Harvested after morning inspection.',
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
