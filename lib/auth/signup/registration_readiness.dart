import 'package:flutter/foundation.dart';

/// Coordinates the short period between Firebase Auth account creation and
/// persistence of the canonical Signup profile. It intentionally tracks only
/// the in-progress registration, not every authenticated user: legacy users
/// can legitimately have profiles in the other established collections.
enum RegistrationReadiness {
  idle,
  creating,
  initializing,
  verificationPending,
  failed,
  ready,
}

class RegistrationReadinessController extends ChangeNotifier {
  RegistrationReadiness get state => _state;
  RegistrationReadiness _state = RegistrationReadiness.idle;

  String? get uid => _uid;
  String? _uid;

  String? get email => _email;
  String? _email;

  String? get failureMessage => _failureMessage;
  String? _failureMessage;

  Future<void> Function()? _retry;

  void begin({required String email}) {
    _state = RegistrationReadiness.creating;
    _uid = null;
    _email = email.trim().toLowerCase();
    _failureMessage = null;
    _retry = null;
    notifyListeners();
  }

  void attachUser(String value) {
    _state = RegistrationReadiness.initializing;
    _uid = value;
    notifyListeners();
  }

  void complete() {
    _state = RegistrationReadiness.ready;
    _failureMessage = null;
    _retry = null;
    notifyListeners();
  }

  void requireVerification() {
    _state = RegistrationReadiness.verificationPending;
    _failureMessage = null;
    _retry = null;
    notifyListeners();
  }

  void fail({required String message, Future<void> Function()? retry}) {
    _state = RegistrationReadiness.failed;
    _failureMessage = message;
    _retry = retry;
    notifyListeners();
  }

  void cancel() {
    _state = RegistrationReadiness.idle;
    _uid = null;
    _email = null;
    _failureMessage = null;
    _retry = null;
    notifyListeners();
  }

  Future<void> retry() async {
    final action = _retry;
    if (action == null) return;
    _state = RegistrationReadiness.initializing;
    _failureMessage = null;
    notifyListeners();
    try {
      await action();
    } on Object {
      _state = RegistrationReadiness.failed;
      _failureMessage =
          'Profile setup still could not finish. Check your connection and retry.';
      notifyListeners();
    }
  }
}

final registrationReadiness = RegistrationReadinessController();
