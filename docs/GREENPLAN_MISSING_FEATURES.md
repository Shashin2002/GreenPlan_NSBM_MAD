# GreenPlan missing, broken and unverified features

Audit date: 2026-11-08 (Asia/Colombo). Branch: feature/shashin-foundation-clean. Audit only; no fixes were implemented. Requirements baseline: supplied checklist; GreenPlan_Chat_Copy.txt not found.

## Priority interpretation

P0 is a release-blocking privacy/data-loss/startup issue; P1 blocks core workflows or production trust; P2 is an incomplete noncritical flow/localization/validation gap; P3 is cosmetic. A potential risk or unavailable live test is identified as such; it is not promoted into an observed exploit. Checked-in owner rules are not evidence of deployed configuration.

The full matrix contains 106 groups: 36 working, 28 partial, 3 UI only, 15 missing, 13 broken and 11 unverified. “Missing” is scoped to the inspected implementation and required behavior, not merely an absent filename. Connected backend deployments were not exhaustively audited.

## Findings requiring development or verification

### P0-01 — Account data can leak through shared device caches

- Priority: **P0**. Complexity: **Medium**.
- Affected files: lib/core/services/offline_storage.dart: saveFarmProfile/getFarmProfile; lib/features/farm_profile/farm_profile_page.dart: _loadProfile; lib/Disease_page/DiseaseDetection.dart: _historyKey; lib/Home/Home.dart and lib/settings/settings_page.dart logout.
- Problem and user impact: Farm profile is read from a global current key before an owner check. Scan history uses a global preference. Account B can see account A's farm/profile or image history, especially offline, and may save prefilled values into B's profile.
- Recommended fix: Use UID-scoped keys and ownership validation before display/save; clear visible state on account switch; migrate legacy data without assigning it blindly to the next account. Keep shared public weather/content separate.
- Evidence/verification: Static ownership trace; not manually reproduced. Treat as release blocker. Test A save → logout → B offline view and A reopen.

### P1-01 — Verification policy can be bypassed on restart or profile retry

- Priority: **P1**. Complexity: **Medium**.
- Affected files: lib/stream/stream_provider.dart: UserModel/AuthSessionGate; lib/auth/signup/registration_service.dart: retry callback; lib/auth/signup/registration_readiness.dart.
- Problem and user impact: Gate only knows UID/email/name and in-memory registration readiness. A restored signed-in user is accepted without verification state; retry calls complete rather than requireVerification.
- Recommended fix: Define email-or-phone verification policy, read trusted Firebase provider state at login/root restore, and keep the gate closed through profile retries. Protect sensitive writes if verification is required.
- Evidence/verification: Static trace. Existing gate tests cover pending in the same process, not cold restart or retry-to-verification.

### P1-02 — Harvest photos are denied by repository Storage rules

- Priority: **P1**. Complexity: **Small**.
- Affected files: lib/features/harvest/data/harvest_repository.dart: uploadPhoto; storage.rules.
- Problem and user impact: Signed-in upload uses farmers/{uid}/harvests, while checked-in rules permit only users/{uid}/profile. Optional photo can prevent completing harvest save.
- Recommended fix: Align path/rules using owner checks and allowed image size/MIME; verify denial for another user and malformed uploads. Confirm deployed rules independently.
- Evidence/verification: Deterministic source/rule mismatch. Deployed Storage rules were not queried.

### P1-03 — Designer plans do not populate harvest plot selection

- Priority: **P1**. Complexity: **Large**.
- Affected files: lib/features/greenhouse_designer/data/greenhouse_plan_repository.dart; lib/features/harvest/data/harvest_repository.dart: watchPlots; lib/features/harvest/log_harvest_page.dart.
- Problem and user impact: Created greenhouse plans are stored in uppercase Farmers.greenhousePlans; harvest reads a separate lowercase farmers/greenhouses subcollection. A saved plan cannot be assumed selectable at harvest.
- Recommended fix: Introduce a shared owner-scoped plan adapter and stable planId/cycleId/cropId. Migrate/resolve existing plot records without duplicating greenhouse plans.
- Evidence/verification: Static writer/reader mismatch. Test create plan → log harvest using that plan → reload and report by cycle.

### P1-04 — Production fertilizer save has no repository

- Priority: **P1**. Complexity: **Medium**.
- Affected files: lib/features/growing_operations/presentation/fertilizer_mix_calculator_page.dart: _saveRecipe; lib/Home/Home.dart; lib/features/ai_doctor/advisor_feature_routes.dart.
- Problem and user impact: The normal calculator is built without recipeRepository. _saveRecipe returns when it is null, so preview save tests do not establish production save.
- Recommended fix: Implement/inject durable owner-scoped recipe storage and saved-list/reopen/edit/delete UI, retaining existing pure calculator/checklist.
- Evidence/verification: Static constructor/handler trace. Existing widget tests inject a repository.

