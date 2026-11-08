# Phase 13: Signup verification and password recovery

## Architecture decision

GreenPlan has Firebase Auth, the native phone credential-linking gateway, and
Firebase email action APIs. It has no checked-in Cloud Functions, approved email
OTP service, privileged recovery backend, or Firebase Admin credentials.
Accordingly, this phase uses only trusted Firebase mechanisms; no client OTP is
generated, stored, or accepted.

## Implemented flows

- After profile initialization, signup remains in `verificationPending` and
  `AuthSessionGate` withholds the dashboard for that temporary UID.
- The verification screen offers masked Email and Phone destinations. Email
  invokes Firebase `sendEmailVerification`, then reloads the authenticated user
  and accepts only Firebase's `emailVerified` authority. Phone uses the
  existing Firebase native verification gateway and `linkWithCredential`, which
  preserves the email/password UID and existing duplicate-completion controls.
- Provider-confirmed completion signs out the temporary registration session,
  clears in-memory readiness, removes verification routes, and opens Login.
- The Login password-recovery UI remains Firebase `sendPasswordResetEmail`.
  It now uses generic success/failure copy so the UI does not disclose whether
  an email address has an account. Firebase's hosted action handler owns reset
  code validation and new-password entry.

## Custom password-reset page prerequisite

The app does not currently have an approved custom reset-action domain or an
in-app handler for Firebase's one-time reset code. Until that is configured,
reset links must continue to open Firebase's hosted password-reset page; the
app must not direct users to an invented URL or claim that a custom reset page
is active.

To enable a custom reset page, an authorized Firebase project administrator
must configure and verify an HTTPS Firebase Hosting domain in Firebase
Authentication's authorized domains and set the password-reset email template
to use the approved action handler. The app can then pass an approved
`ActionCodeSettings` URL from `FirebaseLoginAuthGateway.sendPasswordResetEmail`.
The hosted handler must validate the `oobCode` with Firebase
`verifyPasswordResetCode`, collect and confirm a new password, and submit it
with `confirmPasswordReset`. No production Firebase Console settings were
changed for this implementation.

## Explicit security boundaries

No six-digit email OTP is implemented because Firebase email verification and
password reset are action-link flows, not client-entered codes. No phone
password recovery is offered: a profile `phone` value is not proof of account
ownership and Firebase Phone Auth alone cannot authorize an arbitrary
email/password reset. No verification/recovery booleans, OTP secrets, provider
credentials, or plaintext passwords are written to Firestore.

## Acceptance matrix

| Requirement | Status | Evidence | External dependency |
| --- | --- | --- | --- |
| Email signup verification | Implemented but runtime-unverified | focused widget tests | Firebase Auth email templates/action links |
| Phone signup verification | Implemented but runtime-unverified | existing OTP tests | Firebase Phone Auth/SMS policy |
| UID-preserving phone link | Implemented and tested | existing gateway tests | Firebase native runtime |
| Pending account blocked in gate | Implemented and tested | AuthSessionGate test | none |
| Login after verified signup | Implemented and tested | verification screen tests | Firebase provider result |
| Email password reset | Safe Firebase alternative implemented | Login tests | Firebase hosted reset handler |
| Six-digit email OTP | Backend-dependent | not fabricated | approved trusted backend |
| Phone password recovery | Backend-dependent | intentionally unavailable | trusted account-bound recovery backend |
| App-restart pending signup resume | Blocked | no trusted persistent pending state | backend claims/rules or approved design |

## Tests and limitations

Focused signup verification, gate, OTP, signup, login, and reset tests passed:
29 tests. Full Flutter regression suite: 114 passed. No Android,
Web, Firebase email, or SMS runtime challenge was sent. Firebase development or
staging configuration, email action-link domains, Android SHA/SMS policy, and
Web app-verification configuration must be confirmed before release.

## Next steps

1. Configure and manually verify Firebase Auth email-action links per flavor.
2. Verify native phone linking in an authorized non-production Firebase project.
3. If restart-resumable pending verification or phone reset is required, approve
   a trusted backend design with expiry, rate limits, one-time tokens, and
   server-side account binding; do not add client-side flags.
