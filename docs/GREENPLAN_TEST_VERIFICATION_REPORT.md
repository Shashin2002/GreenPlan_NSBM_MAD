# GreenPlan test verification report

Audit date: 2026-11-08 (Asia/Colombo). Repository: D:/GreenPlan_NSBM_MAD. Package: smart_gebere. Branch: feature/shashin-foundation-clean.

## Executed checks

| Check | Result | Observed evidence and scope |
|---|---|---|
| Repository/configuration inspection | Completed | main.dart, environment entry points, pubspec.yaml, firebase.json, firestore.rules, storage.rules, Android Gradle/manifest, analysis_options.yaml and CI reviewed before runtime attempt. No .env values printed. |
| flutter pub get | PASS, exit 0 | “Got dependencies!”; one discontinued package and 132 packages with newer versions outside current constraints reported. No upgrade command executed. |
| flutter analyze | FAIL, exit 1 | 670 issues found. Initial long output truncated in tool display; severity totals obtained by follow-up capture. |
| flutter analyze --no-pub, grouped severity capture | 0 errors, 5 warnings, 665 informational issues | Follow-up collected output in memory and grouped diagnostics. Shell wrapper exit 0 reflects grouping command, not analyzer success; original analyzer exited 1. Follow-up reported 670 issues in 105.3 seconds. |
| flutter test --no-pub | PASS, exit 0 | Final runner line: “01:14 +305 ~1: All tests passed!” = 305 passed, 1 skipped, 0 failed. The tool wall time was longer than runner time. |
| flutter devices | Completed, exit 0 | Windows desktop, Chrome 156.0.8078.80 and Edge 157.0.4341.42 detected. No Android device detected. Windows is not configured for production Firebase startup. |
| flutter run -d chrome --no-pub --web-port=7358 | Startup observed | Compiled/connected to Chrome debug service (84.7 s reported), started application main method, opened Hive object stores, initialized connectivity, and logged weather retrieval/cache. Model initialization also logged. No successful AI response or authenticated form submission is inferred from these logs. |
| Android runtime | NOT RUN | No Android device was connected. No Android build, emulator launch, APK installation or native permission/reminder interactions performed. |
| Figma metadata | Read-only access succeeded | Metadata for file iqIOTmQMWk1Ce5jVh26cfT, node 0:1. No approved calendar frame screenshot/visual comparison performed. |
| Git inspection | Completed | Current working tree was already heavily modified. Only four audit report files intentionally authored; no commit/push/reset/stash/merge action. |

Initial sandboxed Flutter pub get/analyze attempts produced no output and stalled. Required commands were retried outside the sandbox with requested approval. These stalled attempts are environment limitations, not recorded app failures. A process-inspection attempt using Get-CimInstance was denied in the sandbox; read-only Get-Process worked. Chrome run stdin was closed, so a later q request could not stop the runner through write_stdin; no unrelated processes were terminated.

No new tests or production changes were written. There are 52 existing *_test.dart files under test/ in the audited working tree. No integration_test directory was found. Existing worker tests under workers/profile-api/test were inspected by inventory but not executed as part of the requested Flutter checks. No coverage percentage was measured.

## Evidence from existing tests that passed in this run

These are bounded acceptance behaviors, not a claim that every feature in each module works.

