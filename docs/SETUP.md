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

The verified Firebase project is `smart-gebere-d230e`. Android and Web
Firebase client options are stored in `lib/firebase_options.dart`, and the
Android Google Services configuration is in `android/app/google-services.json`.
These files contain public client configuration, not service-account
credentials. Keep them aligned with the approved Firebase apps.

The app initializes Firebase using
`DefaultFirebaseOptions.currentPlatform`. If the Firebase apps are changed or
new platforms are added, regenerate the options with the authenticated
FlutterFire CLI:

```powershell
flutterfire configure --project=smart-gebere-d230e --platforms=android,web
```

The Android Firebase app must remain registered with the application ID in
`android/app/build.gradle`. Current Firebase startup is configured only for
Android and Web; unsupported platforms display an explicit configuration
message until their app options are generated. Firebase client values are
visible in distributed applications. Never add service-account credentials
or private keys to the Flutter repository.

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
step. Update the runtime getters and dictionary together when removing a feature;
do not run `flutter gen-l10n` to replace this implementation. The interface is
English; AI reply language is a separate saved preference. Legacy `.arb` files
are not the source of runtime translations.

## Validation

```powershell
flutter analyze --no-pub
flutter test --no-pub
flutter build web --no-pub
flutter build apk --debug --no-pub
```
