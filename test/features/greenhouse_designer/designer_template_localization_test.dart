import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/designer_entry_pages.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_setup_page.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

void main() {
  testWidgets('Sinhala template filters keep crop keys and return a crop draft',
      (tester) async {
    GreenhouseSetupDraft? selected;
    final l10n = AppLocalizations(const Locale('si', 'LK'));
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('si', 'LK'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: FilledButton(
              onPressed: () async {
                selected =
                    await Navigator.of(context).push<GreenhouseSetupDraft>(
                  MaterialPageRoute<GreenhouseSetupDraft>(
                    builder: (_) => const DesignerTemplatesPage(),
                  ),
                );
              },
              child: const Text('Open templates'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open templates'));
    await tester.pumpAndSettle();

    final fruits = find.widgetWithText(ChoiceChip, l10n.inlineText('Fruits'));
    await tester.ensureVisible(fruits);
    await tester.tap(fruits);
    await tester.pumpAndSettle();
    expect(find.text(l10n.catalogText('Tomato (Standard)')), findsNothing);
    expect(
      find.text(l10n.inlineText('More templates coming soon.')),
      findsOneWidget,
    );

    final vegetables =
        find.widgetWithText(ChoiceChip, l10n.inlineText('Vegetables'));
    await tester.ensureVisible(vegetables);
    await tester.tap(vegetables);
    await tester.pumpAndSettle();
    expect(find.text(l10n.catalogText('Tomato (Standard)')), findsOneWidget);
    final useTemplate = find
        .widgetWithText(OutlinedButton, l10n.inlineText('Use Template'))
        .first;
    await tester.ensureVisible(useTemplate);
    await tester.tap(useTemplate);
    await tester.pumpAndSettle();

    expect(selected?.cropName, 'Tomato');
    expect(selected?.lengthMeters, 12);
    expect(selected?.widthMeters, 6);
    expect(tester.takeException(), isNull);
  });
}
