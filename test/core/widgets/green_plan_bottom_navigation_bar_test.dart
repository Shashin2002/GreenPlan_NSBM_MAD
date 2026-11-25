import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/core/widgets/green_plan_bottom_navigation_bar.dart';

void main() {
  Widget subject({
    int currentIndex = 0,
    ValueChanged<int>? onSelected,
    bool disableAnimations = false,
  }) {
    return MaterialApp(
      builder: (context, child) => disableAnimations
          ? MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            )
          : child!,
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
    expect(
      tester.getSize(find.byKey(const Key('greenPlanNavActiveCircle'))),
      const Size(58, 58),
    );
    expect(
      tester.getSize(find.byType(GreenhouseNavigationIcon)),
      const Size(30, 30),
    );
    expect(tester.widget<Icon>(find.byIcon(Icons.home_rounded)).size, 32);
    expect(
      tester.widget<Text>(find.text('Home')).style?.fontSize,
      14,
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

  testWidgets('settles immediately when reduced motion is enabled',
      (tester) async {
    var selected = 0;
    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => subject(
          currentIndex: selected,
          disableAnimations: true,
          onSelected: (index) => setState(() => selected = index),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('greenPlanNav4')));
    await tester.pump();
    final circle = tester.getRect(
      find.byKey(const Key('greenPlanNavActiveCircle')),
    );
    final tab = tester.getRect(find.byKey(const Key('greenPlanNav4')));

    expect(circle.center.dx, closeTo(tab.center.dx, .01));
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
      expect(
        circle.size,
        Size(width < 390 ? 54 : 58, width < 390 ? 54 : 58),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
