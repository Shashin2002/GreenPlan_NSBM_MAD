import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_setup_page.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

void main() {
  testWidgets('retains a template or measurement draft in basic setup',
      (tester) async {
    const draft = GreenhouseSetupDraft(
      name: 'Tomato greenhouse — 12 × 6 m',
      lengthMeters: 12,
      widthMeters: 6,
      heightMeters: 3.4,
      budgetLkr: 186000,
      orientation: GreenhouseOrientation.northSouth,
      aisleWidthMeters: 0.8,
      tiers: 2,
      cropName: 'Tomato',
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [AppLocalizations.delegate],
        supportedLocales: AppLocalizations.supportedLocales,
        home: GreenhouseSetupPage(
          initialDraft: draft,
          onBack: () {},
          onContinue: (_) {},
        ),
      ),
    );

    expect(find.text('Tomato greenhouse — 12 × 6 m'), findsOneWidget);
    expect(find.text('12.0'), findsOneWidget);
    expect(find.text('6.0'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('plan-height')),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('3.4'), findsOneWidget);
    expect(find.text('0.8'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Tiers (Levels)'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('2'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Main Crop *'),
      -100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Tomato'), findsOneWidget);
  });
}
