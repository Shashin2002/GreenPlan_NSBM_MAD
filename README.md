# GreenPlan

GreenPlan is a Flutter agriculture assistant adapted from the Smart Gebere codebase. It combines crop recommendations, schedules, disease diagnosis, weather advice, field mapping, yield estimates, farm records, market information and a knowledge library. Features require configured services and data; this repository does not claim that every remote collection is populated or every workflow has been production validated.

Repository: https://github.com/Shashin2002/GreenPlan_NSBM_MAD

## Stack and structure

Flutter/Dart; Firebase Authentication and Cloud Firestore; Hive offline cache; Provider state; GetIt repository/use-case registrations; Gemini AI; HTTP weather services; Geolocator; fl_chart. Android, iOS, Web and desktop host folders are present. Dart SDK constraint: `^3.5.4`. Use a compatible Flutter SDK and agree on one tested version with the team.

- `lib/core/`: shared contracts, services, models and dependency registration.
- `lib/features/`: feature pages and auth/farmer domain/data layers.
- `lib/Home/`, `lib/task_management/`, `lib/scheduling/`: dashboard and crop/task workflows.
- `lib/auth/`, `lib/splash/`, `lib/stream/`: authentication and session flow.
- `lib/settings/`, `lib/l10n/`: preferences and English/Amharic/Oromo localization.
- `test/`: existing authentication, session, validator and crop-entity tests.
- `COMMIT_PLAN.md`: exact nine-member allocation, commit order and commands.
- `handover/ownership.json`: machine-readable exclusive ownership.

## Setup

Install Flutter, Git, and the Android SDK for Android development. iOS builds require macOS/Xcode. Check your installation with `flutter doctor`. Firebase configuration requires Firebase CLI and FlutterFire CLI; see the [official Flutter setup](https://firebase.google.com/docs/flutter/setup).

```powershell
git clone https://github.com/Shashin2002/GreenPlan_NSBM_MAD.git
cd GreenPlan_NSBM_MAD
git checkout dev
flutter pub get
Copy-Item .env.example .env
```

On macOS/Linux use `cp .env.example .env`. The commands assume main/dev have been seeded and the complete source integrated. During source handover, dev is intentionally incomplete; follow COMMIT_PLAN.md before expecting a runnable checkout.

Populate your local `.env` without committing it:

```dotenv
API_KEY=
GEMINI_API_KEY=
OPENWEATHER_API_KEY=
GEMINI_MODEL=
apiKeyW=
```

`API_KEY` is read by legacy recommendations/scheduling/diagnosis. `GEMINI_API_KEY` is used by newer advice/market/yield screens; configure both with your approved Gemini key where needed. Choose a model supported by your account; the code has differing historical fallback model names. `OPENWEATHER_API_KEY` supports OpenWeather calls. `apiKeyW` is an optional legacy value read by the Open-Meteo wrapper; leave it blank unless that integration requires it. The app loads `.env` with flutter_dotenv; the template's blank values allow build validation, not successful remote AI calls.

Never put service-account credentials into Flutter. `.env` is bundled as an asset: real API values are visible to users of a built client. Use a controlled backend for privileged calls and apply appropriate key restrictions.

## Firebase setup

Use a team-approved Firebase project. The inherited `firebase.json` references `smart-gebere-d230e`; review/regenerate it before publication or deployment. Existing client configuration is ignored locally and must be regenerated for each fresh setup.

```powershell
firebase login
dart pub global activate flutterfire_cli
flutterfire configure --project=YOUR_APPROVED_PROJECT_ID
```

Select the platforms being used. Verify `lib/firebase_options.dart` and Android client config are generated for that project. Enable Email/Password authentication and create Firestore. Project ownership is managed by Firebase/Google Cloud permissions, not Git branches.

After reviewing the rules, the authorized project administrator may deploy them:

```powershell
firebase deploy --only firestore:rules --project YOUR_APPROVED_PROJECT_ID
```

Current collections include `user_data`, `users`, `Farmers`, `farmers`, and nested records/disease results. Capitalization matters. Existing rules cover user documents but do not grant nested-record or knowledge/market/config access. Agree on and test the required rules before using those features; do not replace them with unrestricted access. New projects start without the old users/content.

## Run and validate

```powershell
flutter devices
flutter run -d chrome
# Or select a connected Android device/emulator:
flutter run -d DEVICE_ID
```

If the Flutter command is missing, add your installation's bin folder to PATH. First builds can take several minutes. Android requires compatible Java/Gradle/SDK tooling. Native iOS/macOS builds cannot run on Windows.

```powershell
flutter analyze --no-fatal-infos
flutter test
flutter build web
flutter build apk --debug
```

These are validation instructions, not a claim that this new handover has passed every check. Use a blank local .env for build artifacts used only for validation. The existing CI needs its `develop` triggers changed to `dev`, its SDK version verified, and approved Firebase client configuration provided before it can be a required release gate. See COMMIT_PLAN.md for the import-window limitations.

## Team and handover

| Member | Supplied GitHub / contact | Proposed area |
|---|---|---|
| Shashin Sandeepa | Shashin2002 / shashinsandeepa2002@gmail.com | Foundation and final wiring |
| Chamoth (full name pending) | Username pending / peshanchamoth759@gmail.com | Authentication |
| Sachintha Dilshan | dilshan24142 / dilshans626@gmail.com | Dashboard and privacy |
| Member 4 (name pending) | Username pending / sudeesharavisara2@gmail.com | Crop management |
| Member 5 (name pending) | Username pending / wijesekarahansi85@gmail.com | Scheduling |
| Member 6 (name pending) | Madushi200310 (confirm) / email pending | Crop health |
| Member 7 (name pending) | kavishka608 / kavishkadewduni@gmail.com | Weather, mapping and yield |
| Member 8 | All details pending | Farm business |
| Member 9 | All details pending | Settings and knowledge |

Assignments are proposed maintenance/publication responsibilities, not evidence of equal original authorship. Every member reviews and commits their own assigned import using their own account and real timestamps. Missing details must be confirmed before publication. See [CONTRIBUTING.md](CONTRIBUTING.md) and [COMMIT_PLAN.md](COMMIT_PLAN.md).

Generate source-only packages with `python tools/prepare_handover.py`. Download ZIPs from local `handover/packages/`; they are ignored by Git. A member package is applied to a clean clone and is not independently runnable.

## Acknowledgements and license

This work contains pre-existing Smart Gebere source. The retained [MIT license](LICENSE) credits **Liben Adugna, copyright 2025**. Preserve that license and copyright in all substantial copies. The previous local Git remote was [chamodyha123/GreenHouse_mobile_app](https://github.com/chamodyha123/GreenHouse_mobile_app), an immediate source location; the exact upstream URL for Liben Adugna's original project has not been established here. Confirm and add it when known. Do not describe this nine-person publication plan as the original development history or replace the original copyright.
