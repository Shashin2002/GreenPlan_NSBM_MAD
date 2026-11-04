# Fertilizer Schedule resumed audit

Audit date: 2026-11-04. Branch: `dev-sudeesha`.

Current UI and deletion amendment: see `FERTILIZER_SCHEDULE_UI_UX.md`. The later explicit user request permits confirmed owner deletion in every status and supersedes historical no-delete statements and older verification counts below.

## Follow-up: production Designer integration

The first resumed audit incorrectly assumed the legacy crop planner was the production Designer. The observed disabled workflow exposed that integration gap.

Root causes:

1. The bottom Designer tab in `lib/Home/Home.dart` opens `GreenhouseDesignerModule`. Its `GreenhousePlanRepository.savePlan` transaction updates `Farmers/{authenticated uid}.greenhousePlans[]`, preserving other parent fields. Plans have a UUID `id`, `ownerUid`, name, dimensions/budget, layout/location, ISO created/updated dates and optional `activeCrop` with name, ISO `plantedAt`, durationDays and optional endedAt. Crop cycles have no independent ID. Device-only pending plans are stored separately in the UID-scoped Hive cache.
2. Schedule previously read only `Farmers/{uid}.crops[]`. That is the older `AgriculturePage → CropSuggestionPage → CropPlantingScreen` flow; `CropPlantingScreen` writes generated crop document IDs, name, weeks, progress and ISO createdAt using arrayUnion. It is not the current Designer schema.
3. Schedule's Open Designer opened `AgriculturePage`, and returning did not refresh the one-shot eligible-crop future. The previous decoder also filtered malformed legacy records into an empty list.

Small compatible correction: retain legacy entries and add explicit Designer crop-cycle references using optional immutable cropSource, the existing greenhouse UUID and saved planting timestamp. Load only cloud-confirmed parent data. Re-resolve the chosen source's array index transactionally. Reject wrong owners, malformed schemas, replaced/ended/missing cycles and duplicate identifiers. Do not duplicate Designer records into crops or silently migrate data. The contract document describes the source discriminator and local rules extension.

Open Designer now opens the same production module with the captured UID and an explicit Return to Schedule control. Return reloads eligible crops; loading, permission-denied, network and invalid-format states are separate from genuine absence of cloud-saved active crops. First-use text explains active-crop/cloud-sync requirements. Add feeding stays disabled without an eligible crop. Existing history remains visible.

Actual follow-up verification:

- **284 full Flutter tests passed** (`.dart_tool/designer-schedule-full-final.log`). The real Designer widget flow now begins in Schedule, creates a plan, selects Tomato, saves via the actual Designer repository to isolated fake Firestore, returns, selects the refreshed crop and saves a feeding through the actual schedule adapter. It also verifies greenhouse reordering, replaced cycle rejection, wrong owner rejection, inactive/absent crops and no duplicated legacy crops field. This is an integration regression with Firebase fixtures, not a live write.
- Focused first-use/read-failure run: **14 passed** (`.dart_tool/designer-schedule-flow-final.log`). Tests distinguish pending load, permission/network/format failures and empty state. Repository regression checks reject malformed arrays rather than reporting them as empty.
- **18 isolated emulator checks passed**, including new Designer source ownership, reference matching, source immutability, invalid/ended/replaced cycles, reordering and terminal protection (`.dart_tool/designer-schedule-rules-final.log`). Runner shutdown stalled again after the complete test summary; the exact localhost:8186 demo Java process was identified and stopped. An attempted cleanup flag change did not resolve it and was reverted. This is not a clean automatic runner shutdown.
- Focused Dart analysis: **No issues found** (`.dart_tool/designer-schedule-analysis-clean.log`). Changed Dart files formatted. Existing unrelated work remains preserved.
- Updated production entry point launched in Edge: **http://127.0.0.1:7358**, confirmed by HTTP 200, Edge command line and app startup/storage/connectivity logs (`.dart_tool/designer-schedule-edge.log`). Debug execution of `lib/main.dart`; no live data was seeded or migrated.

Still pending: live Firebase rule deployment/review and authenticated live workflow verification. The old crops-only rules cannot accept the new Designer references; local emulator success does not change deployed permissions. No rules were deployed, and no live create/edit/complete/cancel success is claimed. Automatic review rejected sending a quit command to the earlier terminal because its current process was unconfirmed; it was left alone and the new app uses port 7358.

The sections below retain the earlier checkpoint and verification history; the follow-up above supersedes the original Designer-source assumption and older test counts.

## Recovered checkpoint

HEAD `737c1d4` (Preserve worktree changes after merging dev into dev-sudeesha) contains the model, UID-bound Firestore adapter, schedule page, Home/crop routes, rules and schedule tests. The proposal document incorrectly still described these as unimplemented. The exact interrupted command cannot be reconstructed from Git; implementation was already present and verification/documentation remained unfinished or unreliable.

