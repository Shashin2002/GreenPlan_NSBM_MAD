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
}
