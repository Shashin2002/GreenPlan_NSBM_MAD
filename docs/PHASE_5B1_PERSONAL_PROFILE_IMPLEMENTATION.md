# Phase 5B.1 — Personal Profile Implementation

## Scope

Personal profile reads and edits use only canonical `user_data/{uid}`. The
implementation does not alter `users`, `Farmers`, or `farmers`.

## Components

- `PersonalProfile` safely parses the established Signup fields: immutable uid,
  first/last name, email, phone, country, and optional creation timestamp.
- `PersonalProfileRepository` derives the document id exclusively from the
  authenticated Firebase user. It observes the current profile and uses
  field-level `update`, preserving uid, creation time, and unrelated fields.
- Settings now opens `EditPersonalProfilePage`. Email is read-only; first and
  last names are required, phone is validated, and save is single-flight.
- The Home profile header observes `user_data` and falls back to Firebase Auth
  display name/email. A missing profile remains non-blocking and read-only for
  legacy users; no document is created automatically.

## Failure behavior and limits

Firestore failures leave form entries intact and show a retryable message.
The write must succeed before the UI navigates away. Firestore is canonical;
Auth display-name update follows the profile write, so an Auth failure after a
successful Firestore write can leave display name temporarily stale until the
next successful edit/session refresh. No live Firebase account was used.

The collection-contract decision remains open: missing `user_data` cannot be
used to infer that a legacy `users`/`Farmers` account is incomplete. Exact
Figma fidelity and cross-device/offline behavior require manual QA.

## Automated coverage

`personal_profile_test.dart` covers valid parsing/display names and malformed
or optional fields. Existing auth/session tests continue to cover the Signup
readiness gate. Repository/page integration against Firestore requires a fake
or emulator-backed Firebase API before it can be tested without production
access.
