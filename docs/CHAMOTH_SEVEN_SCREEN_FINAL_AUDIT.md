# Chamoth Seven-Screen Final Audit

## Scope and design evidence

Audited on `dev-chamoth` from baseline `000fd6f2df13bea6bb205bcb925120b73c53aca5`.
The review covers the seven agreed Chamoth surfaces: Splash/Welcome, Login,
Signup, OTP verification, authenticated Dashboard, Profile, and Edit Profile.
Visual comparison was performed against the supplied descriptive references;
exact pixel-level Figma parity was not verified because no authenticated Figma
frame/image was available in this workspace.

The shared entry design uses a pale-green canvas, forest-green headings/actions,
white rounded fields/cards, Poppins typography, SafeArea, and a constrained,
scrollable mobile form layout. This is consistent with the supplied hierarchy;
the pre-existing Dashboard and Profile remain more feature-dense than the
reference and were not rebuilt speculatively.

## Screen review

| Screen | Actual file | Functional result | Audit result |
| --- | --- | --- | --- |
| Splash/Welcome | `lib/splash/splash_screen.dart` | Branding, Get Started → Signup, Login → Login, and truthful unavailable Sinhala/Tamil labels | Working; responsive tests cover narrow/wide sizes. |
| Login | `lib/auth/login/login.dart` | Email/password sign-in, validation, masking, reset, remembered email, error/loading behavior | Fixed successful-login route-stack bug; now returns to AuthSessionGate root. |
| Signup | `lib/auth/signup/sign_up.dart` | Validates Sri Lankan phone/name/password/consent; writes canonical profile through service | Working with readiness/retry protection; no OTP is forced. |
| OTP verification | No implementation found | No Firebase Phone Auth or reachable OTP screen was found | Not implemented; correctly no fake verification is displayed. |
| Auth Dashboard | `lib/Home/Home.dart` | Profile greeting, `Farmers/{uid}` summary, retry/error/empty protections and supported feature routes | Working within verified data contract; no greenhouse-plan records are fabricated. |
| Profile | `lib/Home/Home.dart` (`_buildProfilePage`) | User/profile display, farm/settings/privacy links, guarded logout | Working; profile name uses canonical personal-profile stream with Auth fallback. |
| Edit Profile | `lib/features/personal_profile/edit_personal_profile_page.dart` | Prefill, read-only email, field validation, single-flight Firestore-authoritative save | Working; save failure remains on form with retryable error. |

## Confirmed correction

Login is pushed above the `AuthSessionGate` root from Splash. Previously a
successful Firebase sign-in could cause the root to render Home beneath the
still-visible Login route. Login now unwinds to the root after successful
sign-in, allowing the auth stream to own the destination. The new widget test
proves the pushed page is removed.

## Navigation matrix

| From | Action | Result |
| --- | --- | --- |
| Splash | Get Started | Canonical Signup page |
| Splash | Log In | Canonical Login page |
| Login | Successful sign-in | Returns to AuthSessionGate root; auth stream selects Home |
| Signup | Successful profile initialization | Returns to AuthSessionGate root; readiness gate controls Home entry |
| Dashboard | Profile tab | In-place Profile tab |
| Profile | Settings | Existing `SettingsPage` |
| Settings | Edit Profile | `EditPersonalProfilePage` |
| Profile/Settings | Logout | Sign-out then removes pushed protected routes to root |
| Dashboard | Designer/Calendar/AI Bot/greenhouse details | Not linked: no verified compatible destination on this branch |

## Firestore/authentication boundaries

The application intentionally retains four case-sensitive contracts:
`user_data/{uid}` (canonical personal profile), `users/{uid}` (separate domain
auth repository), `Farmers/{uid}` (Dashboard summary), and `farmers/{uid}`
(farm questionnaire). No migration, synthetic data, or rules deployment was
performed. The registration-readiness controller protects only a current
canonical signup; it deliberately does not block legacy authenticated accounts
after process restart.

## Tests and validation

Focused Login tests: 11 passed, including successful-auth root return. The full
suite completed after this correction: 96 passed, 0 failed, 0 skipped. Fresh
analyzer/build validation remains required before release; Web compilation is a
known local blocker at `Compiling lib/main.dart for the Web…`.

## Dependencies and limitations

- OTP is not implemented/configured. Do not add fake verification.
- Designer, crop recommendation, notifications, greenhouse portfolio/details,
  calendar, AI Bot, and financial analytics are owned by other developers and
  are not verified routes in this branch.
- Sinhala/Tamil are accurately presented as unavailable; app localization files
  currently support English plus legacy `am`/`om` locales, not verified Sri
  Lankan translations.
- No live Firebase Auth/Firestore account, security-rule emulator, Android
  device, or pixel-level Figma frame was used.

## Acceptance conclusion

The Chamoth screens are suitable for team review after full regression/build
validation. They are **READY WITH LIMITATIONS**, chiefly Web compilation,
complete analyzer capture, unavailable OTP/localization, and cross-team route
contracts.
