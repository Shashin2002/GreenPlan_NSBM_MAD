import 'package:country_picker/country_picker.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';

/// A validated phone value suitable for Firestore and Firebase Phone Auth.
class NormalizedCountryPhone {
  const NormalizedCountryPhone({
    required this.e164,
    required this.nationalNumber,
    required this.country,
  });

  final String e164;
  final String nationalNumber;
  final Country country;
}

class CountryPhoneValidationException implements Exception {
  const CountryPhoneValidationException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Shared adapter around maintained country_picker and libphonenumber-derived
/// metadata. Firestore keeps the established country display name while the UI
/// uses ISO country codes to prevent ambiguity between shared dial-code regions.
class CountryPhone {
  CountryPhone._();

  static final CountryService _countries = CountryService();

  static Country? resolveStoredCountry(String? value) {
    final query = value?.trim();
    if (query == null || query.isEmpty) return null;
    final byCode = _countries.findByCode(query);
    if (byCode != null) return byCode;
    final lower = query.toLowerCase();
    for (final country in _countries.getAll()) {
      if (country.name.toLowerCase() == lower) return country;
    }
    return null;
  }

  static NormalizedCountryPhone normalize({
    required Country country,
    required String input,
  }) {
    final value = input.trim();
    if (value.isEmpty) {
      throw const CountryPhoneValidationException('Phone number is required.');
    }
    final selectedIso = _isoFor(country);
    try {
      final parsed = PhoneNumber.parse(
        value,
        destinationCountry: selectedIso,
      );
      if (!parsed.isValid()) {
        throw const CountryPhoneValidationException(
          'Enter a valid phone number for the selected country.',
        );
      }
      // An explicitly international number must belong to the selected ISO
      // country. This avoids reinterpreting an existing number after a country
      // change, including regions that share a calling code.
      if ((value.startsWith('+') || value.startsWith('00')) &&
          parsed.isoCode != selectedIso) {
        throw const CountryPhoneValidationException(
          'This international number does not match the selected country.',
        );
      }
      return NormalizedCountryPhone(
        e164: parsed.international,
        nationalNumber: parsed.formatNsn(),
        country: country,
      );
    } on CountryPhoneValidationException {
      rethrow;
    } on Object {
      throw const CountryPhoneValidationException(
        'Enter a valid phone number for the selected country.',
      );
    }
  }

  /// Returns a friendly editable national number only when doing so is safe.
  /// Invalid or cross-country legacy values are returned unchanged.
  static String editablePhone({required Country country, String? storedPhone}) {
    final value = storedPhone?.trim() ?? '';
    if (value.isEmpty || !value.startsWith('+')) return value;
    try {
      final parsed = PhoneNumber.parse(value);
      if (parsed.isValid() && parsed.isoCode == _isoFor(country)) {
        return parsed.formatNsn();
      }
    } on Object {
      // Preserve legacy text exactly; the editor must never rewrite on load.
    }
    return value;
  }

  static bool isInternationalNumberForCountry({
    required Country country,
    String? phone,
  }) {
    final value = phone?.trim() ?? '';
    if (!value.startsWith('+')) return false;
    try {
      final parsed = PhoneNumber.parse(value);
      return parsed.isValid() && parsed.isoCode == _isoFor(country);
    } on Object {
      return false;
    }
  }

  static IsoCode _isoFor(Country country) {
    try {
      return IsoCode.values.byName(country.countryCode.toUpperCase());
    } on Object {
      throw const CountryPhoneValidationException(
        'This country is not available for phone validation.',
      );
    }
  }
}
