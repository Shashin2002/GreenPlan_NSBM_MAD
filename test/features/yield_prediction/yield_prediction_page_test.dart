import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/yield_prediction/data/yield_prediction_service.dart';
import 'package:smart_gebere/features/yield_prediction/domain/yield_prediction_models.dart';
import 'package:smart_gebere/features/yield_prediction/yield_prediction_page.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';

class _CountingService implements YieldPredictionService {
  int calls = 0;

  @override
  Future<YieldPredictionResult> predict(YieldPredictionInput input) async {
    calls++;
    throw const YieldPredictionServiceUnavailableException();
  }
}

Widget _app(
  YieldPredictionService service, {
  List<GreenhousePlan> plans = const [],
}) =>
    MaterialApp(
      localizationsDelegates: const [AppLocalizations.delegate],
      supportedLocales: AppLocalizations.supportedLocales,
      home: YieldPredictionPage(
        predictionService: service,
        cropLoader: () async => [
          {'id': 'tomato', 'name': 'Tomato'},
          {'id': 'chili', 'name': 'Chili'},
        ],
        userId: 'owner',
        greenhousePlanLoader: (_) async => plans,
      ),
    );

void main() {
  testWidgets('invalid land size does not submit a prediction', (tester) async {
    final service = _CountingService();
    await tester.pumpWidget(_app(service));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('yieldLandSize')), '0');
    await tester.scrollUntilVisible(
      find.byKey(const Key('generateYieldPrediction')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('generateYieldPrediction')));
    await tester.pump();

    expect(find.text('Land size must be greater than zero.'), findsOneWidget);
    expect(service.calls, 0);
  });

  testWidgets('unknown progress is not represented as fabricated 50 percent',
      (tester) async {
    await tester.pumpWidget(_app(_CountingService()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();

    expect(
      find.text('Growth progress is not available for this crop.'),
      findsNWidgets(2),
    );
    expect(find.text('50%'), findsNothing);
  });

  testWidgets(
      'shows only user-owned saved greenhouse plans and keeps manual entry',
      (tester) async {
    final owned = _plan('owned', 'owner', 'North House');
    final other = _plan('other', 'another-user', 'Other House');
    await tester.pumpWidget(_app(_CountingService(), plans: [owned, other]));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Manual entry'));
    await tester.pumpAndSettle();
    expect(find.text('North House'), findsOneWidget);
    expect(find.text('Other House'), findsNothing);
    await tester.tap(find.text('North House'));
    await tester.pumpAndSettle();
    expect(find.textContaining('20.0 m²'), findsOneWidget);
  });
}

GreenhousePlan _plan(String id, String ownerUid, String name) => GreenhousePlan(
      id: id,
      ownerUid: ownerUid,
      name: name,
      lengthMeters: 5,
      widthMeters: 4,
      heightMeters: 3,
      budgetLkr: 0,
      orientation: GreenhouseOrientation.northSouth,
      irrigationMethod: GreenhouseIrrigationMethod.drip,
      layout: const GreenhouseLayout(
        rows: 1,
        columns: 1,
        tiers: 1,
        plantSpacingMeters: 1,
        rowSpacingMeters: 1,
      ),
      location: const GreenhouseFarmLocation(
        latitude: 7,
        longitude: 80,
        climateZone: GreenhouseClimateZone.tropical,
        waterSource: GreenhouseWaterSource.well,
      ),
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );
