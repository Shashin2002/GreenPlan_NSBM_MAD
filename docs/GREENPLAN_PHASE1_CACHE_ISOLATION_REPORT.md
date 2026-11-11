# GreenPlan Phase 1: private cache isolation

Date: 2026-11-08. Branch: `feature/shashin-foundation-clean`.

Scope: farm-profile and disease-history local storage, visible state and directly related authentication/retry/clear behavior. Firebase, Hive and SharedPreferences remain in use. No screen redesign, dependency change, commit or push.

## Findings and root causes

Reviewed `GREENPLAN_FULL_FEATURE_AUDIT.md`, `GREENPLAN_MISSING_FEATURES.md`, `GREENPLAN_IMPLEMENTATION_ROADMAP.md` and `GREENPLAN_TEST_VERIFICATION_REPORT.md`. This addresses P0-01, F102 and F072. F101 account-deletion completeness remains outside this phase except for scoped removal of these two caches.

1. **Farm profile:** `OfflineStorage` used the shared Hive key `farm_profile/current`. The profile form and crop recommendation read it without validating `userId`. A cloud failure/offline restart retained another account's prefill. Logout did not invalidate that stored value or an already-running profile request.
2. **Disease history:** `ImageAnalyzer` loaded/saved one SharedPreferences key, `detection_history`, without any owner metadata. Its image, analysis text, history list and separately pushed detail/result sheet survived independently of authentication changes. A pending picker/AI/preferences operation could complete under a different session.
3. **Profile retries:** connectivity replay trusted the queued payload without requiring the active UID to match. Full-suite regression testing also exposed an existing timing bug: enqueue generated its key and `createdAt` with separate clock reads, while replay reconstructed the key from `createdAt`, leaving successfully uploaded entries queued.
4. **Lifecycle:** Firebase `authStateChanges()` already feeds the app's authentication gate through `stream_provider.dart`. Gate navigation alone did not invalidate these feature states, pushed overlays or local records. The fix subscribes to the same Firebase lifecycle without changing registration, login, verification policy or Firebase configuration.

The root causes were reported in the working conversation before implementation.

## Isolation mechanism

- `PrivateCacheSession` captures Firebase's current UID and tracks an authentication generation. A lease requires the same session instance, UID and generation, and checks the provider's current UID too. Null authentication fails closed. A -> B -> A invalidates the original A lease.
- Farm profiles use `profile.v2.<URI-encoded UID>` in the existing Hive box. Reads and writes validate the payload's `userId`; cloud access uses the captured UID. Repository operations check their lease around asynchronous work. Offline fallback follows exactly the same ownership checks.
- Disease history uses `detection_history.v2.<URI-encoded UID>` with a version-2 envelope containing `ownerUid` and entries. Reads validate both the key's session owner and the envelope. Preferences operations check the lease before and after awaits. History remains limited to 20 records.
- Private page state is recreated on every UID/generation change. Logout disposes controllers, image/result/history state and subscriptions. Private sheets hide and remove their own routes after invalidation. Pending picker, profile, preferences and AI completions cannot publish state, callbacks or foreign-account cache writes.
- Crop recommendation refreshes its profile-derived display on authentication changes. Profile retries require an active matching owner and remove the actual Hive queue key after success, including legacy entries whose timestamps differ from their keys. A foreign owner's queued profile is retained for that owner.
- Auxiliary Hive disease-result helpers enforce explicit ownership. Privacy actions clear only the captured owner's profile/disease caches and abort stale private-cache operations.

An already-issued network/storage operation cannot be cancelled retroactively. Its destination remains the captured owner's key/document; stale completion cannot become the newly signed-in user's visible state.

## Migration and retention

- A legacy `farm_profile/current` is readable only when its explicit `userId` matches the authenticated UID. Repository loading copies it to that owner's scoped key only if no scoped profile exists. The legacy original remains intact.
- Unknown-owner or foreign-owner legacy profiles are not adopted. Foreign payloads under a scoped key are rejected.
- Legacy `detection_history` has no trustworthy owner. It is left untouched and never displayed or migrated into any account. It cannot safely be assigned to whichever user signs in next.
- Logout invalidates active state while preserving valid owner-scoped disk records so the same authenticated owner can reopen them. No blanket local wipe or reassignment occurs.