The only initial tracked modification was `android/gradle.properties` adding `kotlin.incremental=false`. No initial untracked files were reported. That change, calculator, mixing checklist and Saved Recipes are preserved. No reset, pull, merge, commit, push, deployment or live Firebase data mutation was performed.

## Contract audit

- Adapter writes only `Farmers/{ownerUid}/fertilizer_entries/{entryId}`, uses the existing product enum and four calculator inputs, and stores all contract fields. Calculated quantities are recomputed rather than stored.
- Creation requires scheduled status. Updates require the original immutable cropId and a scheduled source. UI exposes edit, completion and cancellation with explicit confirmations; terminal entries expose no mutation or deletion actions. Rules independently reject terminal edits/deletes and dose changes during terminal transitions.
- Each transaction rereads the parent crops array and resolves the original array index by crop ID. Missing crops fail safely; rules validate the parent index/ID reference and authenticated ownership.
- Reads query only the captured owner's collection, sort locally and filter locally by crop. Auth guards invalidate the view on account changes. Metadata distinguishes cache/pending state; writes await the transaction result.
- Date selection uses device local calendar/time, confirms the UTC instant and offset, and stores UTC. Display uses device local time and shows the captured offset. Notes are limited to 2000 characters. No notification/calendar engine was added.
- Resumed fixes keep historical entries visible when every crop is removed (creation and mutations remain disabled), and preserve the original captured offset when editing without selecting a new date/time. Regression assertions cover both.

## Account deletion gap

`lib/features/privacy/privacy_page.dart` deletes lowercase `farmers/{uid}` and `user_data/{uid}`, then Auth; it misses uppercase `Farmers/{uid}`. A separate auth repository deletion path deletes uppercase `Farmers/{uid}` and `users/{uid}`, but neither path recursively deletes subcollections. Schedule entries and Saved Recipes can therefore remain. Deleting a Firestore parent does not erase nested documents. Complete account erasure is not implemented or claimed; cleanup requires a separately reviewed change.

## Verification

- Dart formatting completed for schedule files and changed tests; `git diff --check` passed.
- Focused Flutter run: **52 passed** (`flutter test test/features/growing_operations test/Home/home_feature_sections_test.dart`). Covers domain validation, create/edit/complete/cancel, ownership, account switching, calculator handoff, pending writes, retry, narrow layout and keyboard interaction, plus calculator/checklist/Saved Recipes regression coverage. Final log: `.dart_tool/schedule-focused-final.log`.
- Full Flutter suite: **279 passed** (`flutter test --reporter compact`). Final log: `.dart_tool/schedule-full-final.log`. The initial run failed three schedule test assumptions about lazy widget construction and one stale Home disabled-card count; these test issues were corrected and the full suite rerun successfully.
- Focused analysis of schedule domain, adapter, UI and tests plus Home navigation tests: **No issues found**. Log: `.dart_tool/schedule-analysis-focused-final.log`.
- Repository-wide `flutter analyze --no-pub`: **380 findings** on the initial run, including existing unrelated warnings/information and schedule test/style information subsequently corrected. This is not a clean repository-wide analysis result. Log: `.dart_tool/schedule-analysis.log`.
- Isolated Firestore emulator on localhost:8186, project `demo-greenplan-recipes`: **17 passed, 0 failed** across recipes and schedule rules. Exercises owner/anonymous/other-user reads and writes, schema validation, crop reference ownership, stale indices and removed crops, terminal protection/deletion denial, disconnected transaction failure, and independent client process restart persistence. Fixtures use no live Firebase data. This verifies rules and SDK behavior in the emulator; it does not prove Flutter browser restart/offline persistence.
- The emulator tests completed, but the PowerShell runner stalled during Java shutdown. After confirming port 8186 and the exact demo emulator command line, its owned Java process was stopped; the runner then exited 0. No stalled command was counted as an ordinary clean shutdown. Initial sandboxed Flutter commands also produced no output and were stopped; permitted execution with SDK cache access completed the checks above.
- Production entry point `lib/main.dart` launched in Edge with `flutter run -d edge -t lib/main.dart --web-hostname 127.0.0.1 --web-port 7357`. Actual app URL: **http://127.0.0.1:7357** (HTTP 200 and Edge launch arguments confirmed). Logs confirm main-method startup, Hive storage initialization and connectivity. This is a debug browser run of the production entry point, not a release build or a manual authenticated schedule acceptance test. Log: `.dart_tool/schedule-edge.log`.

## Pending checks

Live deployed Firebase rules and authenticated production schedule workflows remain unverified. Rules were not deployed. Manual checks still include actual authenticated create/edit/complete/cancel in Edge, account switching with live Auth, real device timezone/DST behavior and browser restart/offline behavior. No claim is made that deployed rules already permit schedules. No Firebase rules deployment is authorized by this audit.
