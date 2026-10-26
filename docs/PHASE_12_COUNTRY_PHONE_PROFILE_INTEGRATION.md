# Phase 12: Country-aware signup and profile phones

## Problem and user journey

Signup previously assumed every phone was Sri Lankan and profile editing used
free-text country and phone fields. The supported journey is now:

**Select Country -> Auto-fill Dialing Code -> Enter Phone -> Register -> Save
Profile -> Open Edit Profile -> Country Preselected -> Edit and Save Safely.**

## Implementation

- `country_picker` 2.0.28 provides the searchable all-country selector, ISO
  alpha-2 identity, names, flags, and calling codes. A country is required at
  signup; no location, IP, or device inference is used.
- `phone_numbers_parser` 9.0.28 supplies cross-platform,
  libphonenumber-derived country metadata. `CountryPhone` validates an entered
  national number against the selected ISO country and stores its E.164 form.
- Signup displays the selected dial prefix, clears an entered national number
  when the country changes, and refuses a complete international number whose
  country does not match the selection. `RegistrationProfile` now carries the
  selected country; `user_data/{uid}` continues to use only `country` (display
  name) and `phone` (canonical E.164), preserving the established schema.
- Edit Profile resolves existing display-name or ISO country values. It shows a
  compatible E.164 number in a national editable form, but leaves invalid or
  cross-country legacy text unchanged. A country-only save preserves the exact
  existing phone value; a phone update is normalized and validated for the
  selected country. This avoids silent reinterpretation and does not mutate a
  profile merely by opening it.
- The profile repository still updates only `user_data/{currentUid}` and its
  existing fields. UID, email, `createdAt`, and unrelated document data remain
  untouched.

## OTP compatibility

Existing `normalizeSriLankanPhone` behavior and Firebase credential-linking are
unchanged. New profile/signup values are E.164, which is the format expected by
the gateway when a number is submitted for verification. Editing the Firestore
phone field does not mark it verified or link/unlink a Firebase provider.
Firebase SMS availability remains governed by Firebase project and regional
configuration; this change does not enable regions or billing.

## Compatibility and limitations

Missing/unrecognized legacy countries remain unresolved until the user selects
one. Invalid legacy phone text is preserved until explicitly edited. A changed
country with an unchanged existing international phone produces a visible
warning and preserves the original phone. Manual runtime QA of the searchable
picker and layouts on real mobile/web targets remains pending because no
supported Firebase runtime preview was launched.

## Verification

- `flutter pub get`: passed.
- Focused country, signup, profile, and Sri Lankan OTP regression tests:
  16 passed.
- Scoped analyzer reported only style/info diagnostics and no compile errors in
  the modified implementation. The full analyzer reported 1,010 existing
  repository-wide warning/info diagnostics and no analyzer errors.
- Full Flutter regression suite: 111 passed.

## Files changed

- `pubspec.yaml` and `pubspec.lock`
- `lib/features/phone/country_phone.dart`
- `lib/auth/signup/sign_up.dart`
- `lib/auth/signup/registration_service.dart`
- `lib/features/personal_profile/edit_personal_profile_page.dart`
- Country, signup, and profile tests
