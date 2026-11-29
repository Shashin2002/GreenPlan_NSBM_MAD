# GreenPlan

GreenPlan is a Flutter farming assistant for greenhouse and crop growers. It
brings greenhouse design, crop planning, fertilizer management, harvest
tracking, farm finance, weather advice and AI crop diagnosis together in one
app.

Repository: https://github.com/Shashin2002/GreenPlan_NSBM_MAD

## Main features

- **Greenhouse designer** with cost estimates and a bill of materials
- **Crop library, recommendations and farming calendar**
- **Fertilizer recipes, schedules, inventory and mix calculator**
- **Harvest records and yield prediction**
- **AI crop doctor** with photo-based disease detection (Google Gemini)
- **Weather advisor** (Open-Meteo)
- **Finance, market prices and farm records**, with PDF export
- **Profiles, notifications and privacy controls**
- **Languages:** English, Sinhala and Tamil

See [docs/FEATURES.md](docs/FEATURES.md) for the full list and
[docs/USER_GUIDE.md](docs/USER_GUIDE.md) for how to use the app.

## Stack

Flutter and Dart (SDK `^3.5.4`, CI uses Flutter 3.47.0), Firebase
(Authentication, Cloud Firestore, Storage, Cloud Functions), Provider for
state, Hive for the offline cache, Google Gemini, Open-Meteo, Geolocator and fl_chart. Profile photos go through a small
Cloudflare Worker in `workers/profile-api/`.

## Project structure

- `lib/core/`: shared config, services, models and widgets
- `lib/features/`: one folder per feature
- `lib/auth/`, `lib/splash/`, `lib/onboarding/`, `lib/stream/`: sign-in and launch flow
- `lib/Home/`, `lib/scheduling/`, `lib/task_management/`: dashboard and tasks
- `lib/settings/`, `lib/l10n/`: settings and translations
- `test/`: unit, widget and Firestore rules tests
- `functions/`: Firebase Cloud Functions
- `workers/profile-api/`: profile photo upload service

Read [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for how these parts fit
together.

## Setup

Install Flutter, Git and, for Android builds, the Android SDK and JDK 17. iOS
builds need macOS and Xcode. Check your setup with `flutter doctor`.

```powershell
git clone https://github.com/Shashin2002/GreenPlan_NSBM_MAD.git
cd GreenPlan_NSBM_MAD
flutter pub get
```

Copy `.env.example` to `.env` and fill in your API keys. `.env` is ignored by
Git, so never commit it. The app loads it automatically on Android and Chrome,
and non-empty `--dart-define` values override it. Values in `.env` are bundled
into the app, so anyone with the APK or web build can read them.

Firebase setup is described in [docs/SETUP.md](docs/SETUP.md). Without a valid
Firebase configuration, the app shows a setup screen instead of connecting.

## Run

```powershell
flutter devices
flutter run -d chrome
# Or on a connected Android device or emulator:
flutter run -d DEVICE_ID --flavor production
```

On Windows, Flutter needs Developer Mode turned on to build plugins for the
Windows desktop target. Android and web builds work without it.

## Validate and build

```powershell
flutter analyze --no-fatal-infos
flutter test
flutter build web
flutter build apk --release --flavor production
```

The release APK is written to
`build/app/outputs/flutter-apk/app-production-release.apk`.

## Team

| Member | Area |
|---|---|
| Shashin Sandeepa | Foundation and final wiring |
| Chamodyha Peshan | Authentication |
| Sachintha Dilshan | Dashboard and privacy |
| Sudeesha Ravisara | Crop management |
| Madushi Wijesekara | Scheduling |
| Kavishka Dewduni | Weather, mapping and yield |
| Member 8 | Farm business |
| Member 9 | Settings and knowledge |

See [CONTRIBUTING.md](CONTRIBUTING.md) for the branch and review workflow and
[COMMIT_PLAN.md](COMMIT_PLAN.md) for the commit plan.

## License

See [LICENSE](LICENSE).
