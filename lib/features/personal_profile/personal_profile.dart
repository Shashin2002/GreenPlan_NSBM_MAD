import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CloudinaryProfileImage {
  const CloudinaryProfileImage({
    required this.secureUrl,
    required this.publicId,
    required this.assetId,
    required this.updatedAt,
  });

  final String secureUrl;
  final String publicId;
  final String assetId;
  final int updatedAt;

  static CloudinaryProfileImage? parse(Object? value) {
    if (value is! Map) return null;
    final provider = value['provider'];
    final secureUrl = value['secureUrl'];
    final publicId = value['publicId'];
    final assetId = value['assetId'];
    final updatedAtValue = value['updatedAt'];
    final updatedAt = updatedAtValue is Timestamp
        ? updatedAtValue.millisecondsSinceEpoch
        : updatedAtValue is int
            ? updatedAtValue
            : int.tryParse('$updatedAtValue');
    final uri = Uri.tryParse(secureUrl is String ? secureUrl : '');
    if (provider != 'cloudinary' ||
        secureUrl is! String ||
        uri == null ||
        uri.scheme != 'https' ||
        uri.host != 'res.cloudinary.com' ||
        (uri.hasPort && uri.port != 443) ||
        uri.userInfo.isNotEmpty ||
        publicId is! String ||
        publicId.isEmpty ||
        assetId is! String ||
        assetId.isEmpty ||
        updatedAt == null ||
        updatedAt < 0) {
      return null;
    }
    return CloudinaryProfileImage(
      secureUrl: secureUrl,
      publicId: publicId,
      assetId: assetId,
      updatedAt: updatedAt,
    );
  }
}

class PersonalProfile {
  const PersonalProfile({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phone,
    this.country,
    this.province,
    this.district,
    this.city,
    this.address,
    this.photoPath,
    this.profileImage,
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
      province: text('province').isEmpty ? null : text('province'),
      district: text('district').isEmpty ? null : text('district'),
      city: text('city').isEmpty ? null : text('city'),
      address: text('address').isEmpty ? null : text('address'),
      photoPath: text('photoPath').isEmpty ? null : text('photoPath'),
      profileImage: CloudinaryProfileImage.parse(data['profileImage']),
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
  final String? province;
  final String? district;
  final String? city;
  final String? address;

  /// Authenticated Firebase Storage object path; never a user supplied URL.
  final String? photoPath;
  final CloudinaryProfileImage? profileImage;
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
    if (!(await document.get().timeout(const Duration(seconds: 20))).exists) {
      throw StateError('Personal profile setup is required before editing.');
    }
    await document.update({
      'firstName': firstName.trim(),
      'lastName': lastName.trim(),
      'phone': phone.trim(),
      'country': country.trim(),
    }).timeout(const Duration(seconds: 20));
    final displayName = '$firstName $lastName'.trim();
    if (displayName.isNotEmpty && user.displayName != displayName) {
      try {
        await user
            .updateDisplayName(displayName)
            .timeout(const Duration(seconds: 15));
      } on Object {
        // Firestore is the canonical source; its successful update remains valid.
      }
    }
  }

  /// Adds optional Sri Lankan location data to the canonical profile document.
  /// These are new keys; legacy `farmers/{uid}` location fields are never read
  /// or reinterpreted here.
  Future<void> updateLocation({
    required String province,
    required String district,
    required String city,
    required String address,
  }) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('You are no longer signed in.');
    await _firestore.collection('user_data').doc(user.uid).update({
      'province': province.trim(),
      'district': district.trim(),
      'city': city.trim(),
      'address': address.trim(),
    }).timeout(const Duration(seconds: 20));
  }
}
