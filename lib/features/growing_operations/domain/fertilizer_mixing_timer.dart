import 'dart:async';

import 'package:flutter/foundation.dart';

class FertilizerMixingTimer extends ChangeNotifier {
  FertilizerMixingTimer({
    required this.stepCount,
    required this.stepDuration,
  })  : remaining = stepDuration,
        _completedSteps = 0 {
    if (stepCount <= 0) throw ArgumentError.value(stepCount, 'stepCount');
    if (stepDuration <= Duration.zero) {
      throw ArgumentError.value(stepDuration, 'stepDuration');
    }
  }

  final int stepCount;
  final Duration stepDuration;
  Timer? _timer;
  int _completedSteps;
  Duration remaining;
  bool isRunning = false;
  bool isComplete = false;

  int get completedSteps => _completedSteps;
  int get currentStep => _completedSteps;
  bool get isElapsed => remaining == Duration.zero && !isComplete;

  void start() {
    if (isRunning || isComplete || isElapsed) return;
    isRunning = true;
    _timer = Timer.periodic(const Duration(seconds: 1), _tick);
    notifyListeners();
  }

  void pause() {
    if (!isRunning) return;
    _timer?.cancel();
    _timer = null;
    isRunning = false;
    notifyListeners();
  }

  void nextStep() {
    if (!isElapsed || isComplete) return;
    _advance();
  }

  void skipToNext() {
    if (isComplete) return;
    _timer?.cancel();
    _timer = null;
    isRunning = false;
    _advance();
  }

  void _tick(Timer timer) {
    if (remaining <= const Duration(seconds: 1)) {
      remaining = Duration.zero;
      isRunning = false;
      _timer?.cancel();
      _timer = null;
    } else {
      remaining -= const Duration(seconds: 1);
    }
    notifyListeners();
  }

  void _advance() {
    if (_completedSteps == stepCount - 1) {
      _completedSteps = stepCount;
      isComplete = true;
    } else {
      _completedSteps++;
      remaining = stepDuration;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