## Files changed in this phase

New implementation:

- `lib/core/services/private_cache_session.dart`
- `lib/core/widgets/private_cache_boundary.dart`
- `lib/features/farm_profile/farm_profile_repository.dart`
- `lib/features/ai_doctor/disease_history_repository.dart`

Existing implementation modified:

- `lib/core/services/offline_storage.dart`
- `lib/core/services/connectivity_service.dart`
- `lib/features/farm_profile/farm_profile_page.dart`
- `lib/Disease_page/disease_detection.dart`
- `lib/features/crop_recommendation/crop_recommendation_page.dart`
- `lib/features/privacy/privacy_page.dart`

Tests:

- New `test/core/services/private_cache_test_support.dart`
- New `test/core/services/private_cache_isolation_test.dart`
- New `test/features/cache_isolation/private_cache_pages_test.dart`
- Updated `test/features/disease_detection/disease_detection_page_test.dart`

This report is the only additional documentation file.

## Regression coverage and validation

There are 19 new regressions: 14 storage/session tests and five widget tests. Fake Firestore, an injectable authentication stream/current-UID provider and mocked preferences exercise A create/read, logout, B exclusion, A recovery, offline fallback, profile queue ownership/replay, real Hive close/reopen, a fresh preferences/session instance, safe legacy migration/quarantine, corrupted/foreign records, null authentication, delayed auth notifications, A -> B -> A stale requests, pending picker/AI completions, visible form reset, overlay dismissal and owner-only deletion preserving unrelated weather data.

Storage tests use unique temporary on-disk Hive fixtures. Widget tests use Hive's memory backend to avoid real disk I/O under the widget fake clock. Existing upload/error and authentication-gate tests remain enabled. An initial disk-backed widget fixture stalled and was corrected, not skipped. The first full run exposed the queue-key bug above; its regression now explicitly uses a legacy mismatched key.

- `flutter pub get`: passed; no dependency versions intentionally changed.
- Focused `flutter analyze --no-pub` across changed implementation/tests: **no issues found**.
- Focused cache, disease-page and authentication tests: **28 passed**, no skips.
- Final full `flutter test --no-pub`: **324 passed, 1 pre-existing skip, 0 failures** (99 seconds). The existing live disease API test requires `RUN_LIVE_DISEASE_TEST`; it was not enabled. No new regression test was skipped.
- `git diff --check`: **passed**, including the final implementation and documentation.
- Detailed command output is retained in ignored `.dart_tool/phase1_*.txt` logs, including the initial full-suite failure.

## Issue status and limits

| Issue | Status | Evidence |
| --- | --- | --- |
| F102 farm-profile cross-account/offline/restart access | FIXED | Owner-scoped storage, repository/session checks and passing focused storage/widget regressions |
| F072 disease-history cross-account access | FIXED | UID envelope, legacy quarantine, pending-operation and visible-history regressions |
| Stale private feature state after logout/switch | FIXED | Generation-bound forms/overlays and delayed profile/picker/AI/preferences tests |
| Farm-profile queue replay under another account | FIXED | Active-owner check and legacy exact-key replay regression |
| Chrome account switching with real Firebase sessions | UNVERIFIED | Chrome detected, but no interactive two-account runtime verification performed in this phase |
| Android account switching | UNVERIFIED | No Android device connected |
| F101 complete account deletion and broader app security | PARTIAL | Only profile/history removal was scoped; broader deletion and other caches are outside this phase |

No claim is made that deployed Firebase rules, live authentication/picker behavior, or all application caches are verified. Local stores are not encrypted against direct filesystem access. The existing account-deletion flow still globally clears unrelated farm-record/sync-queue stores and has incomplete cloud deletion; those pre-existing findings need a separate scoped task. This phase introduces no new global wipe.

## Git preservation

The branch is unchanged. The phase-start snapshot contained 155 grouped porcelain entries. All baseline status entries remain present. A byte comparison normalized only for line endings against the phase-start Dart snapshot identified exactly the seven intended existing Dart files; no unrelated Dart file was changed by this phase. Seven new implementation/test files and this report were added. Final Git status contains **163 grouped entries: 113 tracked changes and 50 untracked entries** (directory grouping applies). No reset, stash deletion, cleanup, commit or push was performed.