### P1-05 — Physically impossible greenhouse layouts are accepted

- Priority: **P1**. Complexity: **Medium**.
- Affected files: lib/features/greenhouse_designer/domain/greenhouse_plan.dart: validatePlan/validateLayout; greenhouse_estimates.dart.
- Problem and user impact: Numeric row/column/tier products can imply impossible capacity; material estimates and downstream fertilizer decisions inherit it.
- Recommended fix: Check footprint against measured length/width, row/plant spacing, paths/setbacks and tier clearance; compute gross versus usable area explicitly.
- Evidence/verification: Static counterexample documented in full audit; current numeric-limit tests do not cover fit.

### P1-06 — Cloud and local financial records can disagree

- Priority: **P1**. Complexity: **Large**.
- Affected files: lib/features/harvest/data/harvest_repository.dart: saveHarvest/saveSale/saveBuyer/deleteHarvest; lib/features/finance/finance_store.dart; finance_page.dart.
- Problem and user impact: Cloud batch/write succeeds before local ledger sync. A preference failure can show failure after a cloud save; retry can duplicate an entry. Fresh devices have no finance ledger hydration; local finance sales do not update cloud sales.
- Recommended fix: Choose a canonical ledger source and idempotent IDs; use transactions/outbox/reconciliation. Hydrate on sign-in and preserve local edits with clear sync status.
- Evidence/verification: Static transaction boundaries. Local store tests do not establish cross-store atomicity.

### P1-07 — Sales can oversell under concurrent cloud writes

- Priority: **P1**. Complexity: **Medium**.
- Affected files: lib/features/harvest/data/harvest_repository.dart: saveSale; lib/features/finance/finance_store.dart: saveSale/commit.
- Problem and user impact: Remaining harvest quantity is checked before an independent cloud write. Two clients may both pass; separate local store commits can also lose concurrent changes.
- Recommended fix: Enforce inventory and harvest-edit invariants with a transaction/canonical server operation; serialize local commits and reconcile conflicts.
- Evidence/verification: Static read-check-write race; no concurrent integration test executed.

### P1-08 — Account deletion leaves data and can clear other accounts' caches

- Priority: **P1**. Complexity: **Large**.
- Affected files: lib/features/privacy/privacy_page.dart: deletion flow; lib/features/auth/data/repositories/auth_repository_impl.dart: deleteAccount; lib/core/services/offline_storage.dart.
- Problem and user impact: Privacy deletes selected parent docs but not uppercase Farmers plans or all descendant records, finance preferences, image history or profile images. Whole-box clears can remove other accounts' locally stored greenhouse plans.
- Recommended fix: Use an authenticated server deletion job with explicit collection/image/cache inventory and idempotent retries. Remove only the target account's local records; verify other users remain intact.
- Evidence/verification: Static deletion inventory; no destructive deletion test run. Firestore descendants require explicit cleanup.

### P1-09 — Designer failures can still navigate to dashboard

- Priority: **P1**. Complexity: **Small**.
- Affected files: lib/features/greenhouse_designer/presentation/greenhouse_designer_module.dart: _savePlan/_savePlanAndReturn.
- Problem and user impact: _savePlan catches failures without returning a failure result; caller still switches to dashboard. User may misinterpret an unsaved plan as completed.
- Recommended fix: Return an explicit save outcome; stay in editor on persistence failure, keep entered values and offer retry. Distinguish local saved/pending cloud from fully failed save.
- Evidence/verification: Static control-flow trace; not manually reproduced.

### P1-10 — Saved BOM quantities may become stale after dimension changes

- Priority: **P1**. Complexity: **Medium**.
- Affected files: lib/features/greenhouse_designer/presentation/greenhouse_design_page.dart: _continue; greenhouse_materials_page.dart: initState.
- Problem and user impact: Existing material values are retained by ID even when new dimensions/layout recalculate quantities. There is no explicit calculated-versus-manual override distinction.
- Recommended fix: Track overrides and regenerate calculated items when inputs change; surface any retained manual quantity for review.
- Evidence/verification: Static merge behavior. Add dimension-change and manual-override acceptance fixtures.

### P1-11 — Core CRUD and farming modules are incomplete

- Priority: **P1**. Complexity: **Large**.
- Affected files: lib/features/greenhouse_designer/data/greenhouse_plan_repository.dart; lib/features/farming_calendar/farming_calendar_gateway.dart; lib/Home/widgets/home_feature_sections.dart.
- Problem and user impact: No plan delete/draft lifecycle, no main-calendar activity edit/delete, no durable stage-feeding schedule. Generic reminders do not replace a feeding plan.
- Recommended fix: Add missing operations to existing repositories/screens with owner checks and failure-safe updates. See the feature register for each absence.
- Evidence/verification: Repository API/UI inventory; absence scoped to inspected code.

