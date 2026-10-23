import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:smart_gebere/auth/signup/registration_readiness.dart';

class RegistrationProfile {
  const RegistrationProfile(
      {required this.fullName, required this.phone, required this.email});
  final String fullName;
  final String phone;
  final String email;
}

abstract interface class RegistrationService {
  Future<void> register(
      {required RegistrationProfile profile, required String password});
}

class FirebaseRegistrationService implements RegistrationService {
  FirebaseRegistrationService(
      {FirebaseAuth? auth,
      FirebaseFirestore? firestore,
      RegistrationReadinessController? readiness})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _readiness = readiness ?? registrationReadiness;
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final RegistrationReadinessController _readiness;

  @override
  Future<void> register(
      {required RegistrationProfile profile, required String password}) async {
    _readiness.begin();
    User? user;
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
          email: profile.email, password: password);
      user = credential.user;
      if (user == null) throw StateError('Firebase did not return a user.');
      _readiness.attachUser(user.uid);
      await user.updateDisplayName(profile.fullName);
      await _writeProfile(user: user, profile: profile);
      _readiness.complete();
    } on Object {
      if (user == null) {
        _readiness.cancel();
      } else {
        _readiness.fail(
          message:
              'Your account was created, but profile setup could not finish.',
          retry: () async {
            await _writeProfile(user: user!, profile: profile);
            _readiness.complete();
          },
        );
      }
      rethrow;
    }
  }

  Future<void> _writeProfile({
    required User user,
    required RegistrationProfile profile,
  }) async {
    final names = profile.fullName.trim().split(RegExp(r'\s+'));
    await _firestore.collection('user_data').doc(user.uid).set({
      'firstName': names.first,
      'lastName': names.skip(1).join(' '),
      'email': profile.email,
      'phone': profile.phone,
      'country': 'Sri Lanka',
      'uid': user.uid,
      'createdAt': Timestamp.now(),
    });
  }
}
