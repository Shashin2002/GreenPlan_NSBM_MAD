# GreenPlan implementation roadmap

Audit date: 2026-11-08 (Asia/Colombo). Baseline: current working tree on feature/shashin-foundation-clean. This document plans future work only. No feature changes were made during the audit.

## Delivery rules and retained foundations

Preserve the current user's uncommitted work. Establish a reviewed baseline before implementation; do not reset, stash-drop, merge, commit or push as part of this audit.

Keep the five-destination Home shell, tested auth widgets/gate behavior, Designer creation/list/repository merge logic, pure fertilizer calculations, calendar projection/transactional completion, AI stale-response guards, notification read state and finance local validation/PDF generator. Extend these components rather than replacing working modules with new previews.

Complexity Small/Medium/Large denotes relative effort and integration scope. Dates cannot be estimated reliably without agreed staffing, deployment access and migration constraints. Several issue IDs share a dependency; implement one canonical fix rather than separate copies.

A feature is accepted only when its intended UI action, repository result, ownership, error behavior and reload semantics meet its acceptance criteria. Mock tests remain valuable but do not replace live/emulator/device acceptance.

## Phase 1 — Critical issues and navigation

1. **P0-01: account-scoped caches** (Medium). Migrate farm_profile/current and detection_history into owner-scoped storage; never display unowned legacy data to a new account. Clear in-memory state at logout and reject stale asynchronous results.
2. Protect data while deleting accounts (P1-08, Large). Inventory cloud descendants and local stores; stop whole-account-agnostic box clears from erasing another account's pending local plans. Design a retryable account deletion operation.
3. **P1-01: enforce verification after restore and profile retry** (Medium). Define email-or-phone verification semantics and check trusted provider state on every new session/root restore.
4. Repair existing shortcuts (P2-01, Small): connect New Plan to existing openCreateFlow, route Growth Calendar to existing calendar where appropriate, connect AI language selection, fix crop-detail back callback, and label the irrigation tool accurately. Preserve exactly Home/Designer/AI Bot/Calendar/Analytics.
5. Make Designer save outcomes explicit (P1-09, Small). Failure stays in the editor; local-only success clearly shows pending cloud synchronization.

Dependencies: none for cache/nav work; authentication policy must be agreed before verification tests.

Exit gate:
- Account A writes data, logs out, B opens the same device offline: no A profile/history/plans are visible or reused.
- Interrupted registration/restart/profile retry cannot open protected Home without the chosen verification policy.
- Account deletion acceptance fixture preserves other accounts' local data.
- Enabled shortcuts reach existing screens, no-op controls are removed/fixed, and failed saves never imply success.
- Existing 305-test baseline remains green; add focused regression tests for these newly fixed failure paths.

## Phase 2 — Authentication and data persistence

1. Define the canonical profile and farming data contract (Large): user identity, planId, cycleId, cropId, taskId, harvestId, buyerId and saleId. Resolve users/user_data and Farmers/farmers responsibilities without deleting legacy data blindly.
2. Add explicit repository ownership to multi-step operations and active-account route handling (P1-17, Medium). Validate expected UID at operation start/commit and reject stale results.
3. Test Firebase registration/login/reset/email and phone verification against controlled accounts or emulators (Medium). Verify session persistence, logout of pushed protected routes, password-reset link redemption, partial Auth/profile setup and retries.
4. Introduce owner-scoped, idempotent offline queue processing and clear pending-sync/error state (P1-15, Large). Align disease-result path/rules if that feature is retained. Add schema migration/versioning.
5. Complete deletion/backup/restore lifecycle (P1-08, Large). Use a server-side authenticated job for recursive cloud/image cleanup, and remove only target-owner local data.
6. Add Google Sign-In (Medium); add Apple only after deciding/configuring supported Apple platforms (Large). Keep the current Android/Web platform guard until configuration exists.

Exit gate:
- Rules emulator tests prove A/B ownership denial and schema validation for each written collection/path.
- Cold start, network loss, permission denial, account switch mid-save and retry preserve ownership and data.
- Profile creation cannot leave an unrecoverable login state; duplicate requests remain idempotent.
- Deletion and restore are verified in disposable fixtures without touching real farm data.

## Phase 3 — Designer and crop management

1. Fix physical layout feasibility and usable-area calculations (P1-05, Medium). Specify aisle/edge/tier assumptions; distinguish configured count from feasible capacity.
2. Retain measured setup/location/design and BOM formula tests. Add dimensions-to-material recalculation with tracked manual overrides (P1-10, Medium).
3. Add explicit drafts and owner-scoped plan deletion with offline tombstones (Large). Avoid resurrecting deleted plans from caches.
4. Add crop-stage observations and stable cycle identities (Large). Keep activeCrop/cropHistory UI while linking every new activity to the correct cycle.
5. Connect saved plans to harvest/calendar/finance adapters (P1-03, Large). Consolidate legacy plot records using a migration map.
6. Add real unit-price cost estimation with dates/currency/source, and reviewed templates (Medium each). Do not use fixed legacy BOM prices as live costs.
7. Resolve alternate Designer/BOM after references/data migration are reviewed (Medium). No deletion of existing files is authorized by this audit.

Exit gate:
- Small/large/edge-space layouts have feasible capacity; impossible layouts are rejected.
- Create → design → optional BOM → save → My Plans → reopen → edit → reload → delete works for the same owner on Chrome/Android.
- Drafts survive restart without pretending to be completed plans.
- A crop replacement archives the prior cycle and preserves its linked tasks/harvests.
- Existing 288-position/BOM arithmetic remains valid under explicitly accepted assumptions.

## Phase 4 — Farming Calendar and tasks