| Source/test evidence | What was actually covered | What remains outside the evidence |
|---|---|---|
| test/features/chamoth/presentation/pages/splash_welcome_page_test.dart | Welcome content, Get Started/Login callbacks, language choices, viewport fit | Canonical first-run three-screen onboarding is not connected. |
| test/features/chamoth/presentation/pages/signup_page_test.dart | Required fields, consent, trimmed profile, mocked service errors/retry, duplicate-submit prevention | Actual Firebase account/profile writes and live verification. |
| test/features/chamoth/presentation/pages/login_page_test.dart | Validation, visibility, email-only remember state, reset-email gateway request, failed login/loading/navigation | Email receipt/reset link redemption, actual credentials and cold-start persistence. |
| test/features/chamoth/stream/auth_session_gate_test.dart | Loading/signed-out/authenticated transition/logout; profile readiness and verification pending in memory | Restart bypass, trusted provider verification state and all pushed protected routes. |
| test/auth/verification/signup_verification_page_test.dart; test/auth/phone_verification/ | Gateway verification UI and phone-code validation/state | Real SMS delivery/reCAPTCHA/provider configuration and email links. |
| test/features/personal_profile/ | Profile models/widgets/localization, injected photo integration and Cloudinary repository contracts | Deployed profile worker health, actual image transfer, cleanup and Firestore writes. |
| test/Home/dashboard_summary_test.dart; dashboard_records_test.dart | Embedded crop/task counts, valid completion handling, owner-filtered cards/data and labels | All Designer plans included in statistics or summary refresh after every child write. |
| test/Home/home_feature_sections_test.dart | Quick action layout/dispatch, accessible disabled entries, My Greenhouses navigation | Success of each destination's external service. |
| test/Home/reference_dashboard_test.dart | Dashboard layout at tested viewport/text sizes | Full visual parity to Figma or physical-device rendering. |
| test/Home/notifications_test.dart | Notice derivation, owner-scoped read state, filters/navigation at tested widths | Native/background notification delivery. |
| test/core/widgets/green_plan_bottom_navigation_bar_test.dart | Shared navigation widget behavior | Every external/pushed route's session lifecycle. |
| test/features/greenhouse_designer/greenhouse_plan_test.dart | Gross area round-trip, local-only photo preview serialization, coordinate/count limits, configured capacity, drip/BOM formulas, time progress/harvest summing | Physical footprint fit, usable area, structural validity and actual supplier prices. |
| test/features/greenhouse_designer/greenhouse_plan_repository_test.dart | Fake Firestore save preserves unrelated fields; merges remote/local; newer offline edits pending; rejects wrong owner | Deployed rules, actual offline Firebase behavior, concurrent devices and deletion. |
| test/features/greenhouse_designer/greenhouse_designer_flow_test.dart | Setup → location → design → dashboard with injected repository | Live cloud save, explicit draft/delete and full BOM/edit flow. |
| test/features/greenhouse_designer/my_greenhouses_page_test.dart; greenhouse_collection_test.dart | Search/filter/count/sort, create and reopen routing, owner boundary, missing/ended cycle handling, loading/error/long-name fit | Two-account deployed Firestore access or cloud-cache conflicts. |
| test/features/farming_calendar/farming_activity_test.dart | Calendar grids/leap year, source projection, invalid/missing dates and ownership-related projection fixtures | Agricultural stage correctness or live cloud delivery. |
| test/features/farming_calendar/farming_calendar_gateway_test.dart | Fake Firestore task completion updates original schedule transactionally; owner validation/write behavior | Security rules execution, actual restart/network/offline semantics. |
| test/features/farming_calendar/farming_calendar_page_test.dart | Month/date/category markers, filter/navigation dispatch, Add Activity validates/saves once, completion UI, retry/signed-out state, en/si/ta at 320 and 1200 widths | Main-calendar edit/delete absent; no native reminder or real service E2E. |
| test/features/growing_operations/fertilizer_mix_calculation_test.dart | 288 plants × 250 ml → 72 L; 2 g/L → 144 g; 250 L at 100 L tank → 100/100/50 L; invalid dose/setup rejected | Crop-specific dose safety, greenhouse prefill, stage schedules. |
| test/features/growing_operations/fertilizer_mix_calculator_page_test.dart | Changes recalculate; product choices; injected recipe save success/failure; untimed checklist | Normal production constructors provide no recipe repository. |
| test/features/ai_doctor/ai_crop_doctor_page_test.dart | Responsive advisor, language persistence, mock reply with current data, stale-account reply discard, camera/gallery choices, prompts and tool destinations | Real image picker access, language fluency, external chat output. |
| test/core/services/ai_user_data_test.dart; ai_client_test.dart; greenhouse_advisor_test.dart | Sanitized/account-scoped context and service contracts under fixtures | Biological accuracy, complete cycle reconciliation and live model availability. |
| test/features/disease_detection/disease_analysis_service_test.dart | PNG/JPEG MIME, selected models/language, unavailable retry/fallback, auth error not retried, empty output/invalid image rejected | Live diagnosis, model quality, account-private history. |
| test/features/disease_detection/disease_detection_page_test.dart | Page/UI test behavior with controlled inputs | Physical camera/gallery, live request and cross-account history. |
| test/features/harvest/harvest_pages_test.dart | Calendar sections, log form controls, prediction sections, detail sections/navigation selection | Does not establish a successful saved harvest, edit/delete/reopen or forecast accuracy. |
| test/features/finance/finance_store_test.dart | Account-isolated local reload, oversell guard/edit exclusion, drafts, period boundaries/pending status, invalid numbers, PDF cross-reference/pagination | Cloud synchronization, multi-device concurrency and full profit reconciliation. |
| test/features/finance/finance_ui_test.dart; finance_render_test.dart | Forms and populated screens at phone/tablet/desktop, embedded dashboard, period filters, saved buyer and sale-edit interactions | Actual browser file delivery, production Firebase ledger restoration and distributed inventory consistency. |
| test/l10n/app_localizations_test.dart; test/settings/ | Supported catalogs have matching keys; selected screen strings and locale persistence | All visible literals translated, native-speaker correctness and Figma parity. |
| test/main_ui_preview_test.dart | Preview signup route works with preview services | Preview intentionally does not initialize production Firebase; not production sign-up evidence. |

## Explicit skipped test

test/features/disease_detection/disease_analysis_live_test.dart is gated by const bool.fromEnvironment('RUN_LIVE_DISEASE_TEST'). That flag was not set; the live test was skipped. It would request an image assessment from the external service. The ordinary test suite's success therefore does not establish a working live diagnosis endpoint or model.

No need to send real farmers' private data merely to increase the pass count. Use a controlled non-sensitive fixture and configured test credentials when scheduling live acceptance.

## Analyzer interpretation

