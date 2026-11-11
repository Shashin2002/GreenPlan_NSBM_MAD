import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/harvest/harvest_ui.dart';

void main() {
  for (final values in <List<double>>[[], [0, 0]]) {
    testWidgets('chart handles empty or zero harvest weights: $values',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: HarvestBarChart(
              values: values,
              labels: List.filled(values.length, 'Harvest'),
              colors: List.filled(values.length, Colors.green),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
