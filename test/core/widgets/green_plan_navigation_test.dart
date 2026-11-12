import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/core/widgets/green_plan_navigation.dart';

void main() {
  testWidgets('compact web sidebar keeps all five destinations selectable',
      (tester) async {
    tester.view.physicalSize = const Size(610, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var selected = -1;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 72,
            child: GreenPlanNavigation(
              currentIndex: 0,
              compact: true,
              onDestinationSelected: (index) => selected = index,
            ),
          ),
        ),
      ),
    );

    for (var index = 0; index < 5; index++) {
      expect(find.byKey(Key('dashboard-sidebar-$index')), findsOneWidget);
    }
    expect(find.byTooltip('Calendar'), findsOneWidget);
    await tester.tap(find.byKey(const Key('dashboard-sidebar-3')));
    expect(selected, 3);
    expect(tester.takeException(), isNull);
  });
}
