import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/phone/country_phone.dart';

void main() {
  test('resolves supported country metadata and dialing codes', () {
    expect(CountryPhone.resolveStoredCountry('Sri Lanka')?.phoneCode, '94');
    expect(CountryPhone.resolveStoredCountry('IN')?.phoneCode, '91');
    expect(CountryPhone.resolveStoredCountry('Ethiopia')?.phoneCode, '251');
    expect(
      CountryPhone.resolveStoredCountry('United Kingdom')?.phoneCode,
      '44',
    );
  });

  test('normalizes a national number to E.164 for its selected country', () {
    final sriLanka = CountryPhone.resolveStoredCountry('LK')!;
    final phone = CountryPhone.normalize(
      country: sriLanka,
      input: '0771234567',
    );

    expect(phone.e164, '+94771234567');
    expect(phone.country.countryCode, 'LK');
  });

  test('validates a national number using the selected non-Sri Lankan plan',
      () {
    final india = CountryPhone.resolveStoredCountry('IN')!;
    final phone = CountryPhone.normalize(
      country: india,
      input: '9876543210',
    );

    expect(phone.e164, '+919876543210');
    expect(phone.country.countryCode, 'IN');
  });

  test('rejects an invalid national number for the selected country', () {
    final sriLanka = CountryPhone.resolveStoredCountry('LK')!;

    expect(
      () => CountryPhone.normalize(country: sriLanka, input: '07123'),
      throwsA(isA<CountryPhoneValidationException>()),
    );
  });

  test('does not accept an international number for another country', () {
    final ethiopia = CountryPhone.resolveStoredCountry('ET')!;

    expect(
      () => CountryPhone.normalize(country: ethiopia, input: '+94771234567'),
      throwsA(isA<CountryPhoneValidationException>()),
    );
  });

  test('keeps incompatible legacy text unchanged for safe editing', () {
    final ethiopia = CountryPhone.resolveStoredCountry('Ethiopia')!;
    expect(
      CountryPhone.editablePhone(
        country: ethiopia,
        storedPhone: '+94771234567',
      ),
      '+94771234567',
    );
  });
}
