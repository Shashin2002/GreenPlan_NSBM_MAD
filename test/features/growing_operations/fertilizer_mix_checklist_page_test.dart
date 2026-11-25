import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_mix_calculation.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_recipe.dart';
import 'package:smart_gebere/features/growing_operations/presentation/fertilizer_mix_calculator_page.dart';
import 'package:smart_gebere/features/growing_operations/presentation/fertilizer_mix_checklist_page.dart';
import 'package:smart_gebere/features/growing_operations/presentation/fertilizer_mixing_timer_page.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

Widget _app(
  Widget home, {
  Widget Function(BuildContext, Widget?)? builder,
}) =>
    MaterialApp(
      builder: builder,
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
  testWidgets(
      'current values, progress, rebuild, back and finish preserve inputs',
      (tester) async {
    await tester.pumpWidget(
      _app(
        const FertilizerMixCalculatorPage(
          initialProduct: FertilizerProduct.calciumNitrate,
          initialValues: FertilizerMixParameters(
            plantCount: 288,
            waterPerPlantMl: 250,
            concentrationGramsPerLitre: 2,
            tankCapacityLitres: 100,
          ),
        ),
      ),
    );
    await tester.enterText(find.byKey(const Key('plants-input')), '300');
    await tester.pump();
    Future<void> open() async {
      final start = find.byKey(const Key('start-mixing-button'));
      await tester.ensureVisible(start);
      await tester.tap(start);
      await tester.pumpAndSettle();
    }

    await open();
    expect(find.text('Product: Calcium Nitrate'), findsOneWidget);
    expect(find.text('Total water: 75 L'), findsOneWidget);
    expect(find.text('Total fertilizer: 150 g'), findsOneWidget);
    expect(find.text('Concentration: 2 g/L'), findsOneWidget);
    expect(find.text('Total batches: 1'), findsOneWidget);
    expect(find.text('Additional refills: 0'), findsOneWidget);
    final finish = find.byKey(const Key('finish-mixing-button'));
    await tester.scrollUntilVisible(
      finish,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(finish).onPressed, isNull);
    final first = find.byKey(const Key('checklist-step-0'));
    await tester.ensureVisible(first);
    await tester.tap(first);
    await tester.pump();
    tester.element(first).markNeedsBuild();
    await tester.pump();
    expect(tester.widget<CheckboxListTile>(first).value, isTrue);
    expect(find.text('1 of 3 steps checked'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('plants-input')))
          .controller!
          .text,
      '300',
    );
    await open();
    expect(find.text('0 of 3 steps checked'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      final step = find.byKey(Key('checklist-step-$i'));
      await tester.scrollUntilVisible(
        step,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(
        find.descendant(of: step, matching: find.byType(Checkbox)),
      );
      await tester.pumpAndSettle();
      await tester
          .tap(find.descendant(of: step, matching: find.byType(Checkbox)));
      await tester.pump();
    }
    expect(tester.widget<FilledButton>(finish).onPressed, isNotNull);
    final last = find.byKey(const Key('checklist-step-2'));
    await tester.tap(last);
    await tester.pump();
    expect(tester.widget<FilledButton>(finish).onPressed, isNull);
    await tester.tap(last);
    await tester.pump();
    await tester.ensureVisible(finish);
    await tester.tap(finish);
    await tester.pumpAndSettle();
    expect(find.byType(FertilizerMixChecklistPage), findsNothing);
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('plants-input')))
          .controller!
          .text,
      '300',
    );
  });

  testWidgets('invalid calculator inputs cannot open checklist',
      (tester) async {
    await tester.pumpWidget(_app(const FertilizerMixCalculatorPage()));
    final start = find.byKey(const Key('start-mixing-button'));
    await tester.ensureVisible(start);
    await tester.tap(start);
    await tester.pumpAndSettle();
    expect(find.byType(FertilizerMixChecklistPage), findsNothing);
    expect(find.text('Enter the number of plants.'), findsOneWidget);
  });

  for (final width in [320.0, 1280.0]) {
    testWidgets('batch quantities and large text at width $width',
        (tester) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        _app(
          FertilizerMixChecklistPage(
            product: FertilizerProduct.potassiumSulfate,
            calculation: FertilizerMixCalculation.calculate(
              const FertilizerMixParameters(
                plantCount: 1000,
                waterPerPlantMl: 250,
                concentrationGramsPerLitre: 1.5,
                tankCapacityLitres: 100,
              ),
            ),
          ),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
        ),
      );
      expect(find.text('Total water: 250 L'), findsOneWidget);
      expect(find.text('Total fertilizer: 375 g'), findsOneWidget);
      expect(find.text('Total batches: 3'), findsOneWidget);
      expect(find.text('Additional refills: 2'), findsOneWidget);
      for (var i = 0; i < 5; i++) {
        final step = find.byKey(Key('checklist-step-$i'));
        await tester.scrollUntilVisible(
          step,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(
          find.descendant(of: step, matching: find.byType(Checkbox)),
        );
        await tester.pumpAndSettle();
        await tester.pump();
        if (i > 0 && i < 4) {
          expect(
            find.text(
              'Batch $i: measure ${i == 3 ? 50 : 100} L of water and ${i == 3 ? 75 : 150} g of Potassium Sulfate.',
            ),
            findsOneWidget,
          );
        }
        await tester
            .tap(find.descendant(of: step, matching: find.byType(Checkbox)));
        await tester.pump();
        expect(tester.takeException(), isNull);
      }
      await tester.scrollUntilVisible(
        find.byKey(const Key('finish-mixing-button')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('checklist opens a label-timed session-only mixing timer',
      (tester) async {
    await tester.pumpWidget(
      _app(
        FertilizerMixChecklistPage(
          product: FertilizerProduct.npk202020,
          calculation: FertilizerMixCalculation.calculate(
            const FertilizerMixParameters(
              plantCount: 2,
              waterPerPlantMl: 250,
              concentrationGramsPerLitre: 1,
              tankCapacityLitres: 10,
            ),
          ),
        ),
      ),
    );
    final openTimer = find.byKey(const Key('open-guided-mixing-timer'));
    await tester.scrollUntilVisible(
      openTimer,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(openTimer);
    await tester.pump();
    expect(
      find.text('Enter a whole number from 1 to 86400 seconds.'),
      findsOneWidget,
    );
    expect(find.byType(FertilizerMixingTimerPage), findsNothing);

    await tester.enterText(
      find.byKey(const Key('mixing-timer-duration-input')),
      '30',
    );
    await tester.scrollUntilVisible(
      openTimer,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(openTimer);
    await tester.pumpAndSettle();
    expect(find.byType(FertilizerMixingTimerPage), findsOneWidget);
    expect(find.text('Batch 1'), findsOneWidget);
    expect(
      find.textContaining('This timer does not apply the mix'),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(FertilizerMixingTimerPage), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