### P1-12 — Native reminder delivery and lifecycle are not established

- Priority: **P1**. Complexity: **Medium**.
- Affected files: lib/features/harvest/data/harvest_notification_service.dart; lib/features/farming_calendar/farming_calendar_page.dart; android/app/src/main/AndroidManifest.xml.
- Problem and user impact: Code schedules reminders but native delivery was not exercised. No app-level scheduled-notification receivers/POST_NOTIFICATIONS declaration was found in app source; merged plugin manifest is unverified. Completion cancels reminders; reopening does not reschedule. Logout cancellation and reboot restoration not established.
- Recommended fix: Validate merged manifest/permission requests, device timezone initialization, stable owner-aware IDs, completion/reopen scheduling, account-switch cancellation, reboot and app-killed delivery.
- Evidence/verification: Device unavailable. Source gap plus integration risk; do not claim all notifications are broken from manifest source alone.

### P1-13 — API calls and packaged environment need production hardening

- Priority: **P1**. Complexity: **Large**.
- Affected files: pubspec.yaml assets includes .env; lib/main.dart; lib/core/services/disease_analysis_service.dart; lib/features/ai_doctor/ai_crop_doctor_page.dart.
- Problem and user impact: Quota-bearing AI calls originate in the distributed client. A client asset is not a secret store. Service availability/model correctness was not established by startup initialization.
- Recommended fix: Inventory settings without printing values; use authenticated server-side requests or an approved restricted-client design, rate limits, quotas and error telemetry. Rotate only if exposure is established.
- Evidence/verification: Architecture finding; no credential values were read or included in these reports.

### P1-14 — Privacy switches do not enforce collection preferences

- Priority: **P1**. Complexity: **Medium**.
- Affected files: lib/features/privacy/privacy_page.dart.
- Problem and user impact: Location/other controls mutate in-memory booleans but are not a durable policy checked by weather/location/AI services.
- Recommended fix: Persist policy with explicit defaults and enforce it at each service boundary; add consent/revocation acceptance tests.
- Evidence/verification: UI-only state trace.

### P1-15 — Offline sync and schema lifecycle remain fragmented

- Priority: **P1**. Complexity: **Large**.
- Affected files: lib/core/services/connectivity_service.dart; lib/core/services/offline_storage.dart; firestore.rules; lib/features/farm_records/farm_records_page.dart.
- Problem and user impact: Global queue is not filtered to the active UID; old-account items may be denied/retried indefinitely. disease_results queue target lacks an allow rule. Array-based crop/plan history has document growth/conflict constraints.
- Recommended fix: Scope queue processing to owner; add retries/dead-letter status and idempotency; align allowed schemas and plan growth strategy; do not loosen rules globally.
- Evidence/verification: Static trace; deployed rules and multi-device offline execution unverified.

### P1-16 — Android release validation/configuration incomplete

- Priority: **P1**. Complexity: **Medium**.
- Affected files: android/app/build.gradle; android/app/src/main/AndroidManifest.xml; lib/core/services/logger_service.dart; .github/workflows/ci.yml.
- Problem and user impact: Release uses debug signing and example package identity; broad storage permissions need review. No Android device run, release install or monitoring acceptance occurred.
- Recommended fix: Configure intended signing/application identity without exposing secrets; validate scoped permissions, production flavor, crash reporting and release build on hardware.
- Evidence/verification: Source configuration inspection; Android build not run.

### P1-17 — Authenticated pushed routes need session-change verification

- Priority: **P1**. Complexity: **Medium**.
- Affected files: lib/Home/Home.dart: _openDestination and direct Navigator.push; lib/features/finance/finance_page.dart captures owner in initState; lib/stream/stream_provider.dart.
- Problem and user impact: Root gate changes do not by themselves prove that every pushed route and its captured owner is removed on logout/account switch. Some repositories resolve UID dynamically during multi-step writes.
- Recommended fix: Test logout/account-switch while edit/save/upload is pending; close protected routes, bind each operation to expected UID and discard stale results consistently.
- Evidence/verification: Risk identified by architecture; cross-user cloud mutation is not claimed observed. Existing AI-specific stale-response test passes.

### P2-01 — Navigation promises disagree with available functionality

- Priority: **P2**. Complexity: **Small**.
- Affected files: lib/Home/widgets/home_feature_sections.dart; lib/Home/Home.dart; lib/features/ai_doctor/advisor_feature_routes.dart.
- Problem and user impact: Home New Plan disabled despite working Designer create; Growth Calendar disabled despite primary calendar; irrigation tool opens a mix calculator; crop detail back and AI language settings controls are no-ops.
- Recommended fix: Wire existing screens first; make unavailable modules explicit and use accurate labels. Keep exactly five primary destinations.
- Evidence/verification: Static routes plus passing dispatch tests; no need to rebuild primary navigation.

