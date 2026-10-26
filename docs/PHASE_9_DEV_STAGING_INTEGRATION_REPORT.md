# Phase 9: Dev/Staging environment integration

## Git state and strategy

- Updated `origin/dev`: `7b6e67d5cfadf4d02f8acc36daadb1117ac8f1d1`
- Source environment implementation: `12db097047d5f2dbfc0df837368ea3d4e31b827c`
- Working branch: `feature/dev-staging-integration`

The former integration branch had no independent commits and was safely
fast-forwarded from its old Dev base to the updated `origin/dev` baseline.
The environment implementation was then applied using `git cherry-pick
--no-commit 12db097`. It applied without conflicts. No unrelated `main`
history was merged into this branch.

## Preserved Dev baseline

The updated bootstrap (`lib/main.dart`), FlutterFire options, AuthSessionGate,
profile integration, localization, settings, and knowledge-base features were
already present on `dev` and are retained. The original valuable commits remain
in the base history: `96ff4b2`, `ce9efab`, `287c63c`, `3d46880`, and `53e5158`.

The flavor integration only refactors the existing bootstrap into
`initializeGreenPlan(EnvironmentConfig)` and leaves existing feature routing,
Firebase Auth UID handling, and Firestore collection contracts unchanged:
`user_data`, `users`, `Farmers`, and `farmers`.

## Environment features

| Environment | Android ID | Label | Entrypoint |
| --- | --- | --- | --- |
| Dev | `com.example.smart_gebere.dev` | GreenPlan Dev | `lib/main_dev.dart` |
| Staging | `com.example.smart_gebere.staging` | GreenPlan Staging | `lib/main_staging.dart` |

Android uses the `environment` flavor dimension. Distinct package IDs permit
co-installation, but no device session was run.

The typed environment configuration fails closed when Firebase values are
missing and rejects `smart-gebere-d230e` for Dev/Staging. It also rejects a
production-like non-production API URL. No Firebase project, app registration,
credentials, cloud data, security rule, or billing change was made.

The app uses Firebase Auth/Firestore plus public weather and AI integrations;
no app-specific REST base URL was found. Any future non-production REST URL is
validated through the typed configuration.

## Validation

| Check | Result |
| --- | --- |
| `flutter pub get` | Passed |
| Full `flutter test --no-pub` | Passed; 106 tests (101 baseline + 5 environment tests) |
| Focused environment test | Passed; 5 tests |
| Focused analyzer | Passed; no issues in environment/bootstrap files |
| Full `flutter analyze --no-pub` | 1,022 existing warnings/info diagnostics; analyzer policy unchanged |

## Android and APK status

No Dev or Staging APK was built. This is intentional and safe because all of
the following external prerequisites are absent:

- `android/app/src/dev/google-services.json`
- `android/app/src/staging/google-services.json`
- `config/env/dev.json`
- `config/env/staging.json`
- a tracked, usable `android/gradlew.bat`

No APK artifact exists. The current Gradle release type still uses
`signingConfigs.debug`, so it is not production-distribution signing.

After approved Firebase projects/apps are registered, provide matching files
at the paths above and run `scripts/build_dev_apk.ps1` or
`scripts/build_staging_apk.ps1`. The scripts copy only a real successful APK
and print its size and SHA-256.

## PR review

The intended PR diff is limited to flavors, environment bootstrap/configuration,
example configuration files, scripts, tests, bug templates, and documentation.
No APK binaries, service accounts, private API keys, flavor-specific Firebase
files, or generated plugin registrants are included.

## Readiness verdict

**READY FOR SECOND PR WITH EXTERNAL CONFIGURATION PENDING.** The code safely
fails closed until separate Dev and Staging Firebase registrations and local
build configuration are supplied.
