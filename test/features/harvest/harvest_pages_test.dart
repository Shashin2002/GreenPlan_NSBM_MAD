import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_gebere/features/harvest/data/harvest_models.dart';
import 'package:smart_gebere/features/harvest/data/harvest_repository.dart';
import 'package:smart_gebere/features/harvest/harvest_calendar_page.dart';
import 'package:smart_gebere/features/harvest/harvest_detail_page.dart';
import 'package:smart_gebere/features/harvest/harvest_prediction_page.dart';
import 'package:smart_gebere/features/harvest/log_harvest_page.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final repository = HarvestRepository.instance;
    final first = _harvest(
      id: 'harvest-1',
      dateTime: DateTime(2026, 9, 4, 7, 30),
    );
    final second = _harvest(
      id: 'harvest-2',
      dateTime: DateTime(2026, 10, 4, 7, 30),
    );
    final third = _harvest(
      id: 'harvest-3',
      dateTime: DateTime(2026, 11, 3, 7, 30),
    );
    await repository.saveHarvest(first);
    await repository.saveHarvest(second);
    await repository.saveHarvest(third);
    await repository.savePlot(
      const GreenhousePlot(
        id: 'plot-1',
        userId: 'local',
        name: 'Greenhouse',
        cropType: 'Tomato',
        plantCount: 100,
      ),
    );
  });

  testWidgets('calendar renders its required sections and active Calendar tab',
      (tester) async {
    // Keep the prediction in the future regardless of when this test runs.
    final today = DateTime.now();
    for (var index = 0; index < 3; index++) {
      await HarvestRepository.instance.saveHarvest(
        _harvest(
          id: 'harvest-${index + 1}',
          dateTime: today.subtract(Duration(days: 75 - index * 30)),
        ),
      );
    }
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: HarvestCalendarPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Plan your collection windows'), findsOneWidget);
    expect(find.text('HARVEST WINDOW'), findsOneWidget);
    expect(find.text('Upcoming harvests'), findsOneWidget);
    expect(find.text('Monthly yield forecast'), findsOneWidget);
    expect(find.text('Recent collections'), findsOneWidget);
    expect(find.textContaining('25.0 kg'), findsWidgets);
    expect(find.textContaining('confidence'), findsOneWidget);
    expect(find.textContaining('No upcoming predictions.'), findsNothing);
    expect(find.text('No collection reminders'), findsOneWidget);
    expect(find.byKey(const Key('greenPlanNav3')), findsNothing);
  });

  testWidgets('log form renders editable crop and save controls without nav',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: LogHarvestPage(),
      ),
    );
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

  testWidgets('log harvest rejects non-finite weight values', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: LogHarvestPage(),
      ),
    );
    await tester.pumpAndSettle();
    final weight = find.byType(TextFormField).first;
    final form = tester.state<FormState>(find.byType(Form).first);
    for (final value in ['NaN', 'Infinity', '-Infinity', '0', '-1']) {
      await tester.enterText(weight, value);
      form.validate();
      await tester.pump();
      expect(
        tester.state<FormFieldState<String>>(weight).hasError,
        isTrue,
        reason: '$value must not be accepted as harvest weight',
      );
    }
    await tester.enterText(weight, '18.5');
    form.validate();
    await tester.pump();
    expect(tester.state<FormFieldState<String>>(weight).hasError, isFalse);
  });

  testWidgets(
      'editing a harvest preserves its ID and refreshes detail notes and weight',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = HarvestRepository.instance;
    final existing = (await repository.loadHarvests()).first;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: LogHarvestPage(harvest: existing),
      ),
    );
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.first, '31.5');
    final notes = find.byKey(const Key('harvest-notes'));
    await tester.ensureVisible(notes);
    await tester.enterText(notes, 'Updated collection notes');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save harvest'));
    await tester.pumpAndSettle();
    final all = await repository.loadHarvests();
    expect(all, hasLength(3));
    final updated = all.singleWhere((record) => record.id == existing.id);
    expect(updated.notes, 'Updated collection notes');
    expect(updated.weightKg, 31.5);
    expect(updated.totalValue, 15750);
    expect(updated.avgPerPlantGrams, 315);
    expect(updated.plotId, 'plot-1');
    expect(find.byType(HarvestDetailPage), findsOneWidget);
    expect(find.text('Updated collection notes'), findsOneWidget);
  });

  testWidgets('crop picker searches the library and selects a new custom crop',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: LogHarvestPage(),
      ),
    );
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
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: LogHarvestPage(),
      ),
    );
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
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: HarvestPredictionPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Forecast based on your harvest history'),
      findsOneWidget,
    );
    expect(find.text('NEXT HARVEST PREDICTED'), findsOneWidget);
    expect(find.text('Why this date?'), findsOneWidget);
    expect(find.text('Prediction timeline'), findsOneWidget);
    expect(find.text('Historical forecast accuracy'), findsOneWidget);
    expect(find.text('Prepare for the next harvest'), findsOneWidget);
  });

  testWidgets('detail renders stored data instead of a sample record',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: HarvestDetailPage(
          harvest: _harvest(
            id: 'detail-harvest',
            dateTime: DateTime(2026, 10, 4, 7, 30),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Oct 4, 2026'), findsOneWidget);
    expect(find.text('HARVEST WEIGHT'), findsOneWidget);
    expect(find.textContaining('TOMATO'), findsOneWidget);
    expect(find.text('Photos'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Compare to recent harvests'), findsOneWidget);
    expect(find.text('No sales recorded for this harvest.'), findsOneWidget);
    expect(find.byIcon(Icons.ios_share_rounded), findsOneWidget);
  });
}

Harvest _harvest({
  required String id,
  required DateTime dateTime,
}) =>
    Harvest.fromMap(id, {
      'userId': 'local',
      'cropType': 'Tomato',
      'cropId': 'seed-tomato',
      'cropEmoji': '🍅',
      'plotName': 'Greenhouse',
      'dateTime': dateTime.toIso8601String(),
      'weightKg': 25,
      'crates': 2,
      'quality': 'Excellent',
      'grade': 'A',
      'notes': 'Healthy harvest',
      'photoUrls': <String>[],
      'status': 'Collected',
      'pricePerKg': 500,
      'totalValue': 12500,
      'paymentStatus': 'Pending',
      'paymentMethod': '',
      'cycleNumber': 1,
      'avgPerPlantGrams': 250,
      'createdAt': dateTime.toIso8601String(),
      'updatedAt': dateTime.toIso8601String(),
    });
