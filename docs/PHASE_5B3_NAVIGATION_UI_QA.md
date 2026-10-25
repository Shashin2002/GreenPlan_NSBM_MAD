# Phase 5B.3 — Navigation and UI QA

## Scope

This pass audited the authenticated Dashboard, profile, settings, and personal
profile editor on `dev-chamoth`. It preserves the existing Dashboard design and
Firestore contracts. No Firebase project data, rules, or unrelated team module
was changed.

## Canonical navigation

`AuthSessionGate` is the application root. Its auth stream renders Splash when
signed out and `Home_Screen` when signed in. Dashboard tabs are implemented as
in-place content selections; feature pages are pushed above that root. Personal
profile reads and writes remain scoped to `user_data/{uid}`. Dashboard summaries
remain scoped to `Farmers/{uid}`.

| Visible control | Verified destination/status |
| --- | --- |
| Create task FAB, Quick Action, centre bottom button | `AgriculturePage` |
| Scan Disease | `disease.ImageAnalyzer` |
| Prices, Weather, Knowledge, AI Doctor, Yield, Field Map | Existing feature pages |
| Bottom tabs | Home, Crops, create task, Analytics, Profile (all implemented) |
| Profile | Farm Profile, Settings, Privacy, logout |
| Settings → Edit Profile | `EditPersonalProfilePage` |
| Recent crop plans | Existing Crops tab backed by `Farmers/{uid}` |

There is no verified standalone Designer, AI Bot, Calendar, or greenhouse-plan
wizard in this branch. Those destinations were intentionally not fabricated or
linked.

## Fixes and accessibility

- Primary create-task entry points now use a single-flight push guard, avoiding
  duplicate routes from rapid tapping.
- Dashboard quick actions and the centre create-task button have explicit
  button semantics and readable labels.
- Logout no longer pushes an independent Login page or an unconfigured named
  route. It signs out, clears pushed protected routes back to the root, and lets
  `AuthSessionGate` select the signed-out surface. A back gesture therefore
  cannot recover a previously pushed authenticated page.
- The existing Home/Profile/Settings/Edit Profile layouts already use scrollable
  bodies and SafeArea handling where applicable. The editor keeps labeled form
  fields, a read-only email, validation feedback, and a single-flight save.

## Dashboard states

The Phase 5B.2 behavior remains unchanged: one summary read is initiated from
auth-state handling rather than `build`; malformed/missing crop data is empty;
errors provide Retry; late responses are rejected by uid/request checks; and
sign-out or account changes clear prior summary values. Weather remains an
independent cached/fresh service.

## Automated coverage

`test/features/chamoth/stream/auth_session_gate_test.dart` now verifies that an
authenticated Dashboard is removed when the auth stream emits sign-out. Existing
tests continue to cover registration readiness, personal profile editor save,
and dashboard summary parsing. Full Firebase permission/offline and complete
Dashboard navigation widget tests need an injectable Home auth/dashboard
gateway; production Firebase was not used.

## Validation

- `flutter pub get`: exit 0.
- `flutter test --no-pub`: exit 0; 94 passed, 0 failed, 0 skipped.
- `flutter analyze --no-pub`: the analyzer started but the local command runner
  lost its completion handle after `Analyzing GreenPlan_NSBM_MAD...`; no success
  result is claimed. The earlier documented repository baseline is 0 errors,
  101 warnings, and 839 informational diagnostics.
- `flutter build apk --debug --no-pub`: the build launched Gradle and produced
  a fresh `build/app/outputs/flutter-apk/app-debug.apk` (230,005,340 bytes).
- `flutter build web --no-pub`: reached `Compiling lib/main.dart for the Web…`
  but did not complete in the local runner. Active Dart compiler processes were
  observed and the existing `main.dart.js` timestamp was not refreshed; no Web
  success is claimed and no process was terminated.
- `git diff --check`: exit 0 before the build-runner generated line-ending-only
  registrant working-tree noise. Those generated files are excluded from the
  change.

## Remaining dependencies and readiness

Designer, AI Bot, Calendar, and a canonical greenhouse-plan workflow require
their owning teams to provide verified destinations. A full responsive-device
matrix and live Firebase permission/offline checks remain release QA work.
The navigation changes are ready for review with those limitations.
