import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PersonalProfile {
  const PersonalProfile({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phone,
    this.country,
    this.photoPath,
    this.createdAt,
  });
  factory PersonalProfile.fromMap(String uid, Map<String, dynamic> data) {
    String text(String key) =>
        data[key] is String ? (data[key] as String).trim() : '';
    return PersonalProfile(
      uid: uid,
      firstName: text('firstName'),
      lastName: text('lastName'),
      email: text('email'),
      phone: text('phone').isEmpty ? null : text('phone'),
      country: text('country').isEmpty ? null : text('country'),
      photoPath: text('photoPath').isEmpty ? null : text('photoPath'),
      createdAt: data['createdAt'] is Timestamp
          ? data['createdAt'] as Timestamp
          : null,
    );
  }

  final String uid;
  final String firstName;
  final String lastName;
  final String email;
  final String? phone;
  final String? country;

  /// Authenticated Firebase Storage object path; never a user supplied URL.
  final String? photoPath;
  final Timestamp? createdAt;

  String get displayName => '$firstName $lastName'.trim().isEmpty
      ? email
      : '$firstName $lastName'.trim();
}

abstract interface class PersonalProfileGateway {
  Stream<PersonalProfile?> watchCurrent();
  Future<void> updateCurrent({
    required String firstName,
    required String lastName,
    required String phone,
    required String country,
  });
}

class PersonalProfileRepository implements PersonalProfileGateway {
  PersonalProfileRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  @override
  Stream<PersonalProfile?> watchCurrent() {
    final user = _auth.currentUser;
    if (user == null) return Stream<PersonalProfile?>.value(null);
    return _firestore.collection('user_data').doc(user.uid).snapshots().map(
          (snapshot) => snapshot.exists && snapshot.data() != null
              ? PersonalProfile.fromMap(user.uid, snapshot.data()!)
              : null,
        );
  }

  @override
  Future<void> updateCurrent({
    required String firstName,
    required String lastName,
    required String phone,
    required String country,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('You are no longer signed in.');
    final document = _firestore.collection('user_data').doc(user.uid);
    if (!(await document.get()).exists) {
      throw StateError('Personal profile setup is required before editing.');
    }
    await document.update({
      'firstName': firstName.trim(),
      'lastName': lastName.trim(),
      'phone': phone.trim(),
      'country': country.trim(),
    });
    final displayName = '$firstName $lastName'.trim();
    if (displayName.isNotEmpty && user.displayName != displayName) {
      try {
        await user.updateDisplayName(displayName);
      } on Object {
        // Firestore is the canonical source; its successful update remains valid.
      }
    }
  }
}
