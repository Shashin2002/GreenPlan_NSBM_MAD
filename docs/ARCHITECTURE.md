# Architecture

GreenPlan is a Flutter app for greenhouse and crop farmers. It covers
greenhouse design, crop planning, fertilizer management, harvests, finance,
weather and AI crop advice. Firebase is the backend and Google Gemini powers
the AI features.

## Layers

```
┌──────────────────────────────────────────────┐
│  Screens (Flutter widgets)                   │  pages and widgets
├──────────────────────────────────────────────┤
│  State (Provider / ChangeNotifier)           │  app settings, connectivity, stores
├──────────────────────────────────────────────┤
│  Repositories and services                   │  one place per feature to load and save data
├──────────────────────────────────────────────┤
│  Data sources                                │
│   • Firebase Auth, Firestore, Storage,       │
│     Cloud Functions                          │
│   • Gemini AI (disease scans, advisor)       │
│   • Open-Meteo (weather)                     │
│   • Hive / SharedPreferences (offline cache) │
│   • Profile photo worker (Cloudinary)        │
└──────────────────────────────────────────────┘
```

## Startup (`lib/main.dart`)

1. Firebase startup is supported on Android and Web only. Other platforms show
   an explanation screen.
2. The environment config is validated, then the `.env` asset is loaded with
   `flutter_dotenv`. Any non-empty `--dart-define` values override it.
3. Firebase is initialized with the options for the selected environment.
4. The Hive offline storage is opened.
5. The app is wrapped in a `MultiProvider` that shares `AppSettings` and
   `ConnectivityService`, then opens the splash, auth and onboarding screens,
   followed by the home dashboard (`lib/stream/stream_provider.dart` decides
   which one based on the login state).
6. If startup fails, a startup error screen is shown instead of crashing.

There are three environments, each with its own entry file and Android flavor:

| Environment | Entry file | Android flavor | App ID suffix |
|---|---|---|---|
| Production | `lib/main.dart` | `production` | none |
| Dev | `lib/main_dev.dart` | `dev` | `.dev` |
| Staging | `lib/main_staging.dart` | `staging` | `.staging` |

Environment settings live in `lib/core/config/`. The per-environment
templates are in `config/env/*.json.example`.

## Folder map (`lib/`)

| Folder | Responsibility |
|---|---|
| `core/config/` | Environments, service keys, Cloudinary config |
| `core/services/` | Gemini client and guidance, disease analysis, greenhouse advisor, weather, connectivity, offline storage, logging |
| `core/models/`, `core/errors/`, `core/usecases/` | Shared models, failure types, use-case base class |
| `core/widgets/` | Shared header, bottom navigation, profile menu, AI response view |
| `features/` | One folder per feature (see below) |
| `auth/` | Login, signup, forgot password, phone OTP verification screens |
| `Home/` | Home dashboard, tasks, crop and weekly detail pages |
| `Disease_page/` | Photo-based disease detection |
| `scheduling/`, `task_management/` | Crop schedules and farm tasks |
| `settings/` | Language, AI reply language, measurement units, password, about |
| `l10n/` | Translations (English, Sinhala, Tamil) |
| `splash/`, `onboarding/`, `Loading/`, `stream/` | Launch flow and login-state routing |
| `geo_Location/` | Location permissions and location data |

## Features (`lib/features/`)

| Area | Folders |
|---|---|
| Greenhouse | `greenhouse_designer`, `designer`, `bill_of_materials`, `field_mapping` |
| Crops | `crop_library`, `crop_recommendation`, `farming_calendar` |
| Fertilizer | `growing_operations` (recipes, schedules, inventory, mix calculator, mixing timer, barcode scanner) |
| Harvest | `harvest`, `yield_prediction` |
| Business | `finance`, `market_prices`, `farm_records` |
| Advice | `ai_doctor`, `weather_advisor`, `knowledge_base` |
| Account | `auth`, `farmer`, `phone`, `personal_profile`, `farm_profile`, `notifications`, `privacy` |
| Team screens | `chamoth` |

### Code style inside a feature

Newer features use a three-layer split:

- `data/`: repositories that talk to Firestore or other services
- `domain/`: plain models and business logic, with no Flutter or Firebase
  imports
- `presentation/`: screens and widgets

`auth`, `farmer`, `greenhouse_designer`, `growing_operations` and
`yield_prediction` follow this pattern, and `auth` and `farmer` also use
`dartz` `Either` results with use-case classes. Older features keep pages and
data code side by side in one folder.

## Data

- **Firestore** holds user profiles, farm data, greenhouse plans, fertilizer
  recipes, schedules and inventory, harvests and disease history. Access rules
  are in `firestore.rules`, with emulator tests in `test/firestore_rules/`.
- **Firebase Storage and Cloudinary** store photos. Profile photos go through
  the `workers/profile-api/` Cloudflare Worker, which checks the Firebase login
  before uploading to Cloudinary.
- **Hive and SharedPreferences** cache data on the device for offline use and
  save local settings.
- **Cloud Functions** (`functions/`) run server-side jobs such as yield
  prediction.

## External services

| Service | Used for | Config key |
|---|---|---|
| Google Gemini | AI crop doctor, disease analysis, greenhouse advisor, recommendations | `GEMINI_API_KEY` / `API_KEY`, `GEMINI_MODEL` |
| Open-Meteo | Weather and weather advice | none (no key needed) |
| OpenWeather | Older location screens in `lib/geo_Location/` | `OPENWEATHER_API_KEY` |
| Firebase | Email login, phone number linking by OTP, database, storage, Cloud Functions | `lib/firebase_options.dart`, `android/app/google-services.json` |
| Cloudinary (through the worker) | Profile photos | `PROFILE_IMAGE_API_BASE_URL` |

Keys are read from `.env`, which is bundled into the app. Anyone with the
APK or web build can read these values, so treat them as public client keys.

## Identifiers

These technical identifiers are wired into the build and Firebase setup.
Changing them requires a coordinated migration:

- Dart package: `smart_gebere` (imports use `package:smart_gebere/...`)
- Android namespace and application ID: `com.example.smart_gebere`
- Firebase project: `smart-gebere-d230e`

## Tests and CI

- `test/` has unit and widget tests for most features, settings and
  localization.
- `.github/workflows/ci.yml` runs analysis and tests with Flutter 3.47.0.
