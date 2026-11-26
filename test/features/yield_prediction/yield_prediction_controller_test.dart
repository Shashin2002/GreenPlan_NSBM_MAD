import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/yield_prediction/data/yield_prediction_service.dart';
import 'package:smart_gebere/features/yield_prediction/domain/yield_prediction_models.dart';
import 'package:smart_gebere/features/yield_prediction/presentation/yield_prediction_controller.dart';

class _FakeService implements YieldPredictionService {
  _FakeService(this.completer);

  final Completer<YieldPredictionResult> completer;
  int calls = 0;

  @override
  Future<YieldPredictionResult> predict(YieldPredictionInput input) {
    calls++;
    return completer.future;
  }
}

class _RejectedService implements YieldPredictionService {
  const _RejectedService(this.error);

  final YieldPredictionServiceException error;

  @override
  Future<YieldPredictionResult> predict(YieldPredictionInput input) async {
    throw error;
  }
}

final _input = YieldPredictionInput(
  cropId: 'tomato',
  cropName: 'Tomato',
  landArea: LandArea.parse('1', LandAreaUnit.hectare),
  growingWeeks: 12,
);

const _result = YieldPredictionResult(
  estimatedYieldMinKg: 10,
  estimatedYieldMaxKg: 20,
  yieldPerHectareKg: 1000,
  factors: ['soil'],
  recommendations: ['monitor water'],
  harvestQuality: 'good',
  optimalHarvestTiming: 'when ripe',
);

void main() {
  test('prevents duplicate submissions while a request is active', () async {
    final completer = Completer<YieldPredictionResult>();
    final service = _FakeService(completer);
    final controller = YieldPredictionController(service);

    final first = controller.submit(_input);
    expect(await controller.submit(_input), isFalse);
    expect(service.calls, 1);
    completer.complete(_result);
    expect(await first, isTrue);
    expect(controller.result, _result);
    controller.dispose();
  });

  test('invalidating input prevents an old response from being displayed',
      () async {
    final completer = Completer<YieldPredictionResult>();
    final controller = YieldPredictionController(_FakeService(completer));
    final pending = controller.submit(_input);

    controller.invalidate();
    completer.complete(_result);
    expect(await pending, isFalse);
    expect(controller.result, isNull);
    expect(controller.isPredicting, isFalse);
    controller.dispose();
  });

  test('disposing during a request never publishes a late result', () async {
    final completer = Completer<YieldPredictionResult>();
    final controller = YieldPredictionController(_FakeService(completer));
    final pending = controller.submit(_input);

    controller.dispose();
    completer.complete(_result);
    expect(await pending, isFalse);
  });

  test('unavailable backend returns a recoverable user-facing state', () async {
    final controller =
        YieldPredictionController(const UnavailableYieldPredictionService());

    expect(await controller.submit(_input), isFalse);
    expect(controller.result, isNull);
    expect(controller.errorMessage, contains('temporarily unavailable'));
    expect(controller.isPredicting, isFalse);
    controller.dispose();
  });

  test('preserves a safe callable error message', () async {
    final controller = YieldPredictionController(
      const _RejectedService(
        YieldPredictionServiceException(
          'Sign in before requesting a prediction.',
        ),
      ),
    );

    expect(await controller.submit(_input), isFalse);
    expect(controller.errorMessage, 'Sign in before requesting a prediction.');
    controller.dispose();
  });
}
