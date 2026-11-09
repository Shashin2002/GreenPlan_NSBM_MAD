# Fertilizer Schedule UI and owner deletion

Branch: `dev-sudeesha`. No commit, push, rules deployment or automatic live-record deletion is part of this change. Existing local changes, Designer integration, authentication, calculator and checklist are preserved.

## Changes

- `lib/features/growing_operations/presentation/fertilizer_schedule_page.dart`: centered list (maximum 1000 px) and form (760 px), soft backgrounds, rounded white panels, local status filters, compact Refresh with loading feedback, grouped form sections, responsive quantity fields, persistent labels/units, Save/Cancel actions, inline validation/errors and preserved values after failure. All form fields remain mounted while scrolling so validation includes offscreen fields. No sample quantities or dose recommendations are added.
- `lib/features/growing_operations/presentation/fertilizer_schedule_widgets.dart`: reusable panels, text/color status labels, readable number formatting, collapsed batch/time details. The default batch view shows totals/counts, identical full fills and a final partial fill only for multi-fill calculations. Single fills show totals once. Full breakdown uses a bounded scrolling builder. Feeding actions remain outside it. Timezone details are collapsed; UTC conversion and the captured offset on notes-only edits remain unchanged.
- `domain/fertilizer_schedule_repository.dart` and `data/firestore_fertilizer_schedule_repository.dart`: explicit delete method bound to the captured UID. Transactional deletion fails offline rather than queuing apparent success; it does not require the referenced crop to remain available. Guards run before/during/after the operation. No parent, recipe, inventory or other schedule record is deleted.
- `firestore.rules`: only schedule deletion changes from deny-all to owner-only; create/update restrictions and other rules are preserved. This permission explicitly supersedes the original no-delete contract. Rules remain local and undeployed.
- Regression tests in `fertilizer_schedule_widgets_test.dart`, `fertilizer_schedule_page_test.dart`, `firestore_fertilizer_schedule_repository_test.dart` and `test/firestore_rules/schedules.test.cjs` cover batch presentation, filters, responsive/accessibility behavior, existing actions and deletion.

Deletion confirmation identifies crop/product/local date, explains permanence and offers Cancel/Delete. Per-entry controls prevent duplicate actions. A retained view keeps the entry visible through pending snapshot removal or a stream error until acknowledgement. Failure restores controls with an inline error and explicit retry; account changes dismiss dialogs, hide old data and ignore late UI results. Terminal entries remain non-editable but can be deleted. Deleting an individual feeding does not resolve the separate recursive account-erasure gap documented in the earlier audit.

The 8489 plants / 525 ml / 2 g/L / 85 L fixture displays 4,456.725 L, 8,913.45 g, 53 batches and 52 additional refills, with 52 full fills of 85 L / 170 g and a final fill of 36.725 L / 73.45 g. Domain calculations are unchanged.

## Verification and review limits

- **297 full Flutter tests passed** in the final run, after the notes accessibility adjustment (`.dart_tool/schedule-ux-full-complete.log`). This includes the Designer-to-Schedule integration and the calculator/checklist/Saved Recipes regressions.
- **66 focused tests passed** before the final stream-error retention regression was added (`.dart_tool/schedule-ux-focused-verified.log`); the final full run also includes that additional regression.
- Focused feature/test analysis: **No issues found** (`.dart_tool/schedule-ux-analysis-final-clean.log`). Subsequent edits only make full-note access unconditional and format it. All changed Dart files are formatted; `git diff --check` passes.
- Repository-wide analysis: **360 existing diagnostics outside the changed feature** (`.dart_tool/schedule-ux-analysis-repository.log`). It is not a clean repository-wide analysis result; no unrelated diagnostic cleanup was attempted.
- Production `lib/main.dart` is running in Edge at **http://127.0.0.1:7360**, confirmed by Edge launch arguments, HTTP 200, main-method startup and storage/connectivity initialization. It is a debug run of the production entry point, not a release build. The app remains running for review. A hot restart to pick up the final notes change emitted a transient Flutter engine `Trying to render a disposed EngineFlutterView` assertion; the restart then completed and app initialization succeeded. This is recorded as a browser review limitation, not a clean visual/runtime acceptance result.

Logs are local ignored artifacts under `.dart_tool`. Browser startup on port 7359 was superseded by the final interactive run on 7360 because the older run's stdin was closed.

The isolated demo emulator tests reported 19 passed, 0 failed, including owner deletion of scheduled/completed/cancelled records and missing-crop history, anonymous/cross-user deletion denial, and all create/update/reference restrictions. The existing Windows runner stalled during Java shutdown after the complete summary; its confirmed localhost:8186 demo emulator process was stopped. No repeated stalled run or live deletion was used.

Browser automation is unavailable (no connected browser tool or installed Playwright/Puppeteer package). An Edge launch and HTTP response verify startup/reachability only, not visual acceptance. Remaining manual checks:

1. In the production app, sign in, open Schedule and review desktop spacing, focus styles and the 320 px / 2× text presentation, including long crop names/notes. Widget tests cover layout constraints but do not replace browser visual review.
2. With disposable owned data and reviewed/deployed rules, create/edit and confirm UTC/local date behavior, including device timezone/DST changes. Check status filters, batch expansion, calculator handoff and form Cancel.
3. With disposable owned data, cancel deletion in the confirmation, then delete in each status. Check progress, failure/retry after disconnect and logout/account switching while pending. Do not use existing important live records for verification.

Live deletion is blocked wherever deployed rules still deny it. Designer-based writes also need the previously added source-validation rules reviewed/deployed. This task does not deploy either change or claim authenticated live success.
