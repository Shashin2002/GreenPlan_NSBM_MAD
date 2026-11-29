# Setup

## Prerequisites

- Flutter compatible with `pubspec.yaml` (Dart `^3.5.4`). CI uses Flutter
  3.47.0.
- For Android builds: the Android SDK (platform 36, NDK 28.2) and JDK 17.
- For iOS builds: macOS and Xcode.
- Access to the team's Firebase project.
- On Windows, Developer Mode turned on if you want to build the Windows desktop
  target. Android and web builds don't need it.

## Install dependencies

```powershell
flutter pub get
```

## Environment keys

Copy `.env.example` to `.env` and fill in the values:

| Key | Used for |
|---|---|
| `GEMINI_API_KEY` / `API_KEY` | Google Gemini (AI crop doctor, disease analysis, advisor) |
| `GEMINI_MODEL` | Gemini model name |
| `OPENWEATHER_API_KEY` | Older location screens only. The main weather service uses Open-Meteo, which needs no key |

`.env` is ignored by Git, so never commit it. It is bundled into the app as
an asset and loaded at startup on Android and Chrome. Non-empty
`--dart-define` values override it. Anyone with the APK or web build can read
these values, so use keys that are restricted for client use.

The profile photo service URL is passed at build time:

```powershell
flutter run --dart-define=PROFILE_IMAGE_API_BASE_URL=https://your-worker-url
```

Per-environment Firebase values for dev and staging builds go in
`config/env/dev.json` and `config/env/staging.json` (copy the `.example`
files).

## Firebase

The production Firebase project is `smart-gebere-d230e`. The Android and Web
client options are in `lib/firebase_options.dart`, and the Android Google
Services file is `android/app/google-services.json`. These files hold public
client settings, not service-account credentials. Never add private keys to
the repository.

If Firebase apps change or you add platforms, regenerate the options:

```powershell
flutterfire configure --project=smart-gebere-d230e --platforms=android,web
```

The Android Firebase app must match the application ID in
`android/app/build.gradle`. Firebase startup is configured for Android and Web
only. Other platforms show a configuration message.

In the Firebase console, enable Email/Password and Phone authentication (phone is used to verify and
link a number to an account) and
create the Firestore database. Deploy the security rules after review:

```powershell
firebase deploy --only firestore:rules --project smart-gebere-d230e
```

Cloud Functions setup is described in [functions/README.md](../functions/README.md),
and the profile photo worker in
[workers/profile-api/README.md](../workers/profile-api/README.md).

## Localization

Translations live in `lib/l10n/` (English, Sinhala and Tamil). `lib/l10n/app_localizations.dart` is the runtime source of
translations, so don't replace it by running `flutter gen-l10n`. The AI reply
language is a separate setting from the app language.

## Run

```powershell
flutter run -d chrome
flutter run -d DEVICE_ID --flavor production
flutter run -d DEVICE_ID --flavor dev -t lib/main_dev.dart
```

## Validate and build

```powershell
flutter analyze --no-fatal-infos
flutter test
flutter build web
flutter build apk --release --flavor production
```
