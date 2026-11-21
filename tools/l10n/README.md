# GreenPlan localization

The existing `AppLocalizations` API and `AppSettings` language preference remain
in use. Flutter's ARB catalogs now supply that API through a generated lookup
adapter. There is no second locale provider or preference key.

After editing an ARB file, run from the repository root:

```sh
flutter gen-l10n
python tools/l10n/generate_lookup.py
dart format lib/l10n/arb_lookup.g.dart
flutter test test/l10n
```

Save ARB files as UTF-8. `l10n.yaml` enables ICU escaping; write literal apostrophes
as two apostrophes. Keep placeholder names identical across languages.

Use full messages with separate arguments, for example:

```dart
AppLocalizations.of(context).message('harvestForecastConfidence', {
  'confidence': forecast.confidence,
  'count': forecast.sampleCount,
});
```

Existing getters and `text(key)` remain supported. `catalogText(source)` resolves
exact matches for known built-in display copy; it does not perform substring
replacement. Do not apply it to arbitrary farmer-entered text or AI responses.
`validationText` adapts the existing domain validators at the UI boundary.

Keep database keys, enum values, filter values, route identifiers, crop IDs,
material IDs, and saved record content unchanged. Translate their display labels
separately. In the Crop Library, custom crop names remain verbatim, while built-in
names and guides support Sinhala. Built-in material labels are recognized by
their existing IDs; custom materials remain verbatim.

Date formatters in presentation code use the selected locale. Serialized dates,
currencies, measurement values and export filenames retain their existing formats.
CSV display headings and built-in row type labels follow the selected language;
column order, quoting, UTF-8 encoding, CRLF separators and record values stay intact.
Sinhala PDF text is shaped by Flutter and embedded as high-resolution images,
using the device's Sinhala font fallback. These text images are not searchable or
selectable PDF text. English finance PDFs retain the existing writer.

Country names use `country<ISO>` ARB keys for display and picker search. Stored
country names, ISO codes and telephone metadata are unchanged. Sinhala country
names were sourced from Unicode CLDR's `cldr-localenames-full/main/si/territories.json`:
https://github.com/unicode-org/cldr-json
The Unicode license is included in `UNICODE-LICENSE.txt`.

The focused tests cover catalog/placeholder completeness, all 36 built-in
knowledge articles and their links, persisted English–Sinhala–English switching,
canonical finance filters, enabled/disabled Home destinations, and narrow Sinhala
designer, finance and timer layouts. Widget tests do not replace a typography
review on an Android device with its actual system fonts.
