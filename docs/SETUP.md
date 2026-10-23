# Setup

## Prerequisites

- Flutter and Dart compatible with `pubspec.yaml`
- Android SDK and Java for Android builds; iOS builds require macOS/Xcode
- Access to the team's approved Firebase project for authenticated app use

## Install dependencies

```powershell
flutter pub get
```

## Firebase client configuration

The repository does not contain Firebase client options. The project ID in
`firebase.json` is inherited configuration and is not confirmation that the
team has approved that Firebase project. Without complete, platform-matched
options, the app shows a Firebase setup screen instead of initializing
Firebase.

Obtain the following public client-configuration values from the authorized
Firebase project administrator. Do not guess them or copy configuration from
the legacy repository:

- `FIREBASE_API_KEY`
- `FIREBASE_MESSAGING_SENDER_ID`
- `FIREBASE_PROJECT_ID`
- `FIREBASE_WEB_APP_ID` for Web
- `FIREBASE_ANDROID_APP_ID` for Android
- `FIREBASE_IOS_APP_ID` for iOS
- Optional: `FIREBASE_AUTH_DOMAIN`, `FIREBASE_STORAGE_BUCKET`,
  `FIREBASE_IOS_BUNDLE_ID`

Firebase startup options are currently supported for Web, Android, and iOS.
macOS and other desktop platforms require separately registered platform apps
and are not configured by this client-options implementation.

Pass values to Flutter as `--dart-define` arguments when running or building,
for example:

```powershell
flutter run -d chrome `
  --dart-define=FIREBASE_API_KEY=<approved-value> `
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=<approved-value> `
  --dart-define=FIREBASE_PROJECT_ID=<approved-value> `
  --dart-define=FIREBASE_WEB_APP_ID=<approved-web-app-id>
```

For Android builds, provide the same shared values and
`--dart-define=FIREBASE_ANDROID_APP_ID=<approved-android-app-id>`. The Android
Firebase app must be registered with the application ID in
`android/app/build.gradle`. Firebase client values are visible in distributed
applications; restrict API keys to the intended services and applications.
Never pass service-account credentials or private API keys this way.

Enable Email/Password Authentication and configure Firestore in the approved
project. Phone authentication requires separate provider setup and is not
implemented. No Firebase configuration is deployed by these steps.

## Environment keys and external APIs

The app loads the tracked, blank `.env.example` template. The ignored `.env`
file is not included in the Flutter asset bundle. The current AI and weather
clients still expect service API keys; there is no trusted backend replacement
in this repository. Do not add real keys to `.env.example`, Flutter assets, or
client build arguments. Those integrations remain unavailable until a secure
backend/key-management design is provided.

## Localization

`lib/l10n/app_localizations.dart` is the runtime implementation; translations
are maintained in code and are not generated from the `.arb` files by a build
step. English, Amharic, and Afaan Oromo resources exist. Sinhala and Tamil
translations are not present and must not be represented as available.

## Validation

```powershell
flutter analyze --no-pub
flutter test --no-pub
flutter build web --no-pub
flutter build apk --debug --no-pub
```