### P2-02 — Onboarding specification is unmet

- Priority: **P2**. Complexity: **Medium**.
- Affected files: lib/onboarding/onboarding_page.dart; lib/splash/splash_screen.dart.
- Problem and user impact: Existing five-page onboarding is disconnected; required three-screen first-run journey is not implemented as specified.
- Recommended fix: Confirm approved three frames, reuse onboarding mechanics and connect first-run state without delaying returning users.
- Evidence/verification: Source caller search; no OnboardingPage production construction found.

### P2-03 — Localization coverage does not equal complete translation

- Priority: **P2**. Complexity: **Large**.
- Affected files: lib/l10n/app_localizations.dart; lib/l10n/generated/; lib/features/finance/finance_page.dart; lib/features/crop_library/crop_library_page.dart; Designer presentation files.
- Problem and user impact: Catalog-key tests pass, but production English literals remain and runtime custom/generated catalogs coexist. Draft additional-language strings also need review.
- Recommended fix: Inventory visible literals/keys, consolidate catalog ownership, translate en/si/ta and perform native-speaker visual and semantic QA.
- Evidence/verification: Passing localization tests cover catalogs/selected screens only.

### P2-04 — Recommendations and predictions need honest provenance

- Priority: **P2**. Complexity: **Medium**.
- Affected files: lib/features/crop_recommendation/crop_recommendation_page.dart; lib/features/harvest/data/harvest_prediction_engine.dart; lib/features/market_prices/market_prices_gateway.dart.
- Problem and user impact: Recommendation uses fallback temperature/humidity while advertising size/season; predictions use heuristic confidence; prices are explicitly demo. These are not validated real-world measurements or guaranteed yield.
- Recommended fix: Show fallback/source/freshness; implement advertised inputs or correct copy; retain demo labels; evaluate forecast accuracy on held-out history and expert-reviewed AI advice.
- Evidence/verification: Source calculation review; no agricultural accuracy claim.

### P2-05 — Analyzer gate fails despite tests passing

- Priority: **P2**. Complexity: **Medium**.
- Affected files: analysis_options.yaml; .github/workflows/ci.yml; diagnostic locations reported by flutter analyze.
- Problem and user impact: 670 issues (5 warnings, 665 infos) yield analyzer exit 1. CI comment says infos non-blocking but command has no --no-fatal-infos option; warnings alone still block.
- Recommended fix: Fix warnings and behavior-relevant async-context diagnostics first; then clear or explicitly approve an info baseline and align CI policy. Do not mass rewrite working modules during audit.
- Evidence/verification: Executed analyzer and full tests; no diagnostics fixed.

### P2-06 — Visual approval, browser delivery and full journeys lack acceptance evidence

- Priority: **P2**. Complexity: **Large**.
- Affected files: lib/features/farming_calendar/farming_calendar_page.dart; Figma reference; test/; no integration_test directory found.
- Problem and user impact: Widget responsiveness is tested, but approved-frame parity, live authentication, real photo pickers, native reminders and cross-device financial restoration remain unverified. Browser background reminders are explicitly no-op.
- Recommended fix: Add controlled end-to-end acceptance on Chrome/Android, fixture-backed visual comparison to approved frames and product decision on browser delivery.
- Evidence/verification: Chrome startup only; no manual interaction claim.

### P3-01 — Cosmetic refinements are deferred pending visual comparison

- Priority: **P3**. Complexity: **Small**.
- Affected files: lib/Home/widgets/; lib/features/farming_calendar/farming_calendar_page.dart; Figma reference.
- Problem and user impact: No new pixel-level defect is asserted from source alone. Animation/spacing polish should follow functional acceptance.
- Recommended fix: Perform reviewed screenshot comparison after workflows are stable; prioritize accessibility over decorative changes.
- Evidence/verification: Unverified visual refinement opportunity, not an invented defect.


## Complete outstanding acceptance register

Every non-WORKING matrix row appears below. Complexity is an implementation estimate, not a delivery promise. Cross-cutting findings above share work; do not add these estimates as independent tasks. WORKING components should be retained and extended.

