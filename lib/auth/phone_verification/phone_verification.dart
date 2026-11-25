import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

enum PhoneVerificationFailure {
  unavailable,
  invalidPhone,
  invalidCode,
  expired,
  rateLimited,
  network,
  alreadyInUse,
  alreadyLinked,
  cancelled,
  unknown,
}

class PhoneVerificationException implements Exception {
  const PhoneVerificationException(this.failure, this.message);
  final PhoneVerificationFailure failure;
  final String message;
}

/// Converts supported Sri Lankan mobile representations to Firebase E.164.
String normalizeSriLankanPhone(String input) {
  final value = input.replaceAll(RegExp(r'[\s()-]'), '');
  final local = RegExp(r'^07\d{8}$');
  final international = RegExp(r'^\+?947\d{8}$');
  if (local.hasMatch(value)) return '+94${value.substring(1)}';
  if (international.hasMatch(value)) {
    return '+${value.startsWith('+') ? value.substring(1) : value}';
  }
  throw const PhoneVerificationException(
    PhoneVerificationFailure.invalidPhone,
    'Enter a valid Sri Lankan mobile number.',
  );
}

abstract interface class PhoneVerificationGateway {
  Future<void> start({
    required String phoneNumber,
    required void Function() onCodeSent,
    required void Function() onVerified,
    required void Function(PhoneVerificationException error) onFailure,
  });
  Future<void> verifyCode(String code);
  void cancel();
}

/// Native Firebase Phone Auth gateway. It links the credential to the current
/// email/password account and never signs in with phone credentials directly.
class FirebasePhoneVerificationGateway implements PhoneVerificationGateway {
  FirebasePhoneVerificationGateway({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;
  String? _verificationId;
  int _session = 0;
  String? _uid;

  @override
  Future<void> start({
    required String phoneNumber,
    required void Function() onCodeSent,
    required void Function() onVerified,
    required void Function(PhoneVerificationException error) onFailure,
  }) async {
    if (kIsWeb) {
      throw const PhoneVerificationException(
        PhoneVerificationFailure.unavailable,
        'Phone verification is not available on Web in this app yet.',
      );
    }
    final user = _auth.currentUser;
    if (user == null) {
      throw const PhoneVerificationException(
        PhoneVerificationFailure.cancelled,
        'Sign in again before verifying your phone.',
      );
    }
    final request = ++_session;
    _uid = user.uid;
    _verificationId = null;
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (credential) async {
        if (!_isCurrent(request)) return;
        try {
          await _link(credential, request);
          if (_isCurrent(request)) onVerified();
        } on PhoneVerificationException {
          // A manual code entry can still be used when automatic linking fails.
        }
      },
      verificationFailed: (error) {
        if (!_isCurrent(request)) return;
        final failure = _map(error);
        _lastFailure = failure;
        onFailure(failure);
      },
      codeSent: (verificationId, _) {
        if (!_isCurrent(request)) return;
        _verificationId = verificationId;
        onCodeSent();
      },
      codeAutoRetrievalTimeout: (verificationId) {
        if (_isCurrent(request)) _verificationId ??= verificationId;
      },
    );
  }

  PhoneVerificationException? _lastFailure;

  @override
  Future<void> verifyCode(String code) async {
    final failure = _lastFailure;
    if (failure != null) {
      _lastFailure = null;
      throw failure;
    }
    final verificationId = _verificationId;
    final request = _session;
    if (verificationId == null || !_isCurrent(request)) {
      throw const PhoneVerificationException(
        PhoneVerificationFailure.expired,
        'This verification code has expired. Request a new code.',
      );
    }
    await _link(
      PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: code,
      ),
      request,
    );
  }

  Future<void> _link(PhoneAuthCredential credential, int request) async {
    final user = _auth.currentUser;
    if (!_isCurrent(request) || user == null || user.uid != _uid) {
      throw const PhoneVerificationException(
        PhoneVerificationFailure.cancelled,
        'Verification was cancelled because the signed-in account changed.',
      );
    }
    try {
      await user.linkWithCredential(credential);
      if (_auth.currentUser?.uid != _uid) throw StateError('Account changed');
    } on FirebaseAuthException catch (error) {
      throw _map(error);
    }
  }

  bool _isCurrent(int request) =>
      request == _session && _auth.currentUser?.uid == _uid;

  PhoneVerificationException _map(FirebaseAuthException error) {
    final failure = switch (error.code) {
      'invalid-verification-code' => PhoneVerificationFailure.invalidCode,
      'session-expired' => PhoneVerificationFailure.expired,
      'too-many-requests' => PhoneVerificationFailure.rateLimited,
      'network-request-failed' => PhoneVerificationFailure.network,
      'credential-already-in-use' => PhoneVerificationFailure.alreadyInUse,
      'provider-already-linked' => PhoneVerificationFailure.alreadyLinked,
      _ => PhoneVerificationFailure.unknown,
    };
    return PhoneVerificationException(failure, _message(failure));
  }

  String _message(PhoneVerificationFailure failure) => switch (failure) {
        PhoneVerificationFailure.invalidCode =>
          'That code is not valid. Try again.',
        PhoneVerificationFailure.expired =>
          'This code expired. Request a new one.',
        PhoneVerificationFailure.rateLimited =>
          'Too many attempts. Please wait and try again.',
        PhoneVerificationFailure.network =>
          'Check your connection and try again.',
        PhoneVerificationFailure.alreadyInUse =>
          'This phone number is linked to another account.',
        PhoneVerificationFailure.alreadyLinked =>
          'This account already has a verified phone number.',
        _ => 'Phone verification could not be completed.',
      };

  @override
  void cancel() {
    _session++;
    _verificationId = null;
    _uid = null;
    _lastFailure = null;
  }
}
