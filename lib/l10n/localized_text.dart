import 'package:flutter/widgets.dart';
import 'app_localizations.dart';

/// Preserves inline Tamil translations and uses the existing catalog for Sinhala.
String localizedText(BuildContext context, String english, String tamil) {
  final locale = Localizations.localeOf(context).languageCode;
  if (locale == 'ta') return tamil;
  if (locale == 'si') return AppLocalizations.of(context).inlineText(english);
  return english;
}
