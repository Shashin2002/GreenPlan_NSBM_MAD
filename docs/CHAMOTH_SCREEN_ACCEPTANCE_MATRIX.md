# Chamoth Screen Acceptance Matrix

Legend: Working = implemented and locally tested/inspected; Blocked = requires
another team or service; N/A = intentionally absent rather than misleading.

| Screen | UI/navigation | Function/validation | States/accessibility/layout | Evidence | Remaining blocker |
| --- | --- | --- | --- | --- | --- |
| Splash | Working | Get Started and Login working | SafeArea, scrolling, semantic unavailable languages, responsive | Splash widget tests | Sinhala/Tamil translation unavailable |
| Login | Working | Firebase email/password gateway, validation/reset/remembered email | Loading, errors, password semantics, narrow layout | 11 focused tests | Live Firebase untested |
| Signup | Working | Validation, consent, registration and retry | Loading/errors/scrolling/password controls | Existing signup/auth-gate tests | Live Firebase untested |
| OTP | Partial | Android Firebase credential-linking gateway and OTP UI; Web safely unavailable | Masked number, six numeric cells, resend cooldown, immediate provider errors, no fake success | 5 focused OTP tests; Phase 8 regression | Firebase Phone provider, SMS region, Android verification and live test pending |
| Dashboard | Working for verified routes | `Farmers/{uid}` parsing/retry/account guard | Loading/empty/error and action semantics | Dashboard summary/auth tests and code audit | Greenhouse portfolio/designer contracts absent |
| Profile | Working | Profile stream/Auth fallback, settings/logout links, optional Verify phone entry | Scrollable, logout clears history; profile read is guarded against account changes/errors | Auth/profile tests, Phase 8 code audit | Exact Figma card/stat parity unverified |
| Edit Profile | Working | Field-level canonical profile update, validation | Read-only email, loading/error, scrollable form | Personal-profile tests | Live Firestore permission/offline test requires emulator |