0 errors does not mean the analyzer command passed: five warnings and the current fatal-info policy produce a nonzero result. The output includes filename/import ordering/trailing comma style diagnostics, catch typing, async context usage and other lint categories. Do not describe all 670 as compiler failures, and do not dismiss behavior-relevant async-context findings as cosmetic.

analysis_options.yaml excludes generated/platform/build files and uses strict casts/inference/raw types. Thus the Dart analyzer does not validate Android manifest/Gradle configuration or deployed Firebase rules.

.github/workflows/ci.yml runs flutter analyze --no-pub and depends on that job for tests/build-web. Its comment says info diagnostics are non-blocking, but the command does not include --no-fatal-infos; current warnings also block. No CI run was triggered by this audit.

The long initial analyzer output was truncated by the tool, so this report provides verified severity totals and representative categories rather than fabricating a complete per-diagnostic warning list. No analyzer log artifact was authored beyond these requested reports.

## Runtime and interaction limits

Chrome startup evidence:
- Flutter linked the app to a local debug service and started main.
- Hive stores opened for crop suggestions, disease results, farm profile, records, knowledge, market prices, sync queue, weather and user preferences.
- Connectivity logged true.
- Weather service logged “Fetched and cached new weather data”.
- AI initialization logged a configured model. Constructing a model/session is not a successful generated reply.

No manual click, login, signup, reset-email redemption, OTP challenge, saved greenhouse creation, uploaded image, real harvest/sale/cost entry, deletion, reload assertion or file download was performed. Automated widget taps above are actual test interactions against fixtures and are explicitly labeled as such. No screen was manually marked visually approved.

No Android device was detected. Emulator availability was not separately established and none was launched. Android build compatibility and runtime permission/notification delivery remain UNVERIFIED. Apple/native desktop startup is deliberately unsupported by current main.dart guard.

The existing tools/chrome_startup_smoke.cjs was read but not run. It expects a separate DevTools port and app at 7357 and writes screenshots under build/. This audit's Chrome launch used port 7358; no results from old screenshot/log files were reused as current-run evidence.

## Journey verification decisions

| Flow | Current test evidence | Live/manual verdict |
|---|---|---|
| Onboarding → registration → login → Home | Signup/login/splash/gate fixtures pass; onboarding is disconnected | UNVERIFIED as live E2E; requirement gap confirmed statically |
| Designer → measurements → layout → BOM → save → My Plans → reopen | Partial injected flow, repository arithmetic/save tests and My Plans reopen pass | UNVERIFIED as full live E2E; missing draft/delete/cost work |
| Home → create task → calendar → complete → reload | Calendar projection and fake Firestore completion pass | UNVERIFIED from real Home creation through cloud reload |
| Greenhouse → fertilizer → schedule → save → reopen | Calculator arithmetic and injected repository UI pass | Complete production flow BROKEN/incomplete |
| Doctor → upload → analyze → guidance | MIME/mock HTTP/UI pass; live test skipped | UNVERIFIED live; shared history broken |
| Calendar → harvest → save → history → reopen | Four harvest screen-render tests pass | UNVERIFIED live; plan adapter/photo rules gaps |
| Harvest → sale → costs → analytics → net profit | Local ledger/form/date/PDF tests pass | UNVERIFIED live; cloud/local consistency gap |

## Required follow-up validation after fixes

1. Two-owner cache/logout/offline/deletion and account-switch-during-save fixtures.
2. Verification restored-session/profile-retry regression tests.
3. Firestore/Storage emulator rules tests for every write path and unauthorized owner.
4. Real test-account auth/email/reset/provider flows in Chrome and Android.
5. Feasible layout/usable-area and dimension-change BOM tests.
6. Durable fertilizer recipe/feedings CRUD and schedule projection tests.
7. Plan/cycle-linked harvest save/reload/photo edit/delete fixtures.
8. Ledger reconciliation, idempotent retries and concurrent overselling tests; known revenue/paid/expense/profit fixtures.
9. Device notification permissions/timezone/reboot/logout/reopen and browser support decision.
10. Actual language/visual/accessibility acceptance against approved Figma calendar and other required frames.

## Git and preservation record

Current branch: feature/shashin-foundation-clean. Working tree is dirty; no clean-baseline claim is made. Status inspection before report creation showed 90 modified tracked paths and 36 untracked entries (Git groups some untracked directories as one entry). The audit adds these four untracked report files:

- docs/GREENPLAN_FULL_FEATURE_AUDIT.md
- docs/GREENPLAN_MISSING_FEATURES.md
- docs/GREENPLAN_IMPLEMENTATION_ROADMAP.md
- docs/GREENPLAN_TEST_VERIFICATION_REPORT.md

Expected final grouped status: 90 modified tracked paths and 40 untracked entries, subject to any concurrent user edits. Existing source/test/platform/pubspec modifications were already present and were preserved; without pre-command content hashes, no claim is made that SDK-generated metadata was byte-identical throughout requested pub/test/runtime commands. No unrelated files were intentionally authored, no existing code was intentionally edited, and no files were deleted.

No commits, pushes, branch changes, resets, merges, stashes or Firebase configuration mutations were performed.
