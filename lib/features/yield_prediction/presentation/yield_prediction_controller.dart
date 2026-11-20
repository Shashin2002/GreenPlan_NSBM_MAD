import 'package:flutter/foundation.dart';

import '../data/yield_prediction_service.dart';
import '../domain/yield_prediction_models.dart';

class YieldPredictionController extends ChangeNotifier {
  YieldPredictionController(this._service);

  final YieldPredictionService _service;
  var _isDisposed = false;
  var _requestId = 0;
  bool isPredicting = false;
  YieldPredictionResult? result;
  String? errorMessage;
  YieldPredictionInput? _lastInput;

  void invalidate() {
    _requestId++;
    isPredicting = false;
    result = null;
    errorMessage = null;
    _notify();
  }

  Future<bool> submit(YieldPredictionInput input) async {
    if (isPredicting) return false;
    final requestId = ++_requestId;
    _lastInput = input;
    isPredicting = true;
    result = null;
    errorMessage = null;
    _notify();
    try {
      final next = await _service.predict(input);
      if (_isDisposed || requestId != _requestId) return false;
      result = next;
      return true;
    } on YieldPredictionServiceUnavailableException {
      if (!_isDisposed && requestId == _requestId) {
        errorMessage =
            'Predictions are temporarily unavailable. Please try again later.';
      }
      return false;
    } on YieldPredictionServiceException catch (error) {
      if (!_isDisposed && requestId == _requestId) {
        errorMessage = error.message;
      }
      return false;
    } on YieldPredictionResponseException {
      if (!_isDisposed && requestId == _requestId) {
        errorMessage = 'The prediction response was invalid. Please retry.';
      }
      return false;
    } on Object {
      if (!_isDisposed && requestId == _requestId) {
        errorMessage =
            'Unable to generate a prediction. Check your connection and retry.';
      }
      return false;
    } finally {
      if (!_isDisposed && requestId == _requestId) {
        isPredicting = false;
        _notify();
      }
    }
  }

  Future<bool> retry() {
    final input = _lastInput;
    if (input == null) return Future.value(false);
    return submit(input);
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _requestId++;
    super.dispose();
  }
}
