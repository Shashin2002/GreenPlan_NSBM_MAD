# Phase 5C — Integration Readiness Report

## Executive summary

Phase 5C revalidated the Chamoth-owned authentication, personal-profile,
Dashboard, and navigation integration at commit `a53ecaf`. The deterministic
Flutter suite passes with 95 tests. A fresh Android debug APK was produced.
The Web compiler continues to stall during the JavaScript Web compilation stage,
so this PR is **READY WITH LIMITATIONS**, not fully merge-ready.

## Repository state

- Repository: `Shashin2002/GreenPlan_NSBM_MAD`
- Branch: `dev-chamoth`
- Baseline commit: `a53ecaf1960b7eaedab2c078595a7c7a37558c48`
- Remote was aligned with that baseline when Phase 5C began.

## Completed feature inventory

The canonical app root is `AuthSessionGate`. It routes an unauthenticated
session to Splash and an authenticated session to Home. Canonical Signup writes
`user_data/{uid}` and uses the in-memory registration-readiness controller to
hold only a newly created account until profile initialization completes.

Profile editing reads and updates `user_data/{authenticated uid}`; it keeps the
email read-only, validates name/phone input, performs field-level updates, and
attempts a best-effort Firebase Auth display-name update only after Firestore
succeeds. Dashboard summaries read `Farmers/{uid}` and use defensive parsing
for nested crops/weeks/tasks. Dashboard and settings logout return to the root
auth gate, clearing pushed protected pages.

## Verification findings

### Authentication

Widget/unit coverage verifies Splash/Login/Signup rendering, validation,
consent, failed login feedback, password-reset dispatch, duplicate submissions,
registration readiness, profile-write retry, repeated auth state, and logout
route protection. The auth gate does not block established legacy sessions;
only the canonical in-flight registration is held pending `user_data` setup.

Live Firebase Auth, password reset delivery, persistence after process death,
and Firestore security-rule enforcement were not exercised: no production
account or data was accessed.

### Personal profile

Coverage verifies parsing, prefill, successful save dispatch, missing-profile
read-only behavior, and save failure behavior. Phase 5C adds the final case:
on a repository failure, the editor stays visible and shows its retryable
message. This protects offline/permission-style failures at the widget
boundary without calling Firebase.

### Dashboard and navigation

The Dashboard remains scoped to `Farmers/{uid}` and never fabricates task/crop
data. Existing tests cover malformed/missing nested data. Code inspection
confirms summary reads occur outside `build`, errors expose Retry, request/uid
guards reject stale data, and sign-out/account changes clear prior values.

Implemented routes are Home, Crops, create task, Analytics, Profile, Farm
Profile, Settings, Privacy, Edit Profile, and the existing quick-action pages.
Designer, standalone AI Bot, Calendar, greenhouse-plan details, and a separate
setup wizard have no verified canonical screen in this branch; they remain
team-owned dependencies and were not replaced with placeholder screens.

## Firebase and Firestore compatibility

Firebase configuration targets `smart-gebere-d230e`; Android application ID is
`com.example.smart_gebere`. Firestore rules provide owner-only access to the
four distinct, case-sensitive paths: `user_data/{uid}`, `users/{uid}`,
`Farmers/{uid}`, and `farmers/{uid}`. No collection migration, rule deployment,
or synthetic data was performed.

The two signup/profile contracts (`user_data` versus `users`/`Farmers`) remain
an architectural decision for the team. A process restart cannot safely infer
whether a missing `user_data` document belongs to a failed canonical signup or
a legitimate legacy user.

## Validation results

| Check | Result |
| --- | --- |
| `flutter pub get` | Exit 0 |
| `flutter test --no-pub` | Exit 0; 95 passed, 0 failed, 0 skipped |
| `flutter analyze --no-pub` | Started, but the local runner lost its completion handle after the analysis stage began. No fresh diagnostic total or success claim is made. Prior recorded baseline: 0 errors, 101 warnings, 839 infos. |
| `flutter build apk --debug --no-pub` | Build launched successfully and created a fresh APK at `build/app/outputs/flutter-apk/app-debug.apk`, 230,023,635 bytes, modified 2026-10-24 08:31 Asia/Colombo. The runner did not return its final exit line. |
| `flutter build web --no-pub` | Reproduced stall at `Compiling lib/main.dart for the Web…`; active compiler processes were observed and `build/web/main.dart.js` was not refreshed. No process was terminated and no Web success is claimed. |
| `git diff --check` | No content errors. Flutter tooling created only generated-registrant line-ending working-tree noise, which is excluded. |

Android emitted non-blocking compatibility warnings: Gradle 8.14, AGP 8.11.1,
and Kotlin 2.2.20 will lose future Flutter support; `shared_preferences_android`
requests compile SDK 36 while the project uses 34. These require coordinated
platform maintenance, not an unverified upgrade in this phase.

## Runtime smoke testing

Chrome and Edge are available, but no Android emulator/device is connected.
Browser startup was not repeated because the current Web compiler stall blocks
a trustworthy runtime bundle. No live authentication or Firestore runtime test
was performed.

## Security and privacy observations

Firebase client configuration and Android `google-services.json` contain public
application configuration, not service-account credentials. User-specific
Firestore accesses derive identity from Firebase Auth rather than caller-supplied
UIDs. The outstanding collection-contract decision and lack of emulator tests
remain the principal data-integrity risks.

## PR review checklist and remaining decisions

- [x] Branch is `dev-chamoth`; `main` was not modified or merged.
- [x] Deterministic tests pass and new failure-path coverage is included.
- [x] Android artifact was freshly generated.
- [ ] Obtain a complete analyzer result in an environment whose runner retains
  the analyzer process output.
- [ ] Resolve/reproduce the Flutter Web compiler stall with Flutter tooling
  logs; do not treat existing Web output as validation.
- [ ] Decide profile-schema compatibility and restart-time signup recovery.
- [ ] Obtain owners/canonical routes for Designer, AI Bot, Calendar, and
  greenhouse-plan functionality.
- [ ] Run Firebase Emulator or authorized test-account integration checks.

## Final verdict

**READY WITH LIMITATIONS.** The authenticated UI regression suite and Android
artifact are healthy, but the Web build stall, incomplete fresh analyzer result,
and unresolved cross-team/profile-contract dependencies should be resolved or
explicitly accepted before declaring the PR fully merge-ready.
