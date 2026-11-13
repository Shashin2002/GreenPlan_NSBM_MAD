import '../domain/yield_prediction_models.dart';

abstract interface class YieldPredictionService {
  Future<YieldPredictionResult> predict(YieldPredictionInput input);
}

class YieldPredictionServiceUnavailableException implements Exception {
  const YieldPredictionServiceUnavailableException();
}

/// Placeholder until Step 4 provides an authenticated server-side endpoint.
/// The client must never call Gemini directly or carry a Gemini credential.
class UnavailableYieldPredictionService implements YieldPredictionService {
  const UnavailableYieldPredictionService();

  @override
  Future<YieldPredictionResult> predict(YieldPredictionInput input) async {
    throw const YieldPredictionServiceUnavailableException();
  }
}
