import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/yield_prediction/data/yield_prediction_service.dart';
import 'package:smart_gebere/features/yield_prediction/domain/yield_prediction_models.dart';
import 'package:smart_gebere/features/yield_prediction/yield_prediction_page.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

class _CountingService implements YieldPredictionService {
  var calls = 0;

  @override
  Future<YieldPredictionResult> predict(YieldPredictionInput input) async {
    calls++;
    throw const YieldPredictionServiceUnavailableException();
  }
}

Widget _app(YieldPredictionService service) => MaterialApp(
      localizationsDelegates: const [AppLocalizations.delegate],
      supportedLocales: AppLocalizations.supportedLocales,
      home: YieldPredictionPage(
        predictionService: service,
        cropLoader: () async => [
          {'id': 'tomato', 'name': 'Tomato'},
          {'id': 'chili', 'name': 'Chili'},
        ],
      ),
    );

void main() {
  testWidgets('invalid land size does not submit a prediction', (tester) async {
    final service = _CountingService();
    await tester.pumpWidget(_app(service));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('yieldLandSize')), '0');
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

    expect(find.text('Growth progress is not available for this crop.'),
        findsNWidgets(2));
    expect(find.text('50%'), findsNothing);
  });
}
