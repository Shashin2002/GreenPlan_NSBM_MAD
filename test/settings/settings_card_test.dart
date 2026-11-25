import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/settings/settings_card.dart';

void main() {
  testWidgets('keeps ListTile ink on the rounded white card surface',
      (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SettingsCard(
            children: [
              ListTile(
                title: const Text('Edit Profile'),
                onTap: () => tapped = true,
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.text('Edit Profile'));
    await tester.pumpAndSettle();

    expect(tapped, isTrue);
    expect(find.byType(Material), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
