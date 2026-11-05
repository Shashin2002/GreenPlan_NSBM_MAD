import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/settings/settings_card.dart';

void main() {
  testWidgets('settings card provides Material for ListTile ink and color',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SettingsCard(
            children: [
              ListTile(
                tileColor: Colors.green,
                title: const Text('Language'),
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    );

    await tester.tap(find.text('Language'));
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}
