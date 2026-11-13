import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/core/widgets/green_plan_bottom_navigation_bar.dart';

void main() {
  Widget subject({int currentIndex = 0, ValueChanged<int>? onSelected}) {
    return MaterialApp(
      home: Scaffold(
        bottomNavigationBar: GreenPlanBottomNavigationBar(
          currentIndex: currentIndex,
          onDestinationSelected: onSelected ?? (_) {},
        ),
      ),
    );
  }

  testWidgets('renders all five navigation destinations', (tester) async {
    await tester.pumpWidget(subject());

    for (final label in [
      'Home',
      'Designer',
      'AI Bot',
      'Calendar',
      'Analytics',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(
      tester
          .getSemantics(find.byKey(const Key('greenPlanNav0')))
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
  });

  testWidgets('reports taps, including repeated taps, to its host',
      (tester) async {
    final selections = <int>[];
    await tester.pumpWidget(subject(onSelected: selections.add));

    await tester.tap(find.text('Designer'));
    await tester.tap(find.text('AI Bot'));
    await tester.tap(find.text('Calendar'));
    await tester.tap(find.text('Analytics'));
    await tester.tap(find.text('Home'));
    await tester.tap(find.text('Home'));

    expect(selections, [1, 2, 3, 4, 0, 0]);
  });

  testWidgets('marks the active destination for assistive technology',
      (tester) async {
    await tester.pumpWidget(subject(currentIndex: 3));

    expect(
      tester
          .getSemantics(find.byKey(const Key('greenPlanNav3')))
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
  });

  testWidgets('uses a greenhouse icon for Designer and slides the indicator',
      (tester) async {
    var selected = 0;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => subject(
          currentIndex: selected,
          onSelected: (index) => setState(() => selected = index),
        ),
      ),
    );

    expect(find.byType(GreenhouseNavigationIcon), findsOneWidget);
    final homeCenter = tester.getCenter(
      find.byKey(const Key('greenPlanNavActiveCircle')),
    );

    await tester.tap(find.byKey(const Key('greenPlanNav4')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    final movingCenter = tester.getCenter(
      find.byKey(const Key('greenPlanNavActiveCircle')),
    );
    await tester.pumpAndSettle();
    final analyticsCenter = tester.getCenter(
      find.byKey(const Key('greenPlanNavActiveCircle')),
    );

    expect(movingCenter.dx, greaterThan(homeCenter.dx));
    expect(analyticsCenter.dx, greaterThan(movingCenter.dx));
    expect(
      tester
          .getSemantics(find.byKey(const Key('greenPlanNav4')))
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );

    await tester.tap(find.byKey(const Key('greenPlanNav1')));
    await tester.tap(find.byKey(const Key('greenPlanNav3')));
    await tester.pumpAndSettle();
    expect(
      tester
          .getSemantics(find.byKey(const Key('greenPlanNav3')))
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
  });

  for (final width in [
    320.0,
    360.0,
    390.0,
    430.0,
    600.0,
    768.0,
    1024.0,
    1440.0,
  ]) {
    testWidgets('keeps the indicator aligned at $width pixels', (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(subject(currentIndex: 2));
      final circle = tester.getRect(
        find.byKey(const Key('greenPlanNavActiveCircle')),
      );
      final tab = tester.getRect(find.byKey(const Key('greenPlanNav2')));

      expect(circle.center.dx, closeTo(tab.center.dx, .01));
      expect(tester.takeException(), isNull);
    });
  }
}
