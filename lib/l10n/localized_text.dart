import 'package:flutter/widgets.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

/// Returns Tamil text when Tamil is selected; otherwise returns English text.
/// This helper keeps existing inline Tamil translations working.
String localizedText(BuildContext context, String english, String tamil) {
  final locale = Localizations.localeOf(context).languageCode;
  if (locale == 'ta') return tamil;
  return english;
}
