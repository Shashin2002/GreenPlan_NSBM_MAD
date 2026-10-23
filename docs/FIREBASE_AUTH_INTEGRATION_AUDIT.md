# GreenPlan Firebase and Authentication Integration Audit

**Audit date:** 2026-10-23
**Branch:** `dev-chamoth`

## Executive summary

The target repository does not establish a team-approved Firebase project.
`firebase.json` still identifies the historical `smart-gebere-d230e` project,
while the application runtime requires Firebase client options supplied as
`FIREBASE_*` Dart defines. No generated `lib/firebase_options.dart` or
`android/app/google-services.json` is present in the checkout. The app therefore
shows its Firebase setup screen when those defines are absent. No live Firebase
authentication or Firestore integration was verified.

The Login screen uses Firebase email/password authentication through an
injectable gateway. The Signup screen creates a Firebase Auth account, updates
its display name, then writes `user_data/{uid}`. Firebase emits its
authenticated state as soon as account creation succeeds, before that profile
write is complete. The root auth gate currently routes any non-null auth state
directly to the Dashboard without checking profile initialization.

There are two incompatible profile creation paths in the repository:

1. The canonical `SignupPage` / `FirebaseRegistrationService` writes the
   `user_data/{uid}` profile with `firstName`, `lastName`, `email`, `phone`,
   `country`, `uid`, and `createdAt`.
2. `AuthRepositoryImpl.signUpWithEmail` writes `users/{uid}` and
   `Farmers/{uid}` instead, and does not have the Signup page's phone/country
   details.

Choosing a universal authenticated-profile gate or migrating either path
requires an agreed team contract. No speculative gate, schema migration, or
automatic account deletion was introduced.

## Firebase project and platform configuration

| Evidence | Finding |
|---|---|
| `firebase.json` | Names `smart-gebere-d230e` and contains Android, iOS, Web, macOS, and Windows app identifiers for that historical project. This is inherited CLI metadata, not evidence that the team approved this project. |
| `lib/core/config/firebase_client_options.dart` | Runtime options come from `FIREBASE_API_KEY`, `FIREBASE_MESSAGING_SENDER_ID`, `FIREBASE_PROJECT_ID`, and a platform-specific app ID, with optional auth domain, storage bucket, and iOS bundle ID. |
| `lib/firebase_options.dart` | Absent from the checkout and ignored by Git. |
| `android/app/google-services.json` | Absent from the checkout and ignored by Git. |
| `android/app/build.gradle` | The app applies Android, Kotlin, and Flutter plugins. It does not apply Google Services or Crashlytics plugins. Firebase Auth and Firestore are initialized using Dart client options; the historical `firebase.json` does not select the runtime project. |
| `.env` | Ignored local file. Its values were not read or recorded for this audit. It does not supply Firebase startup options. |

The project ID and Firebase app IDs cannot be matched to an approved team
project because that project has not been identified. No Firebase CLI
configuration, project creation, rule deployment, or live service operation
was performed.

Before enabling authenticated features, the Firebase administrator/team must
provide and approve the project's project ID, sender ID, API key, and app IDs
for the platforms being shipped. Register the Android application ID from
`android/app/build.gradle`. Then provide the values as `--dart-define` options
as described in `docs/SETUP.md`. Firebase client options are public app
configuration; never supply service-account credentials or private keys to a
client build.

## Initialization and configuration failure behavior

- `main()` obtains options for the current platform and shows
  `FirebaseConfigurationRequiredApp` if required values are missing. It does
  not fall back to `smart-gebere-d230e`.
- With options present, `main()` calls `Firebase.initializeApp` once before
  loading the root app and auth stream. No other runtime Firebase initialization
  call was found. The entry point does not explicitly check `Firebase.apps` or
  compare an already initialized app's options; the normal Flutter process
  invokes `main()` once.
- Startup exceptions are reported with `FlutterError.reportError` and show
  `StartupFailureApp`; initialization errors do not become a successful
  authenticated startup.
- Missing Firebase defines are covered by
  `test/core/config/firebase_client_options_test.dart`. These are local
  configuration tests, not evidence of a live Firebase connection.

## Login

`lib/auth/login/login.dart` implements the existing GreenPlan Login screen and
uses `FirebaseLoginAuthGateway` for
`signInWithEmailAndPassword` and `sendPasswordResetEmail`.

- Email is trimmed and checked for a basic valid format; password is required.
- Password visibility can be toggled. The password is held only in the form
  controller and is not written to local storage.
- Loading state disables duplicate submissions.
- Known Firebase credential errors receive a user-facing message; other
  failures show a connection/retry message.
- Forgot Password validates the entered email and sends a reset email through
  the same gateway. Failure is shown in a SnackBar.
- The optional "Remember me" setting persists only the email address in
  `OfflineStorage`.
- Successful Login leaves destination routing to the root auth-session gate.
- Firebase Auth's platform persistence is relied upon for session restoration;
  persistence was not verified against a real device/project.

Focused Login widget tests use a fake auth gateway. They cover form rendering,
email/password validation, password visibility, remembered-email persistence,
password-reset dispatch, generic authentication failure, duplicate-submit
protection, and navigation to Signup. They do not call a real Firebase
Authentication service or exercise Firebase-specific invalid-credential
responses.

## Signup and Firestore contract

