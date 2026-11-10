import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_growth_stage.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_schedule_repository.dart';
import 'package:smart_gebere/features/growing_operations/presentation/fertilizer_growth_stage_panel.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

Widget _localizedApp(Widget child, {Locale locale = const Locale('en')}) =>
    MaterialApp(
      locale: locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

void main() {
  test('growth stages use the plan duration and supplied date', () {
    final start = DateTime(2026);
    final cases = {
      1: FertilizerGrowthStage.seedling,
      11: FertilizerGrowthStage.vegetative,
      21: FertilizerGrowthStage.flowering,
      31: FertilizerGrowthStage.fruiting,
    };

    for (final entry in cases.entries) {
      final result = FertilizerGrowthStageProgress.calculate(
        plantedAt: start,
        durationDays: 40,
        now: start.add(Duration(days: entry.key - 1)),
      );
      expect(result.stage, entry.value);
      expect(result.progress, entry.key / 40);
    }

    final finalDay = FertilizerGrowthStageProgress.calculate(
      plantedAt: start,
      durationDays: 40,
      now: start.add(const Duration(days: 39)),
    );
    expect(finalDay.isComplete, isTrue);
    expect(finalDay.windows.map((window) => window.startDay), [1, 11, 21, 31]);
    expect(finalDay.windows.map((window) => window.endDay), [10, 20, 30, 40]);
  });

  test('pre-planting progress has no active stage and invalid duration fails',
      () {
    final result = FertilizerGrowthStageProgress.calculate(
      plantedAt: DateTime(2026, 2, 2),
      durationDays: 90,
      now: DateTime(2026, 2),
    );
    expect(result.isPrePlanting, isTrue);
    expect(result.stage, isNull);
    expect(result.progress, 0);
    expect(
      () => FertilizerGrowthStageProgress.calculate(
        plantedAt: DateTime(2026),
        durationDays: 0,
      ),
      throwsArgumentError,
    );
  });

  testWidgets('schedule panel labels the timeline and sample distinctly',
      (tester) async {
    final now = DateTime(2026, 1, 21);
    await tester.pumpWidget(
      _localizedApp(
        FertilizerGrowthStagePanel(
          crop: FeedingCrop(
            'plan:crop',
            'Greenhouse · Tomatoes',
            source: 'greenhousePlans',
            plantedAt: DateTime(2026),
            durationDays: 40,
          ),
          now: now,
        ),
      ),
    );
    await tester.tap(find.text('Growth-stage timeline'));
    await tester.pumpAndSettle();

    expect(find.text('Growth-stage timeline'), findsOneWidget);
    expect(find.text('Flowering'), findsWidgets);
    expect(find.text('Weekly feeding plan'), findsOneWidget);
    expect(find.text('Sample recommendation'), findsOneWidget);
    expect(
      find.text('Illustrative values only, not crop-specific advice. '
          'Follow the product label and local agronomic guidance.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  for (final locale in [
    const Locale('en'),
    const Locale('si', 'LK'),
    const Locale('ta'),
  ]) {
    testWidgets('stage panel uses localized labels for ${locale.languageCode}',
        (tester) async {
      await tester.pumpWidget(
        _localizedApp(
          FertilizerGrowthStagePanel(
            crop: FeedingCrop(
              'plan:crop',
              'Tomatoes',
              plantedAt: DateTime(2026),
              durationDays: 60,
            ),
            now: DateTime(2026),
          ),
          locale: locale,
        ),
      );
      await tester.tap(
        find.text(AppLocalizations(locale).text('fertilizerStageTimeline')),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(AppLocalizations(locale).text('fertilizerStageSeedling')),
        findsNWidgets(2),
      );
      expect(
        find.text(
          AppLocalizations(locale).text('fertilizerSampleRecommendation'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
