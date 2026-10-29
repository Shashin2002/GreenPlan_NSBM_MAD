import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/auth/phone_verification/phone_verification.dart';

void main() {
  test('normalizes supported Sri Lankan mobile numbers to E.164', () {
    expect(normalizeSriLankanPhone('0771234567'), '+94771234567');
    expect(normalizeSriLankanPhone('+94 77 123 4567'), '+94771234567');
    expect(normalizeSriLankanPhone('94771234567'), '+94771234567');
  });

  test('rejects unsupported or malformed phone numbers', () {
    expect(
      () => normalizeSriLankanPhone('071234'),
      throwsA(isA<PhoneVerificationException>()),
    );
    expect(
      () => normalizeSriLankanPhone('+14155552671'),
      throwsA(isA<PhoneVerificationException>()),
    );
  });
}
