# Phase 5B.1 Profile QA Report

## Scope and results

The personal profile flow remains limited to `user_data/{authenticated uid}`.
No writes target `users`, `Farmers`, or `farmers`. A `PersonalProfileGateway`
now permits deterministic UI tests without Firebase.

## Coverage

| Area | Result |
|---|---|
| Model parsing, malformed/optional values | 2 unit tests passed |
| Edit page prefill and successful save dispatch | widget test passed |
| Missing-profile legacy read-only state | widget test passed |
| Auth/Firestore consistency | Firestore is canonical; Auth display-name sync is best-effort after Firestore succeeds |

The editor validates required names and phone syntax, keeps email read-only,
prevents concurrent saves, preserves form state on a repository failure, and
does not create a missing document. Firestore rules remain owner-only for
`user_data/{uid}`; the repository derives uid from Firebase Auth rather than
the UI.

## Limitations

No live Firebase account, emulator, fresh APK, or fresh Web build was used in
this QA pass. Full fake Firestore permission/offline/account-switch stream
coverage requires an emulator or a lower-level Firestore gateway; it remains
follow-up work. Missing `user_data` is intentionally non-blocking for legacy
accounts because collection migration is not agreed.

## Readiness

Ready with limitations for Phase 5B.2: unit/widget behavior is deterministic,
but live integration and build validation remain required release gates.
