import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/auth/signup/registration_readiness.dart';
import 'package:smart_gebere/auth/signup/registration_service.dart';

class TestUser extends Fake implements User {
  bool failDisplayName = true;
  @override
  String get uid => 'new-user';
  @override
  Future<void> updateDisplayName(String? displayName) async {
    if (failDisplayName) throw StateError('offline');
  }
}

class TestCredential extends Fake implements UserCredential {
  TestCredential(this.user);
  @override
  final User user;
}

class TestAuth extends Fake implements FirebaseAuth {
  TestAuth(this.user);
  final User user;
  @override
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async =>
      TestCredential(user);
}

void main() {
  test('profile setup retry still requires verification', () async {
    final user = TestUser();
    final firestore = FakeFirebaseFirestore();
    final readiness = RegistrationReadinessController();
    addTearDown(readiness.dispose);
    final service = FirebaseRegistrationService(
      auth: TestAuth(user),
      firestore: firestore,
      readiness: readiness,
    );
    await expectLater(
      service.register(
        profile: const RegistrationProfile(
          fullName: 'Test Farmer',
          phone: '0712345678',
          country: 'Sri Lanka',
          email: 'farmer@example.com',
        ),
        password: 'test-password',
      ),
      throwsStateError,
    );
    expect(readiness.state, RegistrationReadiness.failed);
    user.failDisplayName = false;
    await readiness.retry();
    expect(readiness.state, RegistrationReadiness.verificationPending);
    expect(
      (await firestore.collection('user_data').doc(user.uid).get()).exists,
      isTrue,
    );
  });
}
