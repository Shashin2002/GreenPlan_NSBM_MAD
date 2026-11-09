import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/personal_profile/personal_profile.dart';

void main() {
  test('parses established signup fields and derives a display name', () {
    final profile = PersonalProfile.fromMap('uid-1', {
      'firstName': ' Ada ',
      'lastName': ' Lovelace ',
      'email': 'ada@example.com',
      'phone': '+94771234567',
      'country': 'Sri Lanka',
    });
    expect(profile.uid, 'uid-1');
    expect(profile.displayName, 'Ada Lovelace');
    expect(profile.phone, '+94771234567');
  });

  test('keeps an optional user-owned photo path without changing legacy fields',
      () {
    final profile = PersonalProfile.fromMap('uid-1', {
      'firstName': 'Ada',
      'lastName': 'Lovelace',
      'email': 'ada@example.com',
      'photoPath': 'users/uid-1/profile/avatar.jpg',
    });
    expect(profile.photoPath, 'users/uid-1/profile/avatar.jpg');
    expect(profile.displayName, 'Ada Lovelace');
  });

  test('parses only trusted Cloudinary profile image URLs', () {
    final profile = PersonalProfile.fromMap('uid-1', {
      'firstName': 'Ada',
      'lastName': 'Lovelace',
      'email': 'ada@example.com',
      'photoPath': 'users/uid-1/profile/legacy.jpg',
      'profileImage': {
        'provider': 'cloudinary',
        'secureUrl':
            'https://res.cloudinary.com/test-cloud/image/upload/profile/a.png',
        'publicId': 'profile/a',
        'assetId': 'asset-a',
        'updatedAt': 1793350000000,
      },
    });

    expect(
      profile.profileImage?.secureUrl,
      'https://res.cloudinary.com/test-cloud/image/upload/profile/a.png',
    );
    expect(profile.photoPath, 'users/uid-1/profile/legacy.jpg');

    final untrusted = PersonalProfile.fromMap('uid-1', {
      'email': 'ada@example.com',
      'profileImage': {
        'provider': 'cloudinary',
        'secureUrl': 'https://attacker.example/avatar.png',
        'publicId': 'profile/a',
        'assetId': 'asset-a',
        'updatedAt': 1793350000000,
      },
    });
    expect(untrusted.profileImage, isNull);
  });

  test('handles malformed or optional profile fields safely', () {
    final profile = PersonalProfile.fromMap('uid-2', {
      'firstName': 12,
      'lastName': null,
      'email': 'legacy@example.com',
      'phone': false,
      'country': const <Object>[],
    });
    expect(profile.uid, 'uid-2');
    expect(profile.displayName, 'legacy@example.com');
    expect(profile.phone, isNull);
    expect(profile.country, isNull);
  });

  test('reads optional Sri Lankan location fields without touching legacy data',
      () {
    final profile = PersonalProfile.fromMap('user-1', {
      'firstName': 'Nimal',
      'lastName': 'Perera',
      'email': 'nimal@example.com',
      'province': 'Western Province',
      'district': 'Colombo',
      'city': 'Maharagama',
      'address': 'Main Road',
    });

    expect(profile.province, 'Western Province');
    expect(profile.district, 'Colombo');
    expect(profile.city, 'Maharagama');
    expect(profile.address, 'Main Road');
  });
}
