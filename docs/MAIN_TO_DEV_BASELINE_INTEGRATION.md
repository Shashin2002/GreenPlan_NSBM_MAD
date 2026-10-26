# Main-to-dev baseline integration

## Scope and strategy

This branch was created from `origin/dev` at
`e4b1a2f57a0f0d9795e834efdf92d3aeeac00997` and merged the approved
`origin/main` baseline at `3d04f467944b65089ecd741345f0df1f8a12bb11` using a
normal non-fast-forward merge. No shared branch was reset, replaced, deleted,
or force-pushed.

The merge commit is `bb89fa9`.

## Preserved dev work

The dev parent remains in merge history and preserves the existing work:

- `96ff4b2` locale persistence across platforms
- `ce9efab` localization resources and fallback delegates
- `287c63c` shared application-settings state
- `3d46880` application preferences screen
- `53e5158` searchable knowledge library

## Conflict resolution

One add/add conflict occurred in `lib/settings/settings_page.dart`. Both files
shared the localization and settings UI. The reviewed main-side version was
chosen for the three conflicting behaviors because it retains that UI while:

1. opening the merged personal-profile editor instead of showing an Edit
   Profile placeholder; and
2. returning to the AuthSessionGate-owned root after sign-out.

No generated plugin registrants were committed.

## Baseline provided by main

The merge restores the shared application entrypoint (`lib/main.dart`),
FlutterFire options (`lib/firebase_options.dart`), Android/Gradle baseline,
AuthSessionGate-compatible startup, Firebase Auth and Firestore integrations,
profile support, and their tests. Existing collection names are unchanged:
`user_data`, `users`, `Farmers`, and `farmers`.

This is a baseline-only change. It does not add Dev/Staging flavors, invent
Firebase values, modify Firebase cloud data, or enable billing.

## Validation

| Check | Result |
| --- | --- |
| `flutter pub get` | Passed |
| `flutter test --no-pub` | Passed: 101 tests |
| `flutter analyze --no-pub` | Failed with 1,022 diagnostics, including existing warnings and info-level lints; policy unchanged |
| Fresh `flutter build apk --debug --no-pub` | No APK was produced; not verified successful |

The debug-build attempt reached Gradle configuration and emitted an unsupported
Kotlin plugin version warning (`2.2.20` versus embedded Kotlin `2.0.21`), but
did not produce `build/app/outputs/flutter-apk/app-debug.apk`. This must be
resolved or reproduced in CI before claiming Android build readiness.

## Remaining dependencies and PR readiness

The merged Firebase client files still identify the existing approved project
configuration; no new credentials were created or altered. Runtime Firebase,
phone-auth provider, device, and release-signing validation remain separate
team responsibilities.

The branch is suitable for review as a baseline-integration PR with the
analyzer and debug-APK limitations called out. A follow-up flavor integration
should be based on this reviewed baseline, not by merging unrelated main
history into `dev` again.