| ID / Module | Feature / status | Evidence / affected files | User impact / missing work / recommended action | Priority | Complexity |
|---|---|---|---|---|---|
| F002 / Authentication | Three-screen onboarding journey — BROKEN | lib/onboarding/onboarding_page.dart defines five items; no production caller found; splash opens signup/login directly | Agree three pages and connect first-run routing. | P2 | Medium |
| F004 / Authentication | Live account and profile creation — UNVERIFIED | lib/auth/signup/registration_service.dart: register/_ensureProfile writes user_data/{uid}; UI tests inject service | Verify live creation, partial failure and retry. | P1 | Medium (verification) |
| F006 / Authentication | Live Firebase login and persistent session — UNVERIFIED | lib/auth/login/login.dart: FirebaseLoginAuthGateway; lib/stream/stream_provider.dart | Verify login and cold restart with a test account. | P1 | Medium (verification) |
| F007 / Authentication | Email challenge and phone verification UI — PARTIAL | lib/auth/verification/signup_verification_page.dart; test/auth/verification/signup_verification_page_test.dart; test/auth/phone_verification/verify_otp_page_test.dart | Live email/SMS delivery and provider linking remain untested. | P1 | Medium |
| F008 / Authentication | Verification enforcement after restart/retry — BROKEN | lib/stream/stream_provider.dart: UserModel omits verification; lib/auth/signup/registration_service.dart: retry calls complete | Persist provider-backed verification policy and recheck before Home. | P1 | Medium |
| F010 / Authentication | Google Sign-In — MISSING | lib/auth/login/login.dart; lib/auth/signup/sign_up.dart; no Google auth provider/sign-in implementation found | Add provider flow and platform configuration. | P2 | Medium |
| F011 / Authentication | Apple Sign-In — MISSING | lib/main.dart excludes iOS; no Apple provider/sign-in implementation found | Define supported platforms and implement Apple auth when applicable. | P2 | Medium |
| F012 / Authentication | Login loading and account-created success — PARTIAL | lib/auth/login/login.dart has inline progress; lib/Loading/loading.dart is used by crop suggestions; verification flow returns Login | Inline loading works; no dedicated creation-success destination found. | P2 | Small |
| F014 / Authentication | Personal profile edit/photo integration — PARTIAL | lib/features/personal_profile/personal_profile.dart; edit_personal_profile_page.dart; cloudinary_profile_photo_repository.dart; test/features/personal_profile/ | Gateway/widget coverage passes; external photo worker and live profile writes unverified. | P1 | Medium |
| F016 / Home | Live dashboard refresh across all data sources — PARTIAL | lib/Home/Home.dart: _loadDashboardData/_onAuthChanged; lib/Home/dashboard_summary.dart | Summary loaded on account change/retry; reconcile with designer plans and post-create refresh. | P1 | Medium |
| F017 / Home | Weather display and live retrieval — PARTIAL | lib/Home/Home.dart; lib/core/services/weather_service.dart; Chrome log: fetched and cached new weather data | No assertions of location accuracy, cache freshness or UI values. | P2 | Medium |
| F019 / Home | New Plan Home shortcut — BROKEN | lib/Home/widgets/home_feature_sections.dart: homeFeatureEntries disables New Plan; Home.dart _openHomeFeature returns | Connect existing Designer creation rather than duplicate it. | P1 | Small |
| F020 / Home | Created tasks and expected events — PARTIAL | lib/Home/created_task.dart; lib/Home/expected_event.dart; test/Home/dashboard_records_test.dart | Mocked data tested; full creation-to-reload flow remains unverified. | P1 | Medium |
| F022 / Home | Profile/settings navigation — PARTIAL | lib/Home/Home.dart: _buildProfilePage/_openDestination; reference_dashboard.dart onSettings | Destinations exist; no live complete profile journey performed. | P2 | Medium |
| F027 / Designer | Layout fits physical greenhouse dimensions — BROKEN | lib/features/greenhouse_designer/domain/greenhouse_plan.dart: validatePlan/validateLayout do not compare footprint to dimensions | Add aisle, edge, spacing and tier-clearance constraints. | P1 | Medium |
| F028 / Designer | Usable growing area/capacity optimization — MISSING | lib/features/greenhouse_designer/domain/greenhouse_plan.dart has gross area and configured count only | Compute usable area after excluded space and derive feasible capacity. | P1 | Medium |
| F031 / Designer | Real cost estimation — MISSING | lib/features/greenhouse_designer/presentation/greenhouse_materials_page.dart explicitly has no supplier pricing; separate legacy BOM uses fixed amounts | Add dated unit prices/currency, quote source and totals. | P1 | Medium |
| F032 / Designer | Explicit Save as Draft — MISSING | lib/features/greenhouse_designer/domain/greenhouse_plan.dart and presentation module contain no draft lifecycle | Persist incomplete drafts with relaxed validation. | P1 | Medium |
| F035 / Designer | Live cloud save/offline reconciliation — UNVERIFIED | lib/features/greenhouse_designer/data/greenhouse_plan_repository.dart; module _retrySync | Verify real permission/network failure and multi-device conflicts. | P1 | Medium (verification) |
| F036 / Designer | Edit existing design/location/materials — PARTIAL | lib/features/greenhouse_designer/presentation/greenhouse_designer_module.dart callbacks; greenhouse_materials_page.dart | No full edit/reload runtime journey; save failure can still return dashboard. | P1 | Medium |
| F037 / Designer | Delete greenhouse plan — MISSING | lib/features/greenhouse_designer/data/greenhouse_plan_repository.dart only loadPlans/savePlan; no delete route in module | Add owner-scoped delete with offline tombstones. | P1 | Medium |
| F038 / Designer | Templates — MISSING | lib/features/greenhouse_designer/presentation/greenhouse_designer_module.dart overview has create/list only | Add reviewed templates that populate existing setup. | P2 | Medium |
| F039 / Designer | Plan-created success destination — PARTIAL | lib/features/greenhouse_designer/presentation/greenhouse_designer_module.dart: _savePlanAndReturn | Dashboard return exists; explicit success and failure-safe transition absent. | P2 | Small |
| F040 / Designer | Alternate designer/BOM — UI ONLY | lib/features/designer/greenhouse_designer.dart: _showCalculatingMessage; lib/features/bill_of_materials/bill_of_materials_page.dart: fixed _sections | Disconnected from primary Designer; consolidate after migration review. | P2 | Medium |
| F041 / Crop Management | Crop library search/details/custom crops — PARTIAL | lib/features/crop_library/crop_library_page.dart; lib/features/harvest/data/harvest_repository.dart: saveCustomCrop | Persistent implementation exists; live CRUD not exercised. | P1 | Medium |
| F042 / Crop Management | Library selection into plan — PARTIAL | lib/features/greenhouse_designer/presentation/greenhouse_design_page.dart; lib/features/crop_library/crop_library_page.dart onCropSelected | Selection wired; custom duration and consistent IDs need verification. | P1 | Medium |
| F043 / Crop Management | Crop recommendation accuracy/input provenance — PARTIAL | lib/features/crop_recommendation/crop_recommendation_page.dart: _recommendations scores four crops using temperature/humidity, defaults 24/65 | Label fallback inputs and use size/season if advertised. | P2 | Medium |
| F045 / Crop Management | Multiple cycles/history lifecycle — PARTIAL | lib/features/greenhouse_designer/presentation/greenhouse_design_page.dart: archives previous crop into cropHistory | History exists, but harvests/finance lack cycle linkage. | P1 | Large |
| F046 / Crop Management | Agronomic growth stages — MISSING | lib/features/greenhouse_designer/domain/greenhouse_plan.dart: cycle name/date/duration/endedAt only | Model stage transitions and observations. | P2 | Large |
| F047 / Crop Management | Planting Log/Growth Calendar shortcuts — UI ONLY | lib/Home/widgets/home_feature_sections.dart disabled entries; main FarmingCalendarPage does exist | Route existing calendar/history where appropriate. | P2 | Small |
| F053 / Calendar | Edit main-calendar activity — MISSING | lib/features/farming_calendar/farming_calendar_page.dart: _details offers complete/source navigation; gateway has no edit UI | Add edit form using existing reminder save API. | P1 | Medium |
| F054 / Calendar | Delete main-calendar activity — MISSING | lib/features/farming_calendar/farming_calendar_gateway.dart has watch/save/setCompleted only | Connect deletion to reminder/source semantics. | P1 | Medium |
| F055 / Calendar | Live user-specific save/reload — UNVERIFIED | lib/features/farming_calendar/farming_calendar_gateway.dart: Farmers document and farmers subcollections | Run two-account cloud save/reload and ownership tests. | P1 | Medium (verification) |
| F056 / Calendar | Native reminder delivery lifecycle — UNVERIFIED | lib/features/harvest/data/harvest_notification_service.dart; farming_calendar_page.dart: _add/_complete | Verify permissions, timezone, reboot, logout cancellation and reopening reminders. | P1 | Medium (verification) |
| F057 / Calendar | Chrome background reminder delivery — MISSING | lib/features/harvest/data/harvest_notification_service.dart: schedule returns on kIsWeb | Design browser reminder delivery; in-app inbox already exists. | P2 | Medium |
| F058 / Calendar | Approved Figma calendar visual parity — UNVERIFIED | Figma file iqIOTmQMWk1Ce5jVh26cfT page 0:1 metadata accessible; no frame screenshot comparison performed | Identify approved calendar frame and perform visual acceptance. | P2 | Medium (verification) |
| F061 / Fertilizer | Production recipe save/reopen/edit/delete — BROKEN | Home.dart and advisor_feature_routes.dart construct FertilizerMixCalculatorPage without recipeRepository; _saveRecipe returns if null | Inject durable owner-scoped repository and saved recipe CRUD. | P1 | Medium |
| F062 / Fertilizer | Multiple feedings and stage-based schedule — MISSING | lib/Home/widgets/home_feature_sections.dart disables fertilizerSchedule; no production feeding repository found | Build feeding records linked to cycle and calendar. | P1 | Large |
| F063 / Fertilizer | Greenhouse-derived plant counts — MISSING | lib/features/growing_operations/presentation/fertilizer_mix_calculator_page.dart accepts initialValues but production callers provide none | Select greenhouse/cycle and prefill confirmed counts. | P1 | Medium |
| F064 / Fertilizer | Supplies inventory integration — MISSING | lib/Home/widgets/home_feature_sections.dart disables inventory | Add stock units, consumption and low-stock events. | P2 | Large |
| F065 / Fertilizer | Watering records and irrigation scheduling — PARTIAL | lib/features/farm_records/farm_records_page.dart; designer activities; generic calendar categories | Generic records exist; no complete irrigation plan/feeding linkage. | P1 | Large |
| F068 / AI | Camera/gallery attachment UX — PARTIAL | lib/features/ai_doctor/ai_crop_doctor_page.dart; lib/Disease_page/DiseaseDetection.dart; test/features/ai_doctor/ai_crop_doctor_page_test.dart | Choice controls tested; real picker permissions/upload not performed. | P1 | Medium |
| F070 / AI | Live disease and chat generation — UNVERIFIED | test/features/disease_detection/disease_analysis_live_test.dart skipped unless RUN_LIVE_DISEASE_TEST; Chrome model initialization log only | Exercise configured models and failure cases without claiming confirmed disease. | P1 | Medium (verification) |
| F071 / AI | Uncertainty and crop-care safety — PARTIAL | lib/core/services/disease_analysis_service.dart prompt; ai_reliability.dart; greenhouse_designer_module.dart scan activity disclaimer | Prompt guardrails exist; evaluate actual outputs and local agronomy. | P1 | Medium |
| F072 / AI | Private per-account scan history — BROKEN | lib/Disease_page/DiseaseDetection.dart: _historyKey = detection_history; SharedPreferences load/save have no UID | Migrate to per-owner history and clear visible state on account change. | P0 | Medium |
| F073 / AI | Production API configuration/security — PARTIAL | lib/main.dart loads .env; pubspec.yaml bundles .env; ai_crop_doctor_page.dart/disease_analysis_service.dart call service from client | Validate key restrictions; move sensitive quota-bearing calls behind authenticated proxy. | P1 | Medium |
| F075 / Harvest | Weight/date/quality/crates/notes entry — PARTIAL | lib/features/harvest/log_harvest_page.dart builds Harvest and _repository.saveHarvest | Form exists; real save/edit/reopen not exercised. | P1 | Medium |
| F076 / Harvest | Select crops from actual Designer plans — BROKEN | HarvestRepository.watchPlots reads farmers/{uid}/greenhouses; Designer saves Farmers/{uid}.greenhousePlans; LogHarvestPage uses cropLibrary/plots | Adapt saved plan/cycle IDs instead of a separate plot store. | P1 | Medium |
| F077 / Harvest | Save/reopen cloud harvest and legacy mirror — UNVERIFIED | lib/features/harvest/data/harvest_repository.dart: saveHarvest batch writes harvests and records | Verify real cloud writes, readers and error recovery. | P1 | Medium (verification) |
| F078 / Harvest | Edit/delete harvest — UNVERIFIED | lib/features/harvest/harvest_detail_page.dart; log_harvest_page.dart harvest argument; repository deleteHarvest | Verify linked sales and mirrors after edit/delete. | P1 | Medium (verification) |
| F079 / Harvest | Optional photos with checked-in Storage rules — BROKEN | lib/features/harvest/data/harvest_repository.dart: uploadPhoto uses farmers/{uid}/harvests; storage.rules only allows users/{uid}/profile | Align owner-scoped upload path/rules; test denial/size/MIME. | P1 | Medium |
| F080 / Harvest | Multiple entries linked to growing cycle — PARTIAL | lib/features/harvest/data/harvest_models.dart supports individual harvests; prediction engine groups by crop/plot | Add stable planId/cycleId and cycle-level reconciliation. | P1 | Large |
| F081 / Harvest | Prediction and actual-versus-predicted comparison — PARTIAL | lib/features/harvest/data/harvest_prediction_engine.dart: forecast/historicalAccuracy | Heuristic history replay exists; no dedicated prediction tests or prospective snapshots found. | P1 | Medium |
| F082 / Harvest | Harvest reminders save/manage — PARTIAL | lib/features/harvest/harvest_reminders.dart; repository saveReminder/deleteReminder | Native delivery not tested; browser scheduling no-op. | P1 | Medium |
| F083 / Harvest | Sales/buyers linked to harvest — PARTIAL | lib/features/harvest/harvest_detail_page.dart; repository saveBuyer/saveSale | Writes cloud then local finance; reconcile non-atomic failures and overselling races. | P1 | Medium |
| F087 / Finance | Expense tracking and cost categories — PARTIAL | lib/features/finance/finance_forms.dart; finance_store.dart expenses; finance_page.dart | UI/store exists; expense failure/edit/delete journey not specifically established. | P1 | Medium |
| F088 / Finance | Revenue/paid/pending/actual ledger profit — PARTIAL | lib/features/finance/finance_page.dart: revenue/paid/profitCard; store amount; test/features/finance/finance_store_test.dart | Revenue minus entered expenses exists; add reconciliation and complete profit fixtures. | P1 | Medium |
| F089 / Finance | Projected plan profitability — PARTIAL | lib/features/finance/finance_page.dart projected revenue/cost forecast; finance_store.dart plan | Forecast explicitly assumed; not actual earned or cash profit. | P2 | Medium |
| F090 / Finance | Finance cloud backup and multi-device restore — MISSING | lib/features/finance/finance_store.dart uses SharedPreferences greenplan.finance.v1.{owner} | Add owner-scoped durable synchronization/export/restore policy. | P1 | Large |
| F091 / Finance | Harvest-to-finance consistent source of truth — BROKEN | HarvestRepository saveHarvest/saveSale cloud write precedes local sync; FinanceStore.load reads only local preferences | Add idempotent reconciliation/outbox; ensure fresh devices rebuild ledger. | P1 | Large |
| F093 / Analytics | Yield trends and crop-wise performance — PARTIAL | lib/features/finance/finance_page.dart groups local harvest/sale records | Charts reflect local ledger only; no stable cycle linkage or cross-device reconciliation. | P1 | Medium |
| F096 / Analytics | Harvest prediction export and sharing — UNVERIFIED | lib/features/harvest/data/harvest_report_service.dart; harvest_calendar_page.dart and harvest_detail_page.dart export actions | Verify PDF data and native/browser delivery. | P2 | Medium (verification) |
| F098 / Settings and platform | Complete English/Sinhala/Tamil translations — PARTIAL | lib/features/finance/finance_page.dart; crop_library_page.dart; greenhouse_designer_module.dart contain English literals; l10n catalogs coexist | Translate all production strings and perform native-speaker review. | P2 | Large |
| F099 / Settings and platform | Privacy controls enforce policy — UI ONLY | lib/features/privacy/privacy_page.dart: toggles setState local booleans | Persist consent and enforce actual collection/service behavior. | P1 | Large |
| F100 / Settings and platform | AI language settings tile — BROKEN | lib/settings/settings_page.dart: AI language tile onTap: () {} | Open selector already available through AI language settings model. | P2 | Small |
| F101 / Settings and platform | Account deletion/retention completeness — BROKEN | lib/features/privacy/privacy_page.dart deletes lowercase farmers and user_data documents, clears whole Hive boxes; alternate AuthRepositoryImpl deletes users/Farmers | Delete all owned cloud descendants and scoped local stores safely; retain other accounts' caches. | P1 | Medium |
| F102 / Settings and platform | Farm-profile cache ownership — BROKEN | lib/core/services/offline_storage.dart: save/getFarmProfile key current; farm_profile_page.dart reads before cloud; logout does not clear it | UID-scope cache; validate owner before display and before prefill/save. | P0 | Medium |
| F103 / Settings and platform | Android compatibility — UNVERIFIED | lib/main.dart supports Android; android/app/build.gradle flavors; flutter devices detected no Android | Build production flavor and run device permission/auth/reminder tests. | P1 | Medium (verification) |
| F105 / Settings and platform | Release configuration and operational checks — PARTIAL | android/app/build.gradle release signingConfigs.debug; .github/workflows/ci.yml; lib/core/services/logger_service.dart Crashlytics TODO | Production signing, monitoring, rules integration and release acceptance. | P1 | Medium |
| F106 / Settings and platform | Analyzer validation — BROKEN | flutter analyze returned exit 1 and 670 issues; exact severity breakdown in verification report | Address diagnostics; document/enforce intended CI severity. | P2 | Medium |

## Important distinctions

- Generic Farming Calendar fertilizer activities are possible; a dedicated persistent feeding/recipe/stage schedule is missing.
- Crop history exists in Designer. What is incomplete is integrated cycle history across harvest, tasks, finance and analytics.
- Revenue, cost and local profit UI exist. Cloud ledger reconciliation, backup and distributed inventory correctness are incomplete.
- AI chat and disease request logic exist and have mock tests. Live generation and agricultural reliability were not verified; model initialization is not successful analysis.
- Five primary destinations are present and connected. The gaps concern secondary shortcuts, disconnected models and service workflows.
- No app-start failure was observed in Chrome. Android execution was unavailable, and Apple/iOS is not configured as a supported native startup platform.
- No new confirmed cosmetic defect was invented. Figma visual parity remains unverified.

Recommended first development task: resolve **P0-01** by scoping farm-profile and disease-history storage to the authenticated UID, migrating legacy cache safely, and verifying two-account offline behavior. Then enforce verification on restart and align the plan/harvest/finance data contract before adding more screens.
