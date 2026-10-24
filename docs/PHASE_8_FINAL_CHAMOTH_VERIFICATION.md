# Phase 8 Final Chamoth Verification

Date: 2026-10-24
Branch: `dev-chamoth`
Base reviewed: `origin/main` at `a17b38477b23650660ef28ff86dbe334e3ec9e8d`

## Scope and branch state

At the start of this verification, `dev-chamoth` and `origin/dev-chamoth`
both resolved to `11437e62b928f5ad88898fb31769b0e518aef7e2`. The branch is 21
commits ahead of `origin/main`, whose commit is the merge base. No merge,
duplicate PR, account creation, account deletion, or real SMS send was
performed.

The only pre-existing working-tree changes were generated Linux/macOS/Windows
plugin registrant line-ending changes. They are intentionally excluded from
this work and must not be staged.

## Seven-screen acceptance review

| Screen | Result | Verification evidence | Limitation |
| --- | --- | --- | --- |
| Splash | Ready for review | Widget coverage confirms welcome content, Get Started, Login and Signup routes. | Visual Figma parity was not live-device checked. |
| Login | Ready for review | Email/password validation, loading, retry and root-route behavior are covered by focused tests. | Live Firebase email/password sign-in was not run. |
| Signup | Ready for review | Validation, consent, pending-submit guard and registration-readiness retry are covered. | Live Firebase creation and Firestore rules were not run. |
| OTP | Ready for review with limitations | Native-only credential linking preserves the signed-in user, checks session/UID, cancels stale callbacks, prevents duplicate completion, and reports provider failures immediately. Five focused OTP tests pass. | Firebase Phone Console settings and an Android device/test number were unavailable. |
| Dashboard | Ready for review | Auth gate and dashboard-summary tests cover protected routing, retry data handling and signed-out removal. | No live farmer data/greenhouse portfolio was introduced or verified. |
| Profile | Ready for review | Profile uses `user_data/{uid}` and the optional Verify phone entry reads the canonical personal profile. It now ignores an account switch and shows a recoverable profile-read error. | No live Firestore permission/offline verification. |
| Edit Profile | Ready for review | Tests cover prefill, field-level save, legacy missing documents and retryable failures. | No live Firestore permission/offline verification. |

## Phone-verification security and contract review

- Phone verification remains optional and is not part of Login or Signup.
- `FirebasePhoneVerificationGateway` links `PhoneAuthCredential` to the
  current Firebase user; it does not use standalone phone sign-in and does not
  replace the Firebase UID.
- The current user UID and a session counter guard automatic/manual callbacks;
  `cancel()` invalidates pending work on dispose/logout/navigation.
- Status is derived from `FirebaseAuth.currentUser.phoneNumber`, not a
  Firestore flag. The personal-profile schema remains `user_data/{uid}`;
  verification writes neither `users`, `Farmers`, nor `farmers`.
- Sri Lankan normalization is reused before verification. Invalid code,
  expiration, rate limiting, connectivity, credential-in-use and
  already-linked failures are mapped to user-facing messages. Provider
  callback failures are now displayed immediately rather than deferred until
  another user action.
- Web remains intentionally unavailable and returns an honest unavailable
  error. No production app-verification bypass was added.

## Commands and actual results

| Command | Result |
| --- | --- |
| `flutter pub get` | Passed. |
| `flutter test --no-pub` | Passed: 101 tests. |
| `flutter analyze --no-pub` | Completed with 1,022 existing project-wide warnings/infos; no analyzer errors were reported. This is not a clean analyzer baseline. |
| `flutter build apk --debug --no-pub` | Inconclusive. Gradle started `assembleDebug`, but no completion line was returned and the existing APK stayed at 230,023,635 bytes with timestamp `2026-10-24 08:31:07 +05:30`; it is not claimed as a fresh successful build. |
| `flutter build web --no-pub` | Inconclusive after one bounded attempt. It remained at `Compiling lib\\main.dart for the Web...` without a success result; no stale output is claimed as a fresh Web build. |
| `git diff --check` | Passed for the reviewed changes. |

`flutter devices` and `adb devices` found no Android device or emulator. The
available targets were Windows, Chrome and Edge only. Consequently, no APK
install, Android runtime check, Firebase test-number request, or Firebase UID
before/after comparison was performed.

## Firebase readiness

The repository is configured for Firebase project `smart-gebere-d230e`, but
this environment had no authenticated Firebase Console session or supplied
fictional test number. The following Console actions therefore remain
unverified: Phone provider enabled, Sri Lanka SMS region policy, Android
SHA-1/SHA-256 registration, and the fictional-number configuration. This
report makes no claim that any of them succeeded.

When an authorized Android emulator/device and fictional test number are
available: sign in to an existing email/password account, record its Firebase
UID, update the canonical Profile phone if needed, open Profile > Verify
phone, enter the configured Firebase test code, then confirm that the UID is
unchanged and Profile shows `Phone verified`. Do not use a real phone number
or send a real SMS without explicit authorization.

## PR readiness

The comparison against `origin/main` was refreshed successfully. The branch
contains 21 commits ahead of main before the Phase 8 follow-up commit and has
no local merge in progress. Existing remote PR status, CI checks and GitHub
conflict presentation could not be inspected from this environment.

Verdict: **READY FOR REVIEW WITH LIMITATIONS**. Code-level auth, OTP, profile,
navigation and regression coverage is ready for review; a merge decision
should wait for a verifiable fresh Android build and authorized native Firebase
phone-linking smoke test, plus normal PR CI/conflict checks.
