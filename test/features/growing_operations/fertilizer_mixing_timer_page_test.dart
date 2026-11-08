import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_mix_calculation.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_recipe.dart';
import 'package:smart_gebere/features/growing_operations/presentation/fertilizer_mixing_timer_page.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

Widget _app(Widget home) => MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );

void main() {
  testWidgets('timer pauses, resumes, advances, skips and confirms completion',
      (tester) async {
    final calculation = FertilizerMixCalculation.calculate(
      const FertilizerMixParameters(
        plantCount: 4,
        waterPerPlantMl: 250,
        concentrationGramsPerLitre: 1,
        tankCapacityLitres: 0.5,
      ),
    );
    await tester.pumpWidget(
      _app(
        FertilizerMixingTimerPage(
          product: FertilizerProduct.npk202020,
          calculation: calculation,
          secondsPerBatch: 2,
        ),
      ),
    );

    expect(find.text('Batch 1'), findsOneWidget);
    expect(find.text('Upcoming step'), findsOneWidget);
    await tester.tap(find.byKey(const Key('mixing-timer-toggle')));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('00:01'), findsOneWidget);
    await tester.tap(find.byKey(const Key('mixing-timer-toggle')));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('00:01'), findsOneWidget);

    await tester.tap(find.byKey(const Key('mixing-timer-toggle')));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('00:00'), findsOneWidget);
    expect(
      tester
          .widget<OutlinedButton>(
            find.byKey(const Key('mixing-timer-next')),
          )
          .onPressed,
      isNotNull,
    );
    await tester.tap(find.byKey(const Key('mixing-timer-next')));
    await tester.pumpAndSettle();
    expect(find.text('Batch 2'), findsOneWidget);
    await tester.tap(find.byKey(const Key('mixing-timer-skip')));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Confirm mixing steps are complete?'),
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining('No application, stock, or feeding record'),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Cancel'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(FertilizerMixingTimerPage), findsOneWidget);

    await tester.tap(find.byKey(const Key('mixing-timer-finish')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Finish'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(FertilizerMixingTimerPage), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
