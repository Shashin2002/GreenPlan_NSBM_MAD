import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:smart_gebere/auth/signup/registration_readiness.dart';

class RegistrationProfile {
  const RegistrationProfile({
    required this.fullName,
    required this.phone,
    required this.country,
    required this.email,
  });
  final String fullName;
  final String phone;
  final String country;
  final String email;
}

// Injectable contract shared by production implementations and test doubles.
// ignore: one_member_abstracts
abstract interface class RegistrationService {
  Future<void> register({
    required RegistrationProfile profile,
    required String password,
  });
}

class FirebaseRegistrationService implements RegistrationService {
  FirebaseRegistrationService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    RegistrationReadinessController? readiness,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _readiness = readiness ?? registrationReadiness;
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final RegistrationReadinessController _readiness;

  @override
  Future<void> register({
    required RegistrationProfile profile,
    required String password,
  }) async {
    _readiness.begin(email: profile.email);
    User? user;
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: profile.email,
        password: password,
      );
      user = credential.user;
      if (user == null) throw StateError('Firebase did not return a user.');
      _readiness.attachUser(user.uid);
      await user.updateDisplayName(profile.fullName);
      await _ensureProfile(user: user, profile: profile);
      // Keep AuthSessionGate closed while this temporary Firebase session is
      // used to complete a trusted email or phone verification challenge.
      _readiness.requireVerification();
    } on Object {
      if (user == null) {
        _readiness.cancel();
      } else {
        _readiness.fail(
          message:
              'Your account was created, but profile setup could not finish.',
          retry: () async {
            await user!.updateDisplayName(profile.fullName);
            await _ensureProfile(user: user!, profile: profile);
            // Retrying profile persistence must not bypass the verification
            // challenge required for a newly-created Firebase account.
            _readiness.requireVerification();
          },
        );
      }
      rethrow;
    }
  }

  Future<void> _ensureProfile({
    required User user,
    required RegistrationProfile profile,
  }) async {
    final document = _firestore.collection('user_data').doc(user.uid);
    // A retry after an ambiguous network failure must never overwrite a
    // profile that was already created by the original request.
    if ((await document.get()).exists) return;
    final names = profile.fullName.trim().split(RegExp(r'\s+'));
    await document.set({
      'firstName': names.first,
      'lastName': names.skip(1).join(' '),
      'email': profile.email,
      'phone': profile.phone,
      'country': profile.country,
      'uid': user.uid,
      'createdAt': Timestamp.now(),
    });
  }
}
