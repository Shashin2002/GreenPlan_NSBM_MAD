import 'package:cloud_functions/cloud_functions.dart';

import '../domain/yield_prediction_models.dart';

abstract interface class YieldPredictionService {
  Future<YieldPredictionResult> predict(YieldPredictionInput input);
}

class YieldPredictionServiceUnavailableException implements Exception {
  const YieldPredictionServiceUnavailableException();
}

class YieldPredictionServiceException implements Exception {
  const YieldPredictionServiceException(this.message);

  final String message;
}

/// Calls the authenticated server-side prediction endpoint. The Gemini key is
/// intentionally held only by the Cloud Function secret, never by Flutter.
class FirebaseCallableYieldPredictionService implements YieldPredictionService {
  FirebaseCallableYieldPredictionService({FirebaseFunctions? functions})
      : _functions =
            functions ?? FirebaseFunctions.instanceFor(region: 'asia-south1');

  final FirebaseFunctions _functions;

  @override
  Future<YieldPredictionResult> predict(YieldPredictionInput input) async {
    try {
      final response = await _functions
          .httpsCallable(
            'predictYield',
            options: HttpsCallableOptions(
              timeout: const Duration(seconds: 45),
            ),
          )
          .call<Map<String, dynamic>>(_requestFor(input));
      final data = response.data;
      return YieldPredictionResult.fromJson(data);
    } on FirebaseFunctionsException catch (error) {
      if (error.code == 'unauthenticated') {
        throw const YieldPredictionServiceException(
          'Sign in before requesting a prediction.',
        );
      }
      if (error.code == 'permission-denied') {
        throw const YieldPredictionServiceException(
          'The selected greenhouse does not belong to this account.',
        );
      }
      if (error.code == 'invalid-argument') {
        throw const YieldPredictionServiceException(
          'Some prediction details are invalid. Review the form and retry.',
        );
      }
      if (error.code == 'resource-exhausted') {
        throw const YieldPredictionServiceException(
          'Prediction capacity is busy. Please try again later.',
        );
      }
      if (error.code == 'unavailable' || error.code == 'deadline-exceeded') {
        throw const YieldPredictionServiceUnavailableException();
      }
      rethrow;
    }
  }

  static Map<String, dynamic> _requestFor(YieldPredictionInput input) => {
        'cropId': input.cropId,
        'cropName': input.cropName,
        'landArea': {
          'value': input.landArea.value,
          'unit': input.landArea.unit.name,
          'squareMeters': input.landArea.squareMeters,
        },
        'growingWeeks': input.growingWeeks,
        'seedAmount': input.seedAmount,
        'fertilizer': input.fertilizer,
        'greenhousePlanId': input.greenhousePlanId,
        'province': input.province,
        'district': input.district,
        'agroClimateZone': input.agroClimateZone,
        'growingSeason': input.growingSeason,
        'growingMedium': input.growingMedium,
        'irrigationMethod': input.irrigationMethod,
        'cultivationEnvironment': input.cultivationEnvironment,
      };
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