1. Unify creation into existing persisted task/schedule models (Large). Home Create Task currently takes an AI crop-planning route; define a direct manual activity path and a reliable calendar subject.
2. Add main-calendar edit/delete using existing reminder persistence where applicable (Medium), with clear source-feature editing for derived planting/harvest windows.
3. Keep existing month/date/filter/projection and transactional completion implementation. Make Home summaries refresh after updates and consistently count the intended crop/task sources (Medium).
4. Verify save/complete/reopen/reload and account switching using real repository fixtures (Medium).
5. Complete reminder lifecycle (P1-12, Medium): timezone, permissions, app-killed/reboot delivery, completion cancellation, reschedule on reopen and logout cancellation. Decide browser delivery separately.

Exit gate:
- Home create → Calendar view → complete → reload retains the correct owner/status.
- Edit/delete cannot mutate generated source events inconsistently.
- Calendar filters and category navigation have explicit, tested behavior.
- Native notification delivery is demonstrated on a device; web clearly states any unsupported background behavior.

## Phase 5 — Fertilizer and Harvest

1. Inject persistent fertilizer recipes into all production calculator callers (P1-04, Medium). Use existing arithmetic and checklist.
2. Build multiple stage-linked feedings, greenhouse count prefill and recipe/feeding save/reopen/edit/delete (Large), projecting due feedings into the existing calendar.
3. Add watering records/irrigation schedules and optional inventory consumption (Large), with unit conversions and stock validation.
4. Fix harvest photo Storage path/rules and validate file limits (P1-02, Small).
5. Link crop/plot selection to canonical Designer plan/cycle records (P1-03, Large), retaining quality/crates/notes/photos and multiple harvests per cycle.
6. Verify cloud harvest/legacy mirror/edit/delete and linked-sales invariants (Medium). Decide which compatibility mirrors remain canonical.
7. Add forecast unit fixtures and stored prediction snapshots for prospective comparisons (Medium). Label confidence as heuristic until calibrated.

Exit gate:
- Select greenhouse → calculate → schedule multiple feedings → save → reopen → edit/delete survives restart and enforces owner.
- Calculator tests retain 72 L/144 g and partial-tank results; dose suitability is reviewed separately.
- Calendar → harvest → select actual saved plan/cycle → save → history → reopen works with/without a photo.
- Editing/deleting harvests updates linked ledger/inventory consistently; duplicate retry creates no extra harvest.

## Phase 6 — Finance, AI and Analytics

1. Choose and implement canonical financial persistence/reconciliation (P1-06, Large). Eliminate cloud/local split brain with stable IDs, outbox or transaction-backed writes and fresh-device hydration.
2. Enforce overselling/concurrent edits atomically (P1-07, Medium). Preserve existing local sale guards and draft handling.
3. Verify actual profit against a fixture ledger (Medium): sale revenue, paid cash, outstanding receivables, recorded costs, net ledger profit and projected plan profit are distinct. Confirm date boundaries and crop/cycle allocation.
4. Add finance backup/restore and historical analytics from the canonical source (Large), keeping working charts/date filters/PDF generator and adding report-delivery acceptance.
5. Harden AI API delivery/configuration and evaluate live models/error paths (P1-13, Large). Retain current mock HTTP/MIME/retry/stale-account guards.
6. Evaluate English/Sinhala/Tamil advice for uncertainty, misleading diagnosis, agronomic relevance and privacy (Medium). Maintain advisory language and no laboratory-confirmation claims.
7. Correct recommendation fallback/source/size/season copy or implement those actual inputs (P2-04, Medium). Keep market demo labels until a real feed is integrated.

Exit gate:
- Record harvest → sale → costs → Analytics → reload on another device produces the same ledger and profit.
- Cloud success/local failure/retry and concurrent sale fixtures remain consistent.
- Export totals equal onscreen totals for the same filters.
- AI image upload → assessment and ordinary chat run on Chrome/Android with safe failure/error handling and accurate language selection.
- Test output is not presented as agricultural confirmation.

## Phase 7 — Localization, UI consistency and final testing

1. Consolidate localization ownership and translate production literals to en/si/ta (P2-03, Large); review terminology with native speakers.
2. Connect the approved three-screen onboarding sequence and consistent language selection (P2-02, Medium), preserving skip/returning-user behavior.
3. Identify approved Figma frames, especially Farming Calendar; compare real screenshots at mobile/desktop widths (Medium). Retain responsive widget coverage and add reviewed goldens where useful.
4. Fix analyzer warnings and meaningful async-context issues; align CI's actual severity flags with its comment/policy (P2-05, Medium). Avoid broad cosmetic rewrites while fixing behavior.
5. Complete Android production signing/identity/permissions and operational monitoring (P1-16, Medium); verify Chrome release bundle and Android production flavor.
6. Run the seven user journeys on controlled data with restart/offline/denial/account-switch cases; validate final rules, deletion, backup and release rollback (Large).

Final acceptance:
- flutter pub get, intended analyzer policy, full tests and release builds pass.
- All enabled actions have a verified destination/action and failure feedback.
- No P0/P1 finding remains open without an explicit product decision and bounded release scope.
- No unowned cached personal data, orphaned account deletion or inconsistent ledgers.
- Native reminders and required platform sign-in methods work on supported platforms.
- Visual parity/localization/accessibility are reviewed against approved frames.
- Recalculate weighted completion only after acceptance evidence exists. Do not substitute Dart-file counts, screen renders or guessed partial credit.

## Recommended next task

Implement account-scoped farm-profile/disease-history caching and account-switch regression coverage (P0-01). Reuse the existing account-scoping pattern in FinanceStore and GreenhousePlanLocalStore. This removes the most immediate privacy blocker before expanding features.

Before implementing, review the current uncommitted branch with the owner and establish which changes form the baseline; the audit itself has neither committed nor rearranged that work.
