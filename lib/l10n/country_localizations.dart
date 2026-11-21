import 'package:country_picker/country_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'app_localizations.dart';

/// Adapts the picker's display/search interface to GreenPlan's existing ARBs.
class SinhalaCountryLocalizations extends CountryLocalizations {
  SinhalaCountryLocalizations(super.locale);

  static const delegate = _SinhalaCountryDelegate();

  @override
  String? countryName({required String countryCode}) {
    final l10n = AppLocalizations(locale);
    if (countryCode == 'search') return l10n.message('countrySearch');
    final country = CountryService().findByCode(countryCode);
    return country == null
        ? null
        : l10n.countryName(country.countryCode, country.name);
  }
}

class _SinhalaCountryDelegate
    extends LocalizationsDelegate<CountryLocalizations> {
  const _SinhalaCountryDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'si';

  @override
  Future<CountryLocalizations> load(Locale locale) =>
      SynchronousFuture(SinhalaCountryLocalizations(locale));

  @override
  bool shouldReload(_SinhalaCountryDelegate old) => false;
}
