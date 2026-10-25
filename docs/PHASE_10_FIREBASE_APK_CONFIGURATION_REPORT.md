# Phase 10: Firebase and APK configuration report

## Branch and baseline

- Base `origin/dev`: `3f52e75364823556230f4f6046bb7f03c9c82ed2`
- Working branch: `feature/dev-staging-firebase-apks`
- Phase 9 infrastructure: present in the Dev baseline.

## Initial audit

The Dev and Staging flavors, application IDs, labels, entrypoints, typed
configuration, build scripts, templates, tests, bug tracking, and fail-closed
Firebase checks are present. Environment selection happens before Firebase
initialization. The original Firebase client files and `firebase.json` refer
only to `smart-gebere-d230e`; the non-production configuration rejects that
project and missing values.

## Firebase discovery

Firebase CLI `15.34.0` is installed and authenticated. The accessible project
inventory contains `expenses-management-f64ea`, `nsbmdays`,
`smart-gebere-d230e`, and `student-crud-app-985d9`. None was identified by an
authorized owner as GreenPlan Development or Staging. FlutterFire CLI is not
installed.

No Firebase project, Android app registration, Authentication provider,
Firestore database/rule, billing setting, credential, test account, or cloud
data was created or changed. Development and Staging project IDs therefore
remain pending and must not be inferred from the inventory.

## Required mapping

| Environment | Android package | Google Services path | Dart-define path | Firebase project |
| --- | --- | --- | --- | --- |
| Dev | `com.example.smart_gebere.dev` | `android/app/src/dev/google-services.json` | `config/env/dev.json` | Pending owner designation |
| Staging | `com.example.smart_gebere.staging` | `android/app/src/staging/google-services.json` | `config/env/staging.json` | Pending owner designation |

The two project IDs, Android app IDs, sender IDs, storage buckets, and client
keys must be exported from their matching app registrations; no values may be
copied from `smart-gebere-d230e` or invented.

## Service isolation

| Integration | Classification | Evidence / action |
| --- | --- | --- |
| Firebase Auth and Firestore | Pending configuration | Fail-closed configuration prevents non-production fallback to the existing project. |
| App-specific REST backend | Pending / not found | No configured app REST base URL was found. |
| Weather services | Shared non-sensitive external service | Existing public weather integrations are not Firebase-environment isolated. |
| AI/Gemini services | Pending local non-secret configuration | Existing dotenv configuration must use approved test-safe keys and quotas. |

## Android and signing

`gradle-wrapper.properties` requests Gradle 8.14, but `android/gradlew`,
`android/gradlew.bat`, and the wrapper JAR are not tracked or available in this
fresh worktree. Flutter's template does not provide a directly copyable wrapper
binary and no complete trusted local Gradle distribution was available. No
wrapper binary was invented or downloaded.

The Android project declares AGP 8.11.1 and Kotlin 2.2.20. No version upgrade
was made. Release builds use `signingConfigs.debug`, so any future release-mode
artifact is internal-testing only until an approved release signing setup is
provided.

## Validation

- `flutter pub get`: passed.
- Full `flutter test --no-pub`: passed, 106 tests.
- Environment safeguards cover distinct labels/IDs, missing configuration,
  prohibited Firebase project rejection, and production-like API rejection.
- Focused environment/bootstrap analysis: passed with no issues.
- Full `flutter analyze --no-pub`: 1,022 existing warnings/info diagnostics;
  analyzer policy was not relaxed.
- No Android device/emulator was available; Flutter found Windows and web only,
  and `adb` is unavailable.
- No Dev or Staging APK was attempted or produced because the two genuine
  Firebase configurations and wrapper infrastructure are missing.

## Exact owner actions

1. Identify or authorize creation of two named GreenPlan Firebase projects.
2. Register the two package IDs in their respective projects; do not register
   either in `smart-gebere-d230e`.
3. Configure Auth, Firestore, security rules, test users, and any test phone
   settings for each environment.
4. Export the two Google Services files and matching FlutterFire/Dart values to
   the ignored paths above.
5. Restore the Gradle wrapper using the team's approved Gradle 8.14 source,
   then validate `gradlew.bat --version` and `tasks --all`.
6. Run both build scripts and capture APK checksums. Connect an Android device
   or emulator to verify installation, coexistence, Firebase mapping, and
   non-production test accounts.

## Recommendation

**LOCAL INFRASTRUCTURE READY — FIREBASE SETUP PENDING.** This branch contains
only safe documentation/ignore updates. It does not claim Firebase setup, APK
generation, signing, or runtime verification.

The existing CI intentionally remains unchanged: adding mandatory flavor builds
without Firebase configuration would either fail every run or require secrets
to be committed. A future workflow should use protected Development/Staging
environments or secrets to materialize the ignored configuration only for an
authorized build, while retaining analyzer/test failures as blocking.