`lib/auth/signup/sign_up.dart` preserves the existing Signup screen and checks
required full name, phone, email, password, password confirmation, and Terms
and Privacy consent before calling the injectable
`FirebaseRegistrationService`.

- Phone input accepts Sri Lankan mobile formats matching the current
  `(\+94|0)?7\d{8}` expression (spaces and hyphens are stripped).
- Password must be at least eight characters. The UI displays uppercase,
  number, and special-character indicators, but the validator does not require
  those indicators for submission.
- Farming updates are optional, but the current registration service does not
  persist that preference.
- The service creates the Firebase Auth account, updates its display name, and
  writes `user_data/{uid}` with the established fields. A one-word full name
  currently produces an empty `lastName`.
- The Signup widget awaits the service, prevents duplicate submissions, and
  displays an error if registration fails. It does not delete a partially
  created Firebase account.
- A second signup implementation exists in `AuthRepositoryImpl`; it writes
  `users` and `Farmers`, not the `user_data` contract. It is not wired to the
  canonical Login/Signup routes found in this audit.

`firestore.rules` allows an authenticated user to read and write their own
`user_data/{uid}`, `users/{uid}`, and `Farmers/{uid}` documents, with a default
deny for other paths. No rule changes were made.

Widget tests use a fake `RegistrationService`; they cover required form fields,
consent, submitted profile data, a Firebase registration error, duplicate
submission, and returning to a retryable form after a mocked profile
initialization failure.
They do not execute the concrete Auth/Firestore service or verify server-side
rules.

## Auth/profile race and recovery

`FirebaseRegistrationService.register` awaits account creation, display-name
update, and profile persistence. However, Firebase Auth publishes the newly
created signed-in user immediately after account creation. `AuthService.user`
maps that stream to `UserModel`, and `AuthSessionGate` currently sends every
non-null user directly to `Home_Screen`. It does not wait for the Signup future
or read/validate a Firestore profile. Consequently, the Dashboard can be
constructed before `user_data/{uid}` exists, and a failed profile write leaves
an authenticated account that the gate still treats as ready.

Preventing this for every authenticated user requires an agreed source of truth
and completion definition. Today, the canonical Signup page and domain
repository create different profile collections, and existing accounts may
follow either path. A gate requiring `user_data` could block users whose
existing profile is in `users`/`Farmers`; accepting either schema without an
agreed completeness contract could admit incomplete profiles. The current
rules permit owner reads but cannot resolve this application-level contract.

**Required team decision:** declare the canonical profile path and the required
fields/completion semantics for every account type, including legacy accounts
and Signup recovery after a Firestore/network failure. After approval, add an
injectable profile-read/readiness contract to the auth gate, keep the user out
of protected routes until that contract succeeds, and show a bounded loading
state plus explicit retry/recovery on missing or unreadable profile data. Do
not delete the Auth account or weaken Firestore rules as recovery.

Until that contract is approved and implemented, incomplete-profile Dashboard
navigation remains a known integration blocker.

## Logout and session restoration

- `AuthService` uses `FirebaseAuth.authStateChanges`; Firebase Auth's persisted
  session is restored by the SDK when the app starts.
- `AuthSessionGate` displays a loading indicator while the auth stream waits,
  the Splash screen for a null user, and the Dashboard for any non-null user.
  It reacts to sign-out by returning to the unauthenticated root flow.
- Logout calls exist in `Home/Home.dart`, `settings/settings_page.dart`, and
  `AuthRepositoryImpl`. The UI paths await `FirebaseAuth.signOut`; one pushes
  the Login screen and one replaces the route stack, while the root gate also
  listens for the auth-state transition.
- No tests were found for the concrete logout calls, persisted-session
  restoration, or profile validation after restoration. An auth session with
  a missing/stale profile is not currently blocked by the gate.

## Tests and live integration status

Automated tests run without Firebase credentials. The current focused widget
tests use fake Login gateways, fake registration services, and injected auth
streams. Configuration selection/missing-value behavior also has unit tests.
No Firebase Auth emulator or Firestore emulator configuration was found.

Live Firebase testing was **not performed**: there is no confirmed team project
or approved test account/configuration in the checkout. Compilation and fake
service tests do not demonstrate end-to-end Firebase Authentication,
Firestore access, or production rules compatibility.

## Validation recorded for this audit

- `flutter pub get`: exit **0**.
- `flutter test --no-pub`: exit **0**, **85 passed**. The prior baseline was
  84 tests; one mocked Signup profile-failure/retry test was added in this
  audit.
- `flutter analyze --no-pub`: exit **1**, **0 errors**, 101 warnings, 844
  informational diagnostics. This matches the Phase 2 diagnostic counts.
- `flutter build web --no-pub`: exit **0**; the regular Web build succeeded.
  The Wasm dry run reports existing `flutter_secure_storage_web` incompatibility
  warnings, and the build reports a Cupertino icon font diagnostic.
- `flutter build apk --debug --no-pub`: exit **0**; the debug APK was produced.
  Flutter reports future-support warnings for the current Gradle, AGP, and
  Kotlin versions, and warns that `shared_preferences_android` targets SDK 36
  while the app compiles with SDK 34. These warnings do not fail this build.
- `git diff --check`: exit **0**.

No live Firebase test was performed. The Firebase project and test-account
authorization remain unconfirmed.
