# Development and Staging environment setup

## Architecture and branch policy

GreenPlan uses reviewed promotions: feature branches -> `dev` -> `staging` ->
`main`. `main` stays the production/integration baseline. `dev` is active
integration and early testing. `staging` is for a selected, approved release
candidate. See [the branch audit](DEV_STAGING_BRANCH_AUDIT.md): the current
remote `dev` has valuable unique work and must be retained.

Create `staging` only after the team approves an exact `dev` commit and open a
reviewed PR for every promotion. Do not merge, reset, delete, or force-update
these shared branches during setup.

## Android variants and entry points

| Variant | App label | Android application ID | Entrypoint |
| --- | --- | --- | --- |
| Dev | GreenPlan Dev | `com.example.smart_gebere.dev` | `lib/main_dev.dart` |
| Staging | GreenPlan Staging | `com.example.smart_gebere.staging` | `lib/main_staging.dart` |

The Gradle `environment` flavor dimension gives each variant its own package
and resource label, so the two variants can coexist. A small DEV/STAGING banner
is displayed after successful initialization. Launcher artwork is unchanged.

`lib/main.dart` remains the existing unflavored startup path. Shared bootstrap
is `initializeGreenPlan`, which validates the selected environment before
Firebase, storage, settings, connectivity, Auth, or Firestore are initialized.

## Firebase and API isolation

The repository's existing client configuration targets
`smart-gebere-d230e`. That project has **not** been approved as Development or
Staging. The non-production entry points reject it and reject missing Firebase
fields. Therefore a Dev or Staging build without real configuration displays a
startup failure and is **NOT SAFE FOR BACKEND-CONNECTED TESTING**; it does not
fall back to the checked-in Firebase options.

Before backend testing, an authorized Firebase administrator must create or
approve distinct Development and Staging projects (or explicitly approved
equivalent isolated resources), register these Android application IDs, and
export each matching `google-services.json`:

```
android/app/src/dev/google-services.json
android/app/src/staging/google-services.json
```

Copy the matching examples to ignored local files and replace every placeholder
with values exported for that same app/project:

```
config/env/dev.json
config/env/staging.json
```

These files supply non-secret client options through `--dart-define-from-file`.
Never add service-account files, private API keys, keystores, or production API
URLs. No app-specific REST backend is configured in this repository; weather
and Gemini integrations use their existing non-secret configuration paths.
If a REST API is introduced, its non-production HTTPS base URL is optional but
validated and names that indicate production are rejected for non-production.

## Build and signing

Use the scripts after real per-flavor configuration is in place:

```powershell
./scripts/build_dev_apk.ps1
./scripts/build_staging_apk.ps1
```

They validate config existence, build the appropriate entrypoint, copy only a
real successful APK to `dist/apk/`, and print its size and SHA-256. Equivalent
commands are:

```powershell
flutter build apk --release --flavor dev -t lib/main_dev.dart --dart-define-from-file=config/env/dev.json
flutter build apk --release --flavor staging -t lib/main_staging.dart --dart-define-from-file=config/env/staging.json
```

Debug use is `flutter run --flavor dev -t lib/main_dev.dart` (and similarly
for Staging, with its dart-defines). Release currently uses `signingConfigs.debug`
in Gradle. It is acceptable only when clearly labelled as internal testing; an
approved release keystore and non-versioned `android/key.properties` are
required before distribution as a production-ready release.

## Verification and troubleshooting

Automated tests cover environment identities, labels, missing Firebase values,
same-project rejection, and production-like API rejection. Run `flutter pub
get`, `flutter test --no-pub`, and `flutter analyze --no-pub` before a PR.

On an actual device, confirm the displayed label, installed package ID, banner,
Firebase project/app ID, Auth user store, Firestore project, optional API URL,
and coexistence of both apps. Use dedicated test accounts and Firebase phone
test numbers only; never send real OTPs or use production data. Record defects
under [bug_tracking](bug_tracking/).

Common blockers are missing flavor-specific Google Services files, incomplete
dart-defines, Firebase console registration, unavailable signing credentials,
and absence of a device. None should be bypassed with copied or invented
Firebase values.

## Phase 10 Firebase-console checklist

The authenticated local Firebase CLI did not identify an approved GreenPlan
Development or Staging project. An authorized project owner must first name the
two exact existing projects (or explicitly authorize creation), neither of
which may be `smart-gebere-d230e`. For each approved project:

1. Register exactly one Android app using its matching package ID:
   `com.example.smart_gebere.dev` or
   `com.example.smart_gebere.staging`.
2. Enable the required Firebase Authentication providers and create only
   dedicated test accounts/test phone numbers; do not use production users or
   real SMS verification during setup.
3. Confirm Firestore is enabled with environment-appropriate rules and test
   data. Preserve the existing collection contracts.
4. Download that app's real `google-services.json` to the matching ignored
   flavor path and create the corresponding ignored `config/env/*.json` from
   its checked-in example. Every Dart define must refer to the same project and
   Android app.
5. Have the owner review the project ID, Firebase app ID, package ID, sender
   ID, and storage bucket before building. Do not copy or relabel the current
   `smart-gebere-d230e` values.

After the Firebase prerequisites are supplied, restore the project-approved
Gradle wrapper scripts/JAR from a trusted Gradle/Flutter toolchain source, run
the supplied build scripts, and verify their APK checksums on an Android device.
