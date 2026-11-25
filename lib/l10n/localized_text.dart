
import 'package:flutter/widgets.dart';

/// Returns Tamil text when Tamil is selected; otherwise returns English text.
/// This helper keeps existing inline Tamil translations working.
String localizedText(BuildContext context, String english, String tamil) {
  final locale = Localizations.localeOf(context).languageCode;
  if (locale == 'ta') return tamil;
  return english;
}
