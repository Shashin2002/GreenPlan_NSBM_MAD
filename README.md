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
git checkout dev-chamoth
flutter pub get
```

For the Firebase configuration required to use authenticated features, follow
[docs/SETUP.md](docs/SETUP.md). Without approved platform-specific Firebase
options, the app displays a setup screen rather than connecting to a guessed
project.

The app loads `.env.example` defaults and overrides them with build-time settings.
Populate the ignored root `.env` with `GEMINI_API_KEY`, `OPENWEATHER_API_KEY`,
and `GEMINI_MODEL=gemini-3.1-flash-lite`, then run with
`--dart-define-from-file=.env`. `API_KEY` and `GEMINI_API_KEY` are aliases so
legacy and newer AI features use the same configured key. The file under
`windows/runner/` is not used by this startup path.

Client build settings are visible in distributed apps. Keep real keys out of
tracked files; use a backend for production secrets.

All Gemini features retry temporary server errors and use
`gemini-3-flash-preview` as a fallback. Authentication and quota failures are
returned without repeated requests. Run `powershell -File tools/check_apis.ps1`
to check configured AI, weather, and elevation endpoints without printing keys.
Market prices and chart trends are illustrative estimates, not a live feed.

After reviewing the rules, the authorized project administrator may deploy them:

```powershell
firebase deploy --only firestore:rules --project YOUR_APPROVED_PROJECT_ID
```

Current collections include `user_data`, `users`, `Farmers`, `farmers`, and nested records/disease results. Capitalization matters. Existing rules cover user documents but do not grant nested-record or knowledge/market/config access. Agree on and test the required rules before using those features; do not replace them with unrestricted access. New projects start without the old users/content.

## Run and validate

```powershell
flutter devices
flutter run -d chrome --dart-define-from-file=.env
# Or select a connected Android device/emulator:
flutter run -d DEVICE_ID --dart-define-from-file=.env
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
| Chamodyha Peshan | chamodyha123 / peshanchamoth759@gmail.com | Authentication |
| Sachintha Dilshan | dilshan24142 / dilshans626@gmail.com | Dashboard and privacy |
| Sudeesha Ravisara | sudeesharavisara2-sys / sudeesharavisara2@gmail.com | Crop management |
| Madushi Wijesekara | Madushi200310 / wijesekarahansi85@gmail.com | Scheduling |
| Kavishka Dewduni | kavishka608 / kavishkadewduni@gmail.com | Weather, mapping and yield |
| Member 8 | All details pending | Farm business |
| Member 9 | All details pending | Settings and knowledge |

Assignments are proposed maintenance/publication responsibilities, not evidence of equal original authorship. Every member reviews and commits their own assigned import using their own account and real timestamps. Missing details must be confirmed before publication. See [CONTRIBUTING.md](CONTRIBUTING.md) and [COMMIT_PLAN.md](COMMIT_PLAN.md).

Generate source-only packages with `python tools/prepare_handover.py`. Download ZIPs from local `handover/packages/`; they are ignored by Git. A member package is applied to a clean clone and is not independently runnable.

## Acknowledgements and license
