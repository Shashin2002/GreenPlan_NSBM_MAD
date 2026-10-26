# Phase 6 Phone OTP Implementation

## Scope

This implementation adds a testable Firebase Phone Auth gateway and a
Figma-inspired `VerifyOtpPage`. Phone verification remains optional: the
existing email/password signup, profile initialization, readiness gate, and
Dashboard routing are unchanged until Firebase Phone Auth is configured and a
product owner selects an entry point.

## Security architecture

`FirebasePhoneVerificationGateway` uses Android `verifyPhoneNumber` and links
the resulting `PhoneAuthCredential` with `currentUser.linkWithCredential`.
It never calls phone sign-in, so it cannot intentionally replace the existing
email/password session or create a second user. The gateway records the
authenticated UID for the transient request and rejects stale/account-switched
completion. OTP values, verification IDs, and phone numbers are not persisted
or logged. Firestore is not used to assert verification and no collection or
rule was changed.

Web is explicitly unavailable in this implementation because safe linking via
the installed FlutterFire Web API has not been verified. The UI reports that
truthfully rather than starting a standalone Web phone sign-in flow.

## Phone handling and UI

Supported Sri Lankan inputs `07XXXXXXXX`, `947XXXXXXXX`, and `+947XXXXXXXX`
normalize to E.164 `+947XXXXXXXX`. The page shows a masked destination, six
numeric OTP cells, disabled-until-complete Verify, a 30-second resend cooldown,
loading/error feedback, and cancel/disposal cleanup. A local cooldown is only a
UI safeguard; Firebase retains quota/abuse enforcement.

## Firebase Console prerequisites (unconfirmed)

Before exposing this optional screen in production, an authorized project
administrator must verify Phone provider enablement, Sri Lanka (+94) SMS-region
policy/quota, Android SHA fingerprints/package registration and Play
Integrity/reCAPTCHA prerequisites. For Web, verify authorized domains and the
supported reCAPTCHA/linking approach. No Console setting, billing, real SMS, or
test phone number was changed or used here.

## Tests and validation

Deterministic unit tests cover Sri Lankan E.164 normalization and malformed
format rejection. Focused static analysis found no errors, but reports existing
style informational diagnostics in the new compact UI. Live provider/emulator
verification remains pending.

## Status

**IMPLEMENTED — LIVE PROVIDER VERIFICATION PENDING.** Integrate a product-owned
optional entry point after Firebase Console prerequisites and Android verification
are approved; do not make OTP a compulsory signup gate by assumption.

## Phase 6.1 Profile integration

The authenticated Profile now exposes **Verify phone** when Firebase Auth has
no linked phone number and **Phone verified** only when `FirebaseAuth.currentUser.phoneNumber`
is present. It reads the existing `user_data/{uid}` contact phone solely as an
editable verification target; it never writes a client-asserted verification
boolean or changes `users`, `Farmers`, or `farmers`. Missing contact numbers
direct users to Edit Profile. The page invokes the same UID-scoped linking
gateway and retains the existing Web unavailable state.

The repository cannot verify Firebase Console Phone-provider, SMS-region, SHA,
or fictional-number configuration. Manual Android validation must use an
authorized fictional test number, record the UID before/after `linkWithCredential`,
and never use a production number without explicit authorization.
