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

  test('handles malformed or optional profile fields safely', () {
    final profile = PersonalProfile.fromMap('uid-2', {
      'firstName': 12,
      'lastName': null,
      'email': 'legacy@example.com',
      'phone': false,
      'country': [],
    });
    expect(profile.uid, 'uid-2');
    expect(profile.displayName, 'legacy@example.com');
    expect(profile.phone, isNull);
    expect(profile.country, isNull);
  });
}
