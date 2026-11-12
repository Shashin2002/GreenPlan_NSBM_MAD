import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// A captured account and authentication generation, never a caller-chosen UID.
class PrivateCacheLease {
  PrivateCacheLease._(this.session, this.uid, this.generation);

  final PrivateCacheSession session;
  final String uid;
  final int generation;

  bool get isCurrent => session.isCurrent(this);

  void check() {
    if (!isCurrent) throw const PrivateCacheSessionChanged();
  }
}

class PrivateCacheSessionChanged implements Exception {
  const PrivateCacheSessionChanged();

  @override
  String toString() => 'The authenticated cache owner changed.';
}

/// Follows Firebase without changing login, registration or session persistence.
class PrivateCacheSession extends ChangeNotifier {
  PrivateCacheSession({
    required String? Function() currentUserId,
    required Stream<String?> authChanges,
  }) : _currentUserId = currentUserId {
    _uid = _normalize(currentUserId());
    _subscription = authChanges.listen(
      (uid) {
        final next = _normalize(uid);
        if (_disposed || next == _uid) return;
        _uid = next;
        _generation++;
        notifyListeners();
      },
      onError: (Object error) {
        if (_disposed) return;
        _uid = null;
        _generation++;
        notifyListeners();
      },
    );
  }

  static final PrivateCacheSession firebase = PrivateCacheSession(
    currentUserId: () =>
        Firebase.apps.isEmpty ? null : FirebaseAuth.instance.currentUser?.uid,
    authChanges: Firebase.apps.isEmpty
        ? const Stream<String?>.empty()
        : FirebaseAuth.instance.authStateChanges().map((user) => user?.uid),
  );

  final String? Function() _currentUserId;
  late final StreamSubscription<String?> _subscription;
  String? _uid;
  int _generation = 0;
  bool _disposed = false;

  static String? _normalize(String? uid) =>
      uid == null || uid.isEmpty ? null : uid;

  PrivateCacheLease? capture() {
    // Fail closed even before the asynchronous auth event has been delivered.
    if (_disposed || _uid == null || _normalize(_currentUserId()) != _uid) {
      return null;
    }
    return PrivateCacheLease._(this, _uid!, _generation);
  }

  bool isCurrent(PrivateCacheLease lease) =>
      !_disposed &&
      identical(lease.session, this) &&
      lease.generation == _generation &&
      lease.uid == _uid &&
      lease.uid == _normalize(_currentUserId());

  @override
  void dispose() {
    _disposed = true;
    _uid = null;
    _generation++;
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
