# API Reference

This document describes the external APIs and internal services that GreenPlan
uses. Every entry points to the code that implements it. Secret values are never
shown; use the placeholders in `.env.example` and `config/env/*.json.example`.

---

## Table of Contents

1. [Configuration and Keys](#configuration-and-keys)
2. [Google Gemini API](#google-gemini-api)
3. [Weather APIs](#weather-apis)
4. [Firebase](#firebase)
5. [Profile Image API (Cloudflare Worker + Cloudinary)](#profile-image-api-cloudflare-worker--cloudinary)
6. [Harvest Photo Uploads (Cloudinary)](#harvest-photo-uploads-cloudinary)
7. [Internal Services](#internal-services)
8. [Legacy Code Paths](#legacy-code-paths)

---

## Configuration and Keys

### Runtime keys (`.env` / `--dart-define`)

`lib/main.dart` loads `.env` with `flutter_dotenv` and merges any non-empty
`--dart-define` values for the same names. `serviceEnvironment()` in
`lib/core/config/service_environment.dart` then normalises them:

| Key | Purpose | Notes |
|-----|---------|-------|
| `GEMINI_API_KEY` | Gemini API key | First non-empty of `GEMINI_API_KEY`, `API_KEY`, `GOOGLE_API_KEY` is copied to all three. |
| `API_KEY` | Alias of the Gemini key | Kept for older call sites. |
| `GEMINI_MODEL` | Gemini model name | Defaults to `gemini-3.5-flash-lite` when empty. |
| `OPENWEATHER_API_KEY` | OpenWeather key | Only used by the legacy `LocationService` (see [Legacy Code Paths](#legacy-code-paths)). `apiKeyW` is an alias. |

The `.env` file is bundled into the app, so these values are not secret on the
client. The Cloud Function keeps its own Gemini key as a server-side secret.

### Build-time environment (`--dart-define-from-file`)

`lib/core/config/environment_configs.dart` defines three environments:

| Environment | Display name | Android application ID | Firebase source |
|-------------|--------------|------------------------|-----------------|
| production | GreenPlan | `com.example.smart_gebere` | `lib/firebase_options.dart` (project `smart-gebere-d230e`) |
| dev | GreenPlan Dev | `com.example.smart_gebere.dev` | `DEV_FIREBASE_*` defines |
| staging | GreenPlan Staging | `com.example.smart_gebere.staging` | `STAGING_FIREBASE_*` defines |

Keys in `config/env/dev.json.example` and `staging.json.example`:

- `<ENV>_FIREBASE_API_KEY`, `<ENV>_FIREBASE_APP_ID`,
  `<ENV>_FIREBASE_MESSAGING_SENDER_ID`, `<ENV>_FIREBASE_PROJECT_ID`,
  `<ENV>_FIREBASE_STORAGE_BUCKET`
- `<ENV>_API_BASE_URL` (optional; must be absolute HTTPS)
- `PROFILE_IMAGE_API_BASE_URL` (profile Worker URL)

`EnvironmentConfig.validate()` (`lib/core/config/app_environment.dart`) rejects
missing Firebase values, non-HTTPS API URLs, production-looking hosts in
non-production builds, and any dev/staging build that points at
`smart-gebere-d230e`.

Cloudinary settings (`lib/core/config/cloudinary_config.dart`) are also
`--dart-define` values: `CLOUDINARY_CLOUD_NAME` and `CLOUDINARY_UPLOAD_PRESET`
(both have built-in defaults).

---

## Google Gemini API

The app calls Gemini through the `google_generative_ai` package
(endpoint `generativelanguage.googleapis.com`). The model name comes from
`GEMINI_MODEL` and the key from `GEMINI_API_KEY` / `API_KEY`.

### Shared helpers (`lib/core/services/`)

| File | Role |
|------|------|
| `ai_client.dart` | `AIClient`, an `http.BaseClient` passed to `GenerativeModel`. Retries up to 3 times on HTTP 500/502/503/504 with a 60 s timeout per attempt. With `lowLatency: true` it sets `thinkingLevel: minimal` for Gemini 3 Flash / Flash-Lite models. |
| `ai_guidance.dart` | `agriculturalAIGuidance`, the shared system instruction. |
| `ai_reliability.dart` | `AIReliability`: pulls JSON objects/arrays out of model text, validates crop, disease and weekly-task results, computes confidence labels, and supplies offline fallback crop and disease results. |
| `ai_user_data.dart` | `AiUserData`: loads and summarises the signed-in user's farm, finance and greenhouse data from Firestore so it can be added to AI prompts. |
| `greenhouse_advisor.dart` | Greenhouse-specific prompt rules, reference sources, and a fixed "Greenhouse AI" identity reply for questions about the underlying model. |
| `greenplan_app_knowledge.dart` | In-app feature knowledge used by the assistant. |
| `disease_analysis_service.dart` | `DiseaseAnalysisService.analyze(bytes, language)`: sends a plant image to Gemini, detects JPEG/PNG/WebP MIME type, retries once on "unavailable" errors, and on web can fall back to a second model. |

### Features that call Gemini

| Feature | Code | Notes |
|---------|------|-------|
| AI Crop Doctor (chat) | `lib/features/ai_doctor/ai_crop_doctor_page.dart` | Chat model with `AIClient`, safety settings, temperature 0.2, max 1024 output tokens. Adds account data via `AiUserData`. |
| Disease detection (image) | `lib/Disease_page/DiseaseDetection.dart` → `DiseaseAnalysisService` | Reached from Home, AI Doctor routes and the Greenhouse Designer module. |
| Market prices | `lib/features/market_prices/market_prices_gateway.dart` | `GeminiMarketPricesGateway` requests JSON price estimates for Sri Lanka in LKR. Results are labelled "AI illustrative estimate (unverified)" and cached in Hive. |
| Weather advisor | `lib/features/weather_advisor/weather_advisor_page.dart` | Farming advice from Open-Meteo data. Uses `GEMINI_API_KEY`; falls back to `gemini-1.5-flash` only if `GEMINI_MODEL` is missing. |
| Yield prediction | `lib/features/yield_prediction/data/yield_prediction_service.dart` | Does **not** call Gemini from the app. It calls the `predictYield` Cloud Function (below). |
| Crop suggestions / weekly schedule (legacy) | `lib/task_management/list_suggestion.dart`, `lib/scheduling/schedule.dart`, `lib/geo_Location/location.dart` | See [Legacy Code Paths](#legacy-code-paths). |

Crop Recommendation (`lib/features/crop_recommendation/`) and Harvest
prediction (`lib/features/harvest/data/harvest_prediction_engine.dart`) run
locally and do not call Gemini.

---

## Weather APIs

### Open-Meteo (main source, no key)

`WeatherService.instance` in `lib/core/services/weather_service.dart` calls
`https://api.open-meteo.com/v1/forecast`.

| Method | Data | Notes |
|--------|------|-------|
| `getCurrentWeather({forceRefresh})` | temperature, humidity, wind speed, weather code | Uses device location (`geolocator`). Returns cached data first; on error returns stale cache or a placeholder. |
| `getWeatherForecast({forceRefresh})` | 7-day max/min temperature, precipitation, weather code | Returns `{'daily': []}` on error. |
| `getWeatherAtCoordinates(lat, lon, {forceRefresh})` | current conditions | For manually entered farm/greenhouse coordinates. Validates the range and throws on errors instead of returning a placeholder. |

Results are cached in the Hive `weather_cache` box (`OfflineStorage`).
`lib/features/weather_advisor/weather_advisor_page.dart` also calls Open-Meteo
directly.

### OpenWeather and Open-Elevation (legacy only)

Only the legacy `LocationService` (`lib/geo_Location/location.dart`) uses
`api.openweathermap.org/data/2.5/weather` (needs `OPENWEATHER_API_KEY`) and
`api.open-elevation.com/api/v1/lookup`. See
[Legacy Code Paths](#legacy-code-paths).

---

## Firebase

Firebase project (production): `smart-gebere-d230e`, configured in
`firebase.json` and `lib/firebase_options.dart`. Only Android and web are
supported; other platforms show an "unsupported platform" screen
(`lib/main.dart`).

### Authentication

| Flow | Code |
|------|------|
| Email/password sign-in, password reset | `lib/auth/login/login.dart`, `lib/settings/settings_page.dart` |
| Registration (creates user and `user_data/{uid}`) | `lib/auth/signup/registration_service.dart` |
| Email verification | `lib/auth/verification/signup_verification_page.dart` |
| Phone OTP | `lib/auth/phone_verification/phone_verification.dart`, `verify_otp_page.dart`. `verifyPhoneNumber` sends the code and the resulting credential is **linked** to the signed-in account (`linkWithCredential`); it is not a separate sign-in method. Country codes: `lib/features/phone/country_phone.dart`. |

`lib/features/auth/` contains a separate repository-style auth layer that
writes `users/{uid}`; it is not imported by the running app.

### Cloud Firestore

Collections used by the app:

| Path | Used by |
|------|---------|
| `user_data/{uid}` | Personal profile, registration, profile photo metadata (`lib/features/personal_profile/`, `lib/auth/signup/`) |
| `Farmers/{uid}` | Home dashboard, crops, greenhouse plans (`greenhousePlans`), Cloud Function ownership check |
| `Farmers/{uid}/fertilizer_inventory`, `fertilizer_purchase_history`, `fertilizer_inventory_operations` | `lib/features/growing_operations/data/firestore_fertilizer_inventory_repository.dart` |
| `Farmers/{uid}/fertilizer_entries` | `firestore_fertilizer_schedule_repository.dart` |
| `users/{uid}/fertilizer_recipes`, `users/{uid}/custom_fertilizers` | `firestore_fertilizer_recipe_repository.dart` |
| `farmers/{uid}` | Farm profile, farming calendar, AI account data |
| `farmers/{uid}/{harvests, records, greenhouses, cropLibrary, buyers, sales, reminders, checklist}` | Harvest module (`lib/features/harvest/data/harvest_repository.dart`), greenhouse records (`lib/features/farm_records/`) |
| `farmers/{uid}/disease_results` | Offline sync in `lib/core/services/connectivity_service.dart` |
| `knowledge_base` | `lib/features/knowledge_base/knowledge_base_page.dart` |

Note: both `Farmers` (capital F) and `farmers` (lower case) exist and hold
different data.

### Firestore security rules (`firestore.rules`)

- `user_data/{uid}`: owner only. Clients cannot create or change the
  `profileImage` field; only the profile Worker writes it.
- `users/{uid}`: owner only. `fertilizer_recipes` are create/read/delete only
  (no update) with strict field validation; `custom_fertilizers` are validated
  on create and update.
- `Farmers/{uid}`: owner only. Fertilizer inventory, purchase history and
  inventory operations are schema-validated; purchase history and operations
  are append-only. `fertilizer_entries` must reference a valid crop or active
  greenhouse plan in the parent document.
- `farmers/{uid}`: owner only, plus the listed harvest subcollections.
- Everything else is denied by default. This means `knowledge_base` and
  `farmers/{uid}/disease_results` are not readable/writable under the current
  rules.

### Cloud Storage (`storage.rules`)

- `users/{uid}/profile/{fileName}`: owner only, images up to 5 MB, JPEG/PNG/WebP.
  Used by `FirebaseProfilePhotoRepository` (`lib/features/personal_profile/profile_photo.dart`),
  now mainly for removing older profile photos.
- `HarvestRepository.uploadPhoto` writes to `farmers/{uid}/harvests/...`, which
  the current storage rules do not allow.

### Cloud Functions (`functions/`)

`predictYield` (`functions/src/index.ts`), see `functions/README.md`:

- Second-generation callable, region `asia-south1`, 45 s timeout, 256 MiB.
- Requires a signed-in user. If a greenhouse is selected, it checks
  `Farmers/{uid}.greenhousePlans` for a matching `id` and `ownerUid`.
- Calls Gemini (`gemini-3.5-flash-lite`) with the `GEMINI_API_KEY` Functions
  secret; the key is never shipped in the app.
- Client: `FirebaseCallableYieldPredictionService`. Error codes are mapped to
  messages: `unauthenticated`, `permission-denied`, `invalid-argument`,
  `resource-exhausted`, `unavailable` / `deadline-exceeded`.

### Analytics and Crashlytics

`firebase_analytics` and `firebase_crashlytics` are listed in `pubspec.yaml`,
but no Dart code calls them. `LoggerService`
(`lib/core/services/logger_service.dart`) has a placeholder for Crashlytics
reporting.

---

## Profile Image API (Cloudflare Worker + Cloudinary)

Code: `workers/profile-api/` (Worker `greenplan-profile-api`, staging
`greenplan-profile-api-staging`). Client:
`lib/features/personal_profile/cloudinary_profile_photo_repository.dart`.
The app reads the base URL from `--dart-define PROFILE_IMAGE_API_BASE_URL`
(HTTPS, or HTTP only for localhost / `10.0.2.2`). The Worker README says it has
not been deployed yet.

| Endpoint | Description |
|----------|-------------|
| `GET /health` | Service status. |
| `POST /v1/profile-image/upload-signature` | Verifies the Firebase ID token, applies rate limits, creates a pending upload and returns signed Cloudinary parameters. |
| *(direct)* `POST https://api.cloudinary.com/...` | The app uploads the image straight to Cloudinary with the signed fields. |
| `POST /v1/profile-image/commit` | Worker checks the asset with the Cloudinary Admin API and writes `user_data/{uid}.profileImage`. |
| `DELETE /v1/profile-image` | Removes the user's profile image reference; cleanup runs in the background. |

All `/v1` calls need `Authorization: Bearer <Firebase ID token>`. Errors come
back as `{ "error": "<code>" }`, e.g. `unauthenticated` (401),
`profile_conflict` (409), `upload_expired` (410), `asset_invalid` /
`asset_not_found` (422), rate limited (429), environment not allowed (403),
not configured (503).

Worker configuration (`wrangler.toml` and Worker secrets):
`FIREBASE_PROJECT_ID`, `ALLOWED_ORIGINS`, `CLOUDINARY_CLOUD_NAME`,
`CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET`,
`FIREBASE_SERVICE_ACCOUNT_EMAIL`, `FIREBASE_SERVICE_ACCOUNT_PRIVATE_KEY`, and
the `PROFILE_UPLOADS` Durable Object binding (pending uploads, rate limits,
cleanup alarms). See `workers/profile-api/README.md` and `SECURITY.md`.

---

## Harvest Photo Uploads (Cloudinary)

`HarvestPhotoUploadService` (`lib/features/harvest/data/harvest_photo_upload_service.dart`)
uploads harvest images to `https://api.cloudinary.com/v1_1/<cloud name>/image/upload`
with the unsigned preset from `CLOUDINARY_UPLOAD_PRESET`. Limit 5 MB, 30 s
timeout, one retry. Returns `secure_url` and `public_id`.

---

## Internal Services

| Service | File | Purpose |
|---------|------|---------|
| `OfflineStorage` | `lib/core/services/offline_storage.dart` | Hive boxes: `crop_suggestions`, `disease_results`, `weather_cache`, `market_prices`, `farm_profile`, `farm_records`, `knowledge_base`, `sync_queue`, `user_prefs`. |
| `PrivateCacheSession` | `lib/core/services/private_cache_session.dart` | Scopes cached data to the signed-in user. |
| `ConnectivityService` | `lib/core/services/connectivity_service.dart` (+ `connectivity_io/web/stub.dart`) | Online/offline state and syncing queued records to Firestore. |
| `WeatherService` | `lib/core/services/weather_service.dart` | Open-Meteo weather with caching. |
| `DiseaseAnalysisService` | `lib/core/services/disease_analysis_service.dart` | Gemini image diagnosis. |
| `AIClient`, `AIReliability`, `AiUserData` | `lib/core/services/` | See [Google Gemini API](#google-gemini-api). |
| `LoggerService` | `lib/core/services/logger_service.dart` | App logging. |
| `ContentService` | `lib/core/services/content_service.dart` | Reads `config`, `knowledge_base`, `announcements`, `crop_templates`. Not used by any screen at present. |
| `FirebaseCallableYieldPredictionService` | `lib/features/yield_prediction/data/yield_prediction_service.dart` | Calls `predictYield`. |
| `HarvestRepository` | `lib/features/harvest/data/harvest_repository.dart` | Harvest records, reports and photos. |

---

## Legacy Code Paths

These older files are still reachable from the Home screen
(`Home.dart` → `task_management/descrition.dart` → `list_suggestion.dart`):

- `lib/geo_Location/location.dart` (`LocationService`): device location,
  Open-Elevation altitude, OpenWeather current weather (`OPENWEATHER_API_KEY`)
  and Gemini crop suggestions.
- `lib/scheduling/schedule.dart`: Gemini weekly task schedule.
- `lib/geo_Location/wetherdata.dart`: Open-Meteo daily forecast for the weekly
  detail page.

If `OPENWEATHER_API_KEY` is empty, `LocationService.getWeather` throws, so this
flow needs that key to work.
