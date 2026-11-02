import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/harvest/harvest_calendar_page.dart';
import 'package:smart_gebere/features/harvest/harvest_detail_page.dart';
import 'package:smart_gebere/features/harvest/harvest_prediction_page.dart';
import 'package:smart_gebere/features/harvest/log_harvest_page.dart';

void main() {
  testWidgets('calendar renders its required sections and active Calendar tab',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: HarvestCalendarPage()));

    expect(find.text('Plan your collection windows'), findsOneWidget);
    expect(find.text('HARVEST WINDOW'), findsOneWidget);
    expect(find.text('Upcoming harvests'), findsOneWidget);
    expect(find.text('Monthly yield forecast'), findsOneWidget);
    expect(find.text('Recent collections'), findsOneWidget);
    expect(find.text('Collection reminder set'), findsOneWidget);
    expect(
      tester
          .getSemantics(find.byKey(const Key('greenPlanNav3')))
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
  });

  testWidgets('log form renders crop and save controls with AI Bot active',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: LogHarvestPage()));

    expect(find.text("Record today's collection"), findsOneWidget);
    expect(find.text('Which crop?'), findsOneWidget);
    expect(find.text('Greenhouse'), findsOneWidget);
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
    expect(
      tester
          .getSemantics(find.byKey(const Key('greenPlanNav2')))
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
  });

  testWidgets('prediction renders timeline, accuracy and reminder sections',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: HarvestPredictionPage()));

    expect(find.text('AI forecast from your history'), findsOneWidget);
    expect(find.text('NEXT HARVEST PREDICTED'), findsOneWidget);
    expect(find.text('Why this date?'), findsOneWidget);
    expect(find.text('Prediction timeline'), findsOneWidget);
    expect(find.text('Historical accuracy'), findsOneWidget);
    expect(find.text('Reminder scheduled'), findsOneWidget);
    expect(
      tester
          .getSemantics(find.byKey(const Key('greenPlanNav3')))
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
  });

  testWidgets('detail renders all required sections and active Calendar tab',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: HarvestDetailPage()));

    expect(find.text('Oct 4, 2026 • 7:30 AM'), findsOneWidget);
    expect(find.text('HARVEST WEIGHT'), findsOneWidget);
    expect(find.text('Photos'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Compare to last 5 harvests'), findsOneWidget);
    expect(find.text('Kandy Central Market'), findsOneWidget);
    expect(find.text('Share report'), findsOneWidget);
    expect(
      tester
          .getSemantics(find.byKey(const Key('greenPlanNav3')))
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
  });
}
