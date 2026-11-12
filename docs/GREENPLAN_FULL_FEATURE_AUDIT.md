# GreenPlan full feature audit

Audit date: 2026-11-08 (Asia/Colombo). Repository: D:/GreenPlan_NSBM_MAD. Package: smart_gebere. Branch: feature/shashin-foundation-clean.

## Executive finding and evidence limits

GreenPlan contains substantive tested implementations, but the complete Plan → Build → Grow → Monitor → Harvest → Analyze → Improve journey is incomplete. Release blockers include shared-account local caches, verification enforcement gaps, disconnected plan/harvest identities, missing production fertilizer persistence, and non-atomic cloud/local finance synchronization.

This audit inspects the current dirty working tree, including untracked implementations and tests. Existing reports are historical context, not proof of current behavior. No production source changes, dependency upgrades, Firebase configuration changes, commits, pushes, merges, resets or stash operations were intentionally performed. Only the four requested reports were authored. Requested Flutter commands may regenerate build/package metadata.

GreenPlan_Chat_Copy.txt was not found by repository file search; the supplied functional checklist is the requirements baseline. Figma page 0:1 metadata was read through the connected Figma tool. No approved calendar frame was visually compared with an app screenshot, so design parity is UNVERIFIED.

106 feature acceptance groups were inspected: **36 WORKING, 28 PARTIAL, 3 UI ONLY, 15 MISSING, 13 BROKEN, 11 UNVERIFIED**. These are grouped acceptance checks, not file counts, individual buttons, or all possible product requirements.

WORKING means only the stated bounded behavior passed an appropriate existing test (or, for Chrome, observed startup). It does not extend a mock gateway test into a live Firebase claim. BROKEN can be supported by a deterministic source contract contradiction; those entries identify static evidence rather than claiming a manual reproduction. PARTIAL means useful implementation exists with a known material gap. UNVERIFIED means code exists but service/device evidence is insufficient. UI ONLY means the relevant UI has no connected required operation.

Validation: flutter pub get succeeded. flutter test --no-pub passed **305**, skipped **1**, failed **0**. flutter analyze exited **1**; follow-up severity capture found **670 diagnostics: 0 errors, 5 warnings, 665 infos**. Chrome startup reached main/Hive/connectivity/weather logs. No Android device was detected. No manual authenticated end-to-end flow was performed. See GREENPLAN_TEST_VERIFICATION_REPORT.md.

## Feature acceptance matrix

Paths are relative to the repository. A directory test reference means that its existing tests ran in the successful full suite; it does not imply full coverage of every behavior in that directory.

| Module | Feature | Status | Evidence | Missing Work | Priority |
|---|---|---|---|---|---|
| Authentication | F001: Splash and language actions | WORKING | lib/splash/splash_screen.dart; test/features/chamoth/presentation/pages/splash_welcome_page_test.dart | Retain tested routes. | P2 |
| Authentication | F002: Three-screen onboarding journey | BROKEN | lib/onboarding/onboarding_page.dart defines five items; no production caller found; splash opens signup/login directly | Agree three pages and connect first-run routing. | P2 |
| Authentication | F003: Registration form validation and duplicate-submit guard | WORKING | lib/auth/signup/sign_up.dart; test/features/chamoth/presentation/pages/signup_page_test.dart | Retain tested form behavior. | P1 |
| Authentication | F004: Live account and profile creation | UNVERIFIED | lib/auth/signup/registration_service.dart: register/_ensureProfile writes user_data/{uid}; UI tests inject service | Verify live creation, partial failure and retry. | P1 |
| Authentication | F005: Login form and return to gated root | WORKING | lib/auth/login/login.dart; test/features/chamoth/presentation/pages/login_page_test.dart | Retain mocked gateway coverage. | P1 |
| Authentication | F006: Live Firebase login and persistent session | UNVERIFIED | lib/auth/login/login.dart: FirebaseLoginAuthGateway; lib/stream/stream_provider.dart | Verify login and cold restart with a test account. | P1 |
| Authentication | F007: Email challenge and phone verification UI | PARTIAL | lib/auth/verification/signup_verification_page.dart; test/auth/verification/signup_verification_page_test.dart; test/auth/phone_verification/verify_otp_page_test.dart | Live email/SMS delivery and provider linking remain untested. | P1 |
| Authentication | F008: Verification enforcement after restart/retry | BROKEN | lib/stream/stream_provider.dart: UserModel omits verification; lib/auth/signup/registration_service.dart: retry calls complete | Persist provider-backed verification policy and recheck before Home. | P1 |
| Authentication | F009: Forgot-password request UI | WORKING | lib/auth/login/login.dart; test/features/chamoth/presentation/pages/login_page_test.dart: sends a password reset email | Delivery/link redemption not included in this verified unit. | P1 |
| Authentication | F010: Google Sign-In | MISSING | lib/auth/login/login.dart; lib/auth/signup/sign_up.dart; no Google auth provider/sign-in implementation found | Add provider flow and platform configuration. | P2 |
| Authentication | F011: Apple Sign-In | MISSING | lib/main.dart excludes iOS; no Apple provider/sign-in implementation found | Define supported platforms and implement Apple auth when applicable. | P2 |
| Authentication | F012: Login loading and account-created success | PARTIAL | lib/auth/login/login.dart has inline progress; lib/Loading/loading.dart is used by crop suggestions; verification flow returns Login | Inline loading works; no dedicated creation-success destination found. | P2 |
| Authentication | F013: Auth-state logout transition | WORKING | lib/stream/stream_provider.dart; test/features/chamoth/stream/auth_session_gate_test.dart | Verify protected pushed routes and caches on device logout. | P1 |
| Authentication | F014: Personal profile edit/photo integration | PARTIAL | lib/features/personal_profile/personal_profile.dart; edit_personal_profile_page.dart; cloudinary_profile_photo_repository.dart; test/features/personal_profile/ | Gateway/widget coverage passes; external photo worker and live profile writes unverified. | P1 |
| Home | F015: Authenticated details and stat derivation | WORKING | lib/Home/dashboard_summary.dart; test/Home/dashboard_summary_test.dart; dashboard_records_test.dart | Counts use embedded crops/tasks, not all designer cycles. | P2 |
| Home | F016: Live dashboard refresh across all data sources | PARTIAL | lib/Home/Home.dart: _loadDashboardData/_onAuthChanged; lib/Home/dashboard_summary.dart | Summary loaded on account change/retry; reconcile with designer plans and post-create refresh. | P1 |
| Home | F017: Weather display and live retrieval | PARTIAL | lib/Home/Home.dart; lib/core/services/weather_service.dart; Chrome log: fetched and cached new weather data | No assertions of location accuracy, cache freshness or UI values. | P2 |
| Home | F018: Existing quick-action dispatch | WORKING | lib/Home/Home.dart: _buildQuickActionsRow; test/Home/home_feature_sections_test.dart | Destination service success is assessed separately. | P2 |
| Home | F019: New Plan Home shortcut | BROKEN | lib/Home/widgets/home_feature_sections.dart: homeFeatureEntries disables New Plan; Home.dart _openHomeFeature returns | Connect existing Designer creation rather than duplicate it. | P1 |
| Home | F020: Created tasks and expected events | PARTIAL | lib/Home/created_task.dart; lib/Home/expected_event.dart; test/Home/dashboard_records_test.dart | Mocked data tested; full creation-to-reload flow remains unverified. | P1 |
| Home | F021: Notification inbox read state/filter/navigation | WORKING | lib/features/notifications/notification_inbox.dart; notifications_page.dart; test/Home/notifications_test.dart | In-app notices only; delivery assessed separately. | P2 |
| Home | F022: Profile/settings navigation | PARTIAL | lib/Home/Home.dart: _buildProfilePage/_openDestination; reference_dashboard.dart onSettings | Destinations exist; no live complete profile journey performed. | P2 |
| Home | F023: Dashboard responsive layout | WORKING | lib/Home/widgets/reference_dashboard.dart; test/Home/reference_dashboard_test.dart | Widget viewport coverage; no browser visual acceptance. | P2 |
| Designer | F024: Landing/create-to-dashboard flow | WORKING | lib/features/greenhouse_designer/presentation/greenhouse_designer_module.dart; test/features/greenhouse_designer/greenhouse_designer_flow_test.dart | Test uses injected repository; live service separate. | P1 |
| Designer | F025: Measurement validation and gross area | WORKING | lib/features/greenhouse_designer/domain/greenhouse_plan.dart; test/features/greenhouse_designer/greenhouse_plan_test.dart | Gross area is not usable growing area. | P1 |
| Designer | F026: Rows/columns/tiers product and spacing inputs | WORKING | lib/features/greenhouse_designer/domain/greenhouse_plan.dart: GreenhouseLayout; test/features/greenhouse_designer/greenhouse_plan_test.dart | Verified product only; feasibility separate. | P1 |
| Designer | F027: Layout fits physical greenhouse dimensions | BROKEN | lib/features/greenhouse_designer/domain/greenhouse_plan.dart: validatePlan/validateLayout do not compare footprint to dimensions | Add aisle, edge, spacing and tier-clearance constraints. | P1 |
| Designer | F028: Usable growing area/capacity optimization | MISSING | lib/features/greenhouse_designer/domain/greenhouse_plan.dart has gross area and configured count only | Compute usable area after excluded space and derive feasible capacity. | P1 |
| Designer | F029: Irrigation selection and drip estimate | WORKING | lib/features/greenhouse_designer/domain/greenhouse_estimates.dart; test/features/greenhouse_designer/greenhouse_plan_test.dart | Sprinkler intentionally unquantified pending hydraulic inputs. | P2 |
| Designer | F030: BOM quantity arithmetic | WORKING | lib/features/greenhouse_designer/domain/greenhouse_estimates.dart; test/features/greenhouse_designer/greenhouse_plan_test.dart | Planning assumptions require supplier validation. | P1 |
| Designer | F031: Real cost estimation | MISSING | lib/features/greenhouse_designer/presentation/greenhouse_materials_page.dart explicitly has no supplier pricing; separate legacy BOM uses fixed amounts | Add dated unit prices/currency, quote source and totals. | P1 |
| Designer | F032: Explicit Save as Draft | MISSING | lib/features/greenhouse_designer/domain/greenhouse_plan.dart and presentation module contain no draft lifecycle | Persist incomplete drafts with relaxed validation. | P1 |
| Designer | F033: Saved-plan round-trip/merge and owner validation | WORKING | lib/features/greenhouse_designer/data/greenhouse_plan_repository.dart; test/features/greenhouse_designer/greenhouse_plan_repository_test.dart | Fake Firestore plus injected local store; deployed rules separate. | P1 |
| Designer | F034: My Plans search/filter/sort/reopen | WORKING | lib/features/greenhouse_designer/presentation/my_greenhouses_page.dart; test/features/greenhouse_designer/my_greenhouses_page_test.dart; greenhouse_collection_test.dart | Retain working list. | P2 |
| Designer | F035: Live cloud save/offline reconciliation | UNVERIFIED | lib/features/greenhouse_designer/data/greenhouse_plan_repository.dart; module _retrySync | Verify real permission/network failure and multi-device conflicts. | P1 |
| Designer | F036: Edit existing design/location/materials | PARTIAL | lib/features/greenhouse_designer/presentation/greenhouse_designer_module.dart callbacks; greenhouse_materials_page.dart | No full edit/reload runtime journey; save failure can still return dashboard. | P1 |
| Designer | F037: Delete greenhouse plan | MISSING | lib/features/greenhouse_designer/data/greenhouse_plan_repository.dart only loadPlans/savePlan; no delete route in module | Add owner-scoped delete with offline tombstones. | P1 |
| Designer | F038: Templates | MISSING | lib/features/greenhouse_designer/presentation/greenhouse_designer_module.dart overview has create/list only | Add reviewed templates that populate existing setup. | P2 |
| Designer | F039: Plan-created success destination | PARTIAL | lib/features/greenhouse_designer/presentation/greenhouse_designer_module.dart: _savePlanAndReturn | Dashboard return exists; explicit success and failure-safe transition absent. | P2 |
| Designer | F040: Alternate designer/BOM | UI ONLY | lib/features/designer/greenhouse_designer.dart: _showCalculatingMessage; lib/features/bill_of_materials/bill_of_materials_page.dart: fixed _sections | Disconnected from primary Designer; consolidate after migration review. | P2 |
| Crop Management | F041: Crop library search/details/custom crops | PARTIAL | lib/features/crop_library/crop_library_page.dart; lib/features/harvest/data/harvest_repository.dart: saveCustomCrop | Persistent implementation exists; live CRUD not exercised. | P1 |
| Crop Management | F042: Library selection into plan | PARTIAL | lib/features/greenhouse_designer/presentation/greenhouse_design_page.dart; lib/features/crop_library/crop_library_page.dart onCropSelected | Selection wired; custom duration and consistent IDs need verification. | P1 |
| Crop Management | F043: Crop recommendation accuracy/input provenance | PARTIAL | lib/features/crop_recommendation/crop_recommendation_page.dart: _recommendations scores four crops using temperature/humidity, defaults 24/65 | Label fallback inputs and use size/season if advertised. | P2 |
| Crop Management | F044: Time-based progress and expected date arithmetic | WORKING | lib/features/greenhouse_designer/domain/greenhouse_estimates.dart; greenhouse_plan.dart; test/features/greenhouse_designer/greenhouse_plan_test.dart | Elapsed time is not observed crop health or growth. | P2 |
| Crop Management | F045: Multiple cycles/history lifecycle | PARTIAL | lib/features/greenhouse_designer/presentation/greenhouse_design_page.dart: archives previous crop into cropHistory | History exists, but harvests/finance lack cycle linkage. | P1 |
| Crop Management | F046: Agronomic growth stages | MISSING | lib/features/greenhouse_designer/domain/greenhouse_plan.dart: cycle name/date/duration/endedAt only | Model stage transitions and observations. | P2 |
| Crop Management | F047: Planting Log/Growth Calendar shortcuts | UI ONLY | lib/Home/widgets/home_feature_sections.dart disabled entries; main FarmingCalendarPage does exist | Route existing calendar/history where appropriate. | P2 |
| Calendar | F048: Main calendar month/date/filter rendering | WORKING | lib/features/farming_calendar/farming_calendar_page.dart; test/features/farming_calendar/farming_calendar_page_test.dart | Month, date, marker and category behavior tested. | P2 |
| Calendar | F049: Growth/fertilizer/harvest/reminder projection | WORKING | lib/features/farming_calendar/farming_activity.dart; test/features/farming_calendar/farming_activity_test.dart | Source adapters covered, not field-level agricultural correctness. | P1 |
| Calendar | F050: Add Activity validation/save dispatch | WORKING | lib/features/farming_calendar/add_farming_activity_form.dart; test/features/farming_calendar/farming_calendar_page_test.dart | Injected gateway verifies single save. | P1 |
| Calendar | F051: Task completion persistence adapter | WORKING | lib/features/farming_calendar/farming_calendar_gateway.dart: setCompleted transaction; test/features/farming_calendar/farming_calendar_gateway_test.dart | Fake Firestore verifies original schedule update. | P1 |
| Calendar | F052: Upcoming activities and empty/error states | WORKING | lib/features/farming_calendar/farming_calendar_page.dart; test/features/farming_calendar/farming_calendar_page_test.dart | Retain covered UI. | P2 |
| Calendar | F053: Edit main-calendar activity | MISSING | lib/features/farming_calendar/farming_calendar_page.dart: _details offers complete/source navigation; gateway has no edit UI | Add edit form using existing reminder save API. | P1 |
| Calendar | F054: Delete main-calendar activity | MISSING | lib/features/farming_calendar/farming_calendar_gateway.dart has watch/save/setCompleted only | Connect deletion to reminder/source semantics. | P1 |
| Calendar | F055: Live user-specific save/reload | UNVERIFIED | lib/features/farming_calendar/farming_calendar_gateway.dart: Farmers document and farmers subcollections | Run two-account cloud save/reload and ownership tests. | P1 |
| Calendar | F056: Native reminder delivery lifecycle | UNVERIFIED | lib/features/harvest/data/harvest_notification_service.dart; farming_calendar_page.dart: _add/_complete | Verify permissions, timezone, reboot, logout cancellation and reopening reminders. | P1 |
| Calendar | F057: Chrome background reminder delivery | MISSING | lib/features/harvest/data/harvest_notification_service.dart: schedule returns on kIsWeb | Design browser reminder delivery; in-app inbox already exists. | P2 |
| Calendar | F058: Approved Figma calendar visual parity | UNVERIFIED | Figma file iqIOTmQMWk1Ce5jVh26cfT page 0:1 metadata accessible; no frame screenshot comparison performed | Identify approved calendar frame and perform visual acceptance. | P2 |
| Fertilizer | F059: Water/fertilizer/batch arithmetic | WORKING | lib/features/growing_operations/domain/fertilizer_mix_calculation.dart; test/features/growing_operations/fertilizer_mix_calculation_test.dart | 288 x 250 ml = 72 L, at 2 g/L = 144 g; tested. | P1 |
| Fertilizer | F060: Calculator input interactions/checklist | WORKING | lib/features/growing_operations/presentation/fertilizer_mix_calculator_page.dart; test/features/growing_operations/fertilizer_mix_calculator_page_test.dart | Checklist is not a persisted feeding schedule. | P2 |
| Fertilizer | F061: Production recipe save/reopen/edit/delete | BROKEN | Home.dart and advisor_feature_routes.dart construct FertilizerMixCalculatorPage without recipeRepository; _saveRecipe returns if null | Inject durable owner-scoped repository and saved recipe CRUD. | P1 |
| Fertilizer | F062: Multiple feedings and stage-based schedule | MISSING | lib/Home/widgets/home_feature_sections.dart disables fertilizerSchedule; no production feeding repository found | Build feeding records linked to cycle and calendar. | P1 |
| Fertilizer | F063: Greenhouse-derived plant counts | MISSING | lib/features/growing_operations/presentation/fertilizer_mix_calculator_page.dart accepts initialValues but production callers provide none | Select greenhouse/cycle and prefill confirmed counts. | P1 |
| Fertilizer | F064: Supplies inventory integration | MISSING | lib/Home/widgets/home_feature_sections.dart disables inventory | Add stock units, consumption and low-stock events. | P2 |
| Fertilizer | F065: Watering records and irrigation scheduling | PARTIAL | lib/features/farm_records/farm_records_page.dart; designer activities; generic calendar categories | Generic records exist; no complete irrigation plan/feeding linkage. | P1 |
| AI | F066: Chat send/reply and account-switch protection | WORKING | lib/features/ai_doctor/ai_crop_doctor_page.dart; test/features/ai_doctor/ai_crop_doctor_page_test.dart | Injected response gateway; real API generation separate. | P1 |
| AI | F067: English/Sinhala/Tamil language selection | WORKING | lib/features/ai_doctor/ai_crop_doctor_page.dart; test/features/ai_doctor/ai_crop_doctor_page_test.dart | Selection/persistence tested; output fluency not established. | P2 |
| AI | F068: Camera/gallery attachment UX | PARTIAL | lib/features/ai_doctor/ai_crop_doctor_page.dart; lib/Disease_page/DiseaseDetection.dart; test/features/ai_doctor/ai_crop_doctor_page_test.dart | Choice controls tested; real picker permissions/upload not performed. | P1 |
| AI | F069: Disease request/MIME/retry/error contracts | WORKING | lib/core/services/disease_analysis_service.dart; test/features/disease_detection/disease_analysis_service_test.dart | Mock HTTP tests only; not confirmation of diagnosis. | P1 |
| AI | F070: Live disease and chat generation | UNVERIFIED | test/features/disease_detection/disease_analysis_live_test.dart skipped unless RUN_LIVE_DISEASE_TEST; Chrome model initialization log only | Exercise configured models and failure cases without claiming confirmed disease. | P1 |
| AI | F071: Uncertainty and crop-care safety | PARTIAL | lib/core/services/disease_analysis_service.dart prompt; ai_reliability.dart; greenhouse_designer_module.dart scan activity disclaimer | Prompt guardrails exist; evaluate actual outputs and local agronomy. | P1 |
| AI | F072: Private per-account scan history | BROKEN | lib/Disease_page/DiseaseDetection.dart: _historyKey = detection_history; SharedPreferences load/save have no UID | Migrate to per-owner history and clear visible state on account change. | P0 |
| AI | F073: Production API configuration/security | PARTIAL | lib/main.dart loads .env; pubspec.yaml bundles .env; ai_crop_doctor_page.dart/disease_analysis_service.dart call service from client | Validate key restrictions; move sensitive quota-bearing calls behind authenticated proxy. | P1 |
| Harvest | F074: Calendar/history/prediction/detail screen rendering | WORKING | lib/features/harvest/harvest_calendar_page.dart; test/features/harvest/harvest_pages_test.dart | Rendering verified; saves are not established by these tests. | P2 |
| Harvest | F075: Weight/date/quality/crates/notes entry | PARTIAL | lib/features/harvest/log_harvest_page.dart builds Harvest and _repository.saveHarvest | Form exists; real save/edit/reopen not exercised. | P1 |
| Harvest | F076: Select crops from actual Designer plans | BROKEN | HarvestRepository.watchPlots reads farmers/{uid}/greenhouses; Designer saves Farmers/{uid}.greenhousePlans; LogHarvestPage uses cropLibrary/plots | Adapt saved plan/cycle IDs instead of a separate plot store. | P1 |
| Harvest | F077: Save/reopen cloud harvest and legacy mirror | UNVERIFIED | lib/features/harvest/data/harvest_repository.dart: saveHarvest batch writes harvests and records | Verify real cloud writes, readers and error recovery. | P1 |
| Harvest | F078: Edit/delete harvest | UNVERIFIED | lib/features/harvest/harvest_detail_page.dart; log_harvest_page.dart harvest argument; repository deleteHarvest | Verify linked sales and mirrors after edit/delete. | P1 |
| Harvest | F079: Optional photos with checked-in Storage rules | BROKEN | lib/features/harvest/data/harvest_repository.dart: uploadPhoto uses farmers/{uid}/harvests; storage.rules only allows users/{uid}/profile | Align owner-scoped upload path/rules; test denial/size/MIME. | P1 |
| Harvest | F080: Multiple entries linked to growing cycle | PARTIAL | lib/features/harvest/data/harvest_models.dart supports individual harvests; prediction engine groups by crop/plot | Add stable planId/cycleId and cycle-level reconciliation. | P1 |
| Harvest | F081: Prediction and actual-versus-predicted comparison | PARTIAL | lib/features/harvest/data/harvest_prediction_engine.dart: forecast/historicalAccuracy | Heuristic history replay exists; no dedicated prediction tests or prospective snapshots found. | P1 |
| Harvest | F082: Harvest reminders save/manage | PARTIAL | lib/features/harvest/harvest_reminders.dart; repository saveReminder/deleteReminder | Native delivery not tested; browser scheduling no-op. | P1 |
| Harvest | F083: Sales/buyers linked to harvest | PARTIAL | lib/features/harvest/harvest_detail_page.dart; repository saveBuyer/saveSale | Writes cloud then local finance; reconcile non-atomic failures and overselling races. | P1 |
| Finance | F084: Local account-scoped ledger persistence | WORKING | lib/features/finance/finance_store.dart; test/features/finance/finance_store_test.dart: survives reload and isolated by account | Device-local scope only; no cloud sync implied. | P1 |
| Finance | F085: Buyer and sale forms including edit | WORKING | lib/features/finance/finance_forms.dart; test/features/finance/finance_ui_test.dart | Local form behavior verified. | P1 |
| Finance | F086: Oversell/invalid-value/draft guards | WORKING | lib/features/finance/finance_store.dart; test/features/finance/finance_store_test.dart | Guards apply per local ledger, not distributed cloud concurrency. | P1 |
| Finance | F087: Expense tracking and cost categories | PARTIAL | lib/features/finance/finance_forms.dart; finance_store.dart expenses; finance_page.dart | UI/store exists; expense failure/edit/delete journey not specifically established. | P1 |
| Finance | F088: Revenue/paid/pending/actual ledger profit | PARTIAL | lib/features/finance/finance_page.dart: revenue/paid/profitCard; store amount; test/features/finance/finance_store_test.dart | Revenue minus entered expenses exists; add reconciliation and complete profit fixtures. | P1 |
| Finance | F089: Projected plan profitability | PARTIAL | lib/features/finance/finance_page.dart projected revenue/cost forecast; finance_store.dart plan | Forecast explicitly assumed; not actual earned or cash profit. | P2 |
| Finance | F090: Finance cloud backup and multi-device restore | MISSING | lib/features/finance/finance_store.dart uses SharedPreferences greenplan.finance.v1.{owner} | Add owner-scoped durable synchronization/export/restore policy. | P1 |
| Finance | F091: Harvest-to-finance consistent source of truth | BROKEN | HarvestRepository saveHarvest/saveSale cloud write precedes local sync; FinanceStore.load reads only local preferences | Add idempotent reconciliation/outbox; ensure fresh devices rebuild ledger. | P1 |
| Analytics | F092: Primary Analytics destination | WORKING | lib/Home/Home.dart: _buildAnalyticsPage returns FinancePage(embedded:true,dashboardOnly:true); test/features/finance/finance_ui_test.dart | Navigation/rendering verified independently of data completeness. | P2 |
| Analytics | F093: Yield trends and crop-wise performance | PARTIAL | lib/features/finance/finance_page.dart groups local harvest/sale records | Charts reflect local ledger only; no stable cycle linkage or cross-device reconciliation. | P1 |
| Analytics | F094: Date/period filters | WORKING | lib/features/finance/finance_store.dart: between; test/features/finance/finance_store_test.dart; finance_ui_test.dart | Boundary/draft behavior covered. | P2 |
| Analytics | F095: PDF report generation | WORKING | lib/features/finance/finance_export.dart; test/features/finance/finance_store_test.dart: PDF cross-reference/pagination | OS share/download/print interaction not performed. | P2 |
| Analytics | F096: Harvest prediction export and sharing | UNVERIFIED | lib/features/harvest/data/harvest_report_service.dart; harvest_calendar_page.dart and harvest_detail_page.dart export actions | Verify PDF data and native/browser delivery. | P2 |
| Settings and platform | F097: Locale switching and persistence | WORKING | lib/settings/app_settings.dart; test/settings/app_settings_test.dart; test/l10n/app_localizations_test.dart | Language state/catalog contracts tested. | P2 |
| Settings and platform | F098: Complete English/Sinhala/Tamil translations | PARTIAL | lib/features/finance/finance_page.dart; crop_library_page.dart; greenhouse_designer_module.dart contain English literals; l10n catalogs coexist | Translate all production strings and perform native-speaker review. | P2 |
| Settings and platform | F099: Privacy controls enforce policy | UI ONLY | lib/features/privacy/privacy_page.dart: toggles setState local booleans | Persist consent and enforce actual collection/service behavior. | P1 |
| Settings and platform | F100: AI language settings tile | BROKEN | lib/settings/settings_page.dart: AI language tile onTap: () {} | Open selector already available through AI language settings model. | P2 |
| Settings and platform | F101: Account deletion/retention completeness | BROKEN | lib/features/privacy/privacy_page.dart deletes lowercase farmers and user_data documents, clears whole Hive boxes; alternate AuthRepositoryImpl deletes users/Farmers | Delete all owned cloud descendants and scoped local stores safely; retain other accounts' caches. | P1 |
| Settings and platform | F102: Farm-profile cache ownership | BROKEN | lib/core/services/offline_storage.dart: save/getFarmProfile key current; farm_profile_page.dart reads before cloud; logout does not clear it | UID-scope cache; validate owner before display and before prefill/save. | P0 |
| Settings and platform | F103: Android compatibility | UNVERIFIED | lib/main.dart supports Android; android/app/build.gradle flavors; flutter devices detected no Android | Build production flavor and run device permission/auth/reminder tests. | P1 |
| Settings and platform | F104: Chrome startup | WORKING | flutter run -d chrome --no-pub --web-port=7358 connected debug service, ran main and initialized Hive/connectivity/weather | Startup logs only; authenticated manual journeys not performed. | P1 |
| Settings and platform | F105: Release configuration and operational checks | PARTIAL | android/app/build.gradle release signingConfigs.debug; .github/workflows/ci.yml; lib/core/services/logger_service.dart Crashlytics TODO | Production signing, monitoring, rules integration and release acceptance. | P1 |
| Settings and platform | F106: Analyzer validation | BROKEN | flutter analyze returned exit 1 and 670 issues; exact severity breakdown in verification report | Address diagnostics; document/enforce intended CI severity. | P2 |

## Completion methodology

No defensible production-completion percentage can be inferred from the existing evidence. Authentication, Home, Designer, Crop Management, Calendar, Fertilizer, AI, Harvest, Finance and Analytics functional completion are all **unknown** until acceptance criteria are weighted and live journeys are exercised. Finance and Analytics are reported separately even though they share a UI/store. Settings/platform checks are additional scope.

The table below provides reproducible evidence counts instead of guessed percentages. All 106 groups have an assessment; 88/106 (83.0%) have some source implementation or UI (everything except MISSING and UI ONLY), but this includes broken and unverified code and is only an implementation-presence indicator. 36/106 (34.0%) have their specifically scoped behavior verified. Neither ratio is overall functional completion, a test coverage percentage, or a release-readiness score. Partial checks are not assigned arbitrary fractional credit.

| Module | Inspected | Working | Partial | UI only | Missing | Broken | Unverified | Completion |
|---|---:|---:|---:|---:|---:|---:|---:|---|
| Authentication | 14 | 5 | 3 | 0 | 2 | 2 | 2 | Unknown |
| Home | 9 | 4 | 4 | 0 | 0 | 1 | 0 | Unknown |
| Designer | 17 | 7 | 2 | 1 | 5 | 1 | 1 | Unknown |
| Crop Management | 7 | 1 | 4 | 1 | 1 | 0 | 0 | Unknown |
| Calendar | 11 | 5 | 0 | 0 | 3 | 0 | 3 | Unknown |
| Fertilizer | 7 | 2 | 1 | 0 | 3 | 1 | 0 | Unknown |
| AI | 8 | 3 | 3 | 0 | 0 | 1 | 1 | Unknown |
| Harvest | 10 | 1 | 5 | 0 | 0 | 2 | 2 | Unknown |
| Finance | 8 | 3 | 3 | 0 | 1 | 1 | 0 | Unknown |
| Analytics | 5 | 3 | 1 | 0 | 0 | 0 | 1 | Unknown |
| Settings and platform | 10 | 2 | 2 | 1 | 0 | 4 | 1 | Unknown |

Overall functional completion: **unknown**. Implementation presence is uneven, and many tests deliberately inject repositories/services. Passing widgets are useful evidence but cannot establish live access rules, native permissions, biological accuracy, multi-device persistence or financial reconciliation.

## Entry points and architecture

- lib/main.dart calls initializeGreenPlan(productionEnvironmentConfig), validates configuration, loads service settings, initializes Firebase/Hive/AppSettings/connectivity, then opens StreamProviderClass. Startup catches errors and shows StartupFailureApp. Native platforms other than Android deliberately show UnsupportedFirebasePlatformApp.
- lib/main_dev.dart and lib/main_staging.dart are environment entry points, not alternate functional implementations. Their environments need their own approved Firebase settings.
- lib/stream/stream_provider.dart maps Firebase authStateChanges to UserModel and AuthSessionGate. Signed out opens SplashScreen; signed in opens Home_Screen. RegistrationReadiness temporarily holds new users, but that in-memory state does not enforce verification on a cold start.
- lib/Home/Home.dart is the authenticated shell. The five primary items are exactly Home, Designer, AI Bot, Calendar, Analytics. The desktop navigation in lib/core/widgets/green_plan_navigation.dart uses the same five definitions.
- lib/main_ui_preview.dart explicitly injects preview services and does not initialize Firebase. lib/finance_preview.dart, lib/analytics_preview.dart and lib/growing_operations/fertilizer_mix_calculator_preview.dart are preview entry points, not production verification evidence.
- lib/features/auth/data/repositories/auth_repository_impl.dart has its own users/Farmers registration/deletion path; production signup/login use FirebaseRegistrationService/FirebaseLoginAuthGateway directly. No construction of AuthRepositoryImpl was found in lib beyond its definition. Usecase mock tests do not verify canonical signup.
- lib/features/designer/greenhouse_designer.dart and lib/features/bill_of_materials/bill_of_materials_page.dart form an alternate UI path with a snackbar Calculate action and fixed material prices; Home uses the separate greenhouse_designer module. Do not merge these concepts by assuming their functionality is interchangeable.
- lib/onboarding/onboarding_page.dart has five pages and no production caller found. Splash Get Started opens SignupPage directly. lib/Loading/loading.dart is used by task_management/list_suggestion.dart, not as a dedicated login loading route.
- Current business data is split across user_data, users, uppercase Farmers and lowercase farmers. This is an integration issue, not merely capitalization style.

## Primary routes, visible actions and persistence

All destinations below exist in source. “Exists” is not a claim that remote operations succeeded.

| Source/widget/control | Handler/destination or action | Persistence/verification |
|---|---|---|
| SplashScreen language pills / Get Started / Log In | AppSettings.setLocale / SignupPage / LoginPage | Splash widget tests passed; locale tests passed. |
| SignupPage submit / consent / country / login | _handleSignup → FirebaseRegistrationService → SignupVerificationPage; country picker; LoginPage | Validation/mock submission tests pass; real account creation unverified. |
| LoginPage login / eye / remember / forgot / signup / back | _signIn; obscure toggle; email-only store; reset dialog → sendPasswordResetEmail; SignupPage; maybePop | Gateway UI behavior tested; no actual email redemption. |
| SignupVerificationPage send/check email / phone | Firebase email challenge, reload check; VerifyOtpPage; sign out then LoginPage | Fake gateway tests pass; restart enforcement broken. |
| Home_Screen primary index 0 | ReferenceDashboard | Tests cover layout, summaries and dispatch. |
| Home_Screen primary index 1 | GreenhouseDesignerModule(ownerUid) | Setup/location/design → save → dashboard; fake repository flow passed. |
| Home_Screen primary index 2 | AICropDoctorPage | Mock chat, account-switch and tool dispatch tests passed. |
| Home_Screen primary index 3 | FarmingCalendarPage(ownerUid) | Projection and completion gateway tests passed. |
| Home_Screen primary index 4 | FinancePage(embedded:true,dashboardOnly:true) | Uses account-scoped local ledger, not Firestore analytics aggregation. |
| ReferenceDashboard hamburger / bell / avatar / weather / Create Task / crops / analytics | Drawer / NotificationsPage / settings-profile page / WeatherAdvisorPage / AgriculturePage / embedded-crop list / primary index 4 | Main callbacks wired in Home.dart; no complete runtime flow performed. |
| Home original actions Crops / Disease / Prices / Weather / Knowledge / AI Doctor / Yield / Field Map | CropLibraryPage / disease.ImageAnalyzer / MarketPricesPage / WeatherAdvisorPage / KnowledgeBasePage / index 2 / YieldPredictionPage / FieldMappingPage | Existing-action dispatch tests pass; live service destinations remain partially verified. |
| Expanded Home My Greenhouses / Mix / Income / Costs / Advisor / Library / Harvest Calendar / Log Harvest | MyGreenhousesPage.forOwner / FertilizerMixCalculatorPage / IncomeTrackerPage / CostAnalysisPage / CropRecommendationPage / CropLibraryPage / HarvestCalendarPage / LogHarvestPage | List selection tested; mix repository null; finance local only; harvest cloud unverified. |
| Expanded Home New Plan / Fertilizer Schedule / Inventory / Planting Log / Growth Calendar | Disabled cards; _openHomeFeature returns | No action/persistence. New Plan is stale because Designer already creates plans. |
| HomeQuickActions Show all / Show less | _showAll local state | Accessible disabled cards and dispatch tested. |
| Designer overview Create / plan card / Retry / Retry sync | setup / selected plan dashboard / loadPlans / savePlan | Local + Farmers.{uid}.greenhousePlans; repository fake tests pass. |
| Designer setup/location/design Back / Continue / crop / irrigation / counts | Internal _GreenhouseDesignerView transitions; crop dialog/library callback; layout fields | Save on design Continue; not draft save. Physical fit not validated. |
| Designer dashboard Edit design/location / Materials / scan / add activity | Design/location views / GreenhouseMaterialsPage / disease.ImageAnalyzer / append GreenhouseActivity | Existing savePlan path; scan history integration advisory only. |
| GreenhouseMaterialsPage quantity/selection / Save | Update selected material quantities and callback to module | Planning quantities only; no supplier unit prices. |
| MyGreenhousesPage search / filters / sort / Create / select | Collection helpers / existing Designer openCreateFlow / initialPlanId | Widget and helper tests passed; no delete action found. |
| FarmingCalendarPage previous/next/month/date/filter | _changeMonth/_chooseMonth/_select/filter state | Widget behavior verified with fixture data. |
| Calendar category links Growth / Fertilizer / Harvest | Home callbacks open crop list / mix calculator / HarvestCalendarPage | They navigate to feature screens as well as calendar filtering; no dedicated fertilizer scheduler. |
| Calendar Add Activity / Save / Cancel | Bottom sheet → _gateway.save; cancel closes | Fake gateway single-save test passed; live cloud unverified. |
| Calendar activity details Complete/Reopen / Open source | _complete → gateway.setCompleted; LogHarvestPage/HarvestCalendarPage/FarmRecordsPage/Designer | Fake Firestore transactional completion passed; no main-calendar Edit/Delete controls. |
| Fertilizer calculator product/slider/inputs / Start mixing / Save | Recalculate / FertilizerMixChecklistPage / _saveRecipe | Arithmetic/checklist tests pass; production Save cannot persist without repository. |
| AI chips/prompts/send/cancel/image/tool cards | Update language, _sendMessage, cancel response, camera/gallery, advisorFeaturePage mapping | Mock response tests pass; image choice UX tested, physical picker not tested. |
| AI cropHealth / disease / irrigation tools | Photo chooser / ImageAnalyzer / mix calculator | Irrigation label does not provide irrigation scheduling; mix lacks durable recipe store. |
| Disease gallery/camera / analyze / history/clear/delete | File/image picker; DiseaseAnalysisService; shared detection_history preference | Mock request tests pass; account isolation broken; live test skipped. |
| Harvest calendar date/filter/add/checklist/prediction/reminder/export | Date/filter state, LogHarvestPage, saveChecklistItem, forecast page, reminder dialog, report service | Screen render tests only; live save/reload/export delivery not tested. |
| LogHarvestPage crop/greenhouse/date/time/grade/photo/Save | Repository cropLibrary and greenhouses streams; uploadPhoto then saveHarvest | Save has cloud + legacy mirror + local finance; Storage rule mismatch; designer plans not adapter input. |
| HarvestDetail edit/delete/buyer/sale/export | LogHarvestPage(harvest); deleteHarvest; saveBuyer; saveSale; report | Methods exist; lifecycle and concurrent cloud sales unverified. |
| Finance forms Save/edit/Delete/Mark paid / demo / import/export / period | FinanceStore.commit/saveSale/saveBuyer; demo safeguards; local file export/import | Tested local store/forms/date boundaries/PDF structure; cloud sync missing; OS file interactions unverified. |
| Settings language / profile / privacy / logout / AI language / app version / support | AppSettings / edit profile / PrivacyPage / Firebase signOut / empty callback / informational empty callback / coming-soon notices | Language tested; AI language tile broken; app version no-op is informational. |
| Privacy toggles / Delete account | setState booleans / reauthenticate and delete selected documents + clear Hive boxes | Toggles not enforced policy; deletion incomplete and can clear other accounts' cached plans. |
| CropDetailPage back control | lib/Home/cropdetailpage.dart: empty onPressed at line 146 | No-op back control; system navigation may still work. |

The appendix below lists **397 callback declarations** found in the selected main/auth/Designer/calendar/AI/harvest/finance/settings widgets and task routes. This is a source-location index, not 397 distinct user buttons or passed tests: it includes switches, delegated handlers, repeated widgets and previews/onboarding. Handler destinations are traced above and in the feature matrix; anonymous multiline closures require reading the surrounding source. Conditional availability and actual persistence are explicitly bounded by the verification report. Auxiliary destinations outside this index (weather, library, field map, recommendations) were assessed at integration level rather than exhaustively manually exercised.

## Data ownership, calculations and consistency

| Store | Current writer/reader | Consequence |
|---|---|---|
| user_data/{uid} | FirebaseRegistrationService; personal profile | Canonical profile differs from alternate auth repository's users collection. |
| Farmers/{uid}.crops / fields | Task planning/scheduling, dashboard, crop details, calendar | Separate from Designer activeCrop/cropHistory; counts can disagree. |
| Farmers/{uid}.greenhousePlans | GreenhousePlanRepository; Designer/My Plans; calendar projection | Owner checked; whole array document can grow and conflicts need review. |
| farmers/{uid}/greenhouses | HarvestRepository watchPlots/savePlot | Does not automatically include the Designer array plans. |
| farmers/{uid}/harvests + records | HarvestRepository batch mirror and legacy-compatible reader | Atomic within cloud batch, but subsequent local finance sync is not atomic. |
| farmers/{uid}/sales + buyers | HarvestRepository | FinanceStore also permits independent local sales/buyers; two sources can diverge. |
| SharedPreferences greenplan.finance.v1.{uid} | FinanceStore | Device-local ledger; account scoped but not a multi-device backup. |
| Hive farm_profile/current | FarmProfilePage; recommendation uses same getter | No owner check before prefill; second account can see prior account data. |
| SharedPreferences detection_history | DiseaseDetection ImageAnalyzer | Shared scan history across accounts. |
| Hive sync_queue | ConnectivityService | Owner in payload, but global queue processes without current-user ownership filtering; rules may deny stale-account items. |
| Firebase Storage farmers/{uid}/harvests | HarvestRepository.uploadPhoto | No matching checked-in rule; only users/{uid}/profile permitted. |

Checked-in Firestore rules are owner-scoped with default deny; no arbitrary cross-user cloud read grant was found. This does **not** establish deployed rules or local cache safety. No emulator rules suite was executed. The disease_result queue target is not included in the allowed lowercase farmers subcollections; if that queue path is used its writes are denied under these rules.

Calculation findings:
- Gross area = length × width. Configured positions = rows × columns × tiers. Both pass existing tests; neither is feasible capacity after paths, setbacks or clearance.
- validateLayout only bounds numeric counts/spacing. A 1 m × 1 m plan with 100 rows × 100 columns × 1 tier and 20 m spacing passes these numeric bounds (10,000 positions) because dimensions are never compared to spacing. This is a static counterexample, not a newly executed test.
- Existing Designer test fixture: 288 positions, 8 drip laterals, 96 m total lateral, 288 emitters, 18 pipe lengths and 158.4 m² polythene. These prove implementation arithmetic with stated assumptions, not structural/hydraulic approval.
- Fertilizer: water L = count × ml/plant ÷ 1000; fertilizer g = L × g/L; batches use ceiling and partial last fill. Existing tests verify 72 L/144 g for 288 plants and 100/100/50 L batches for 250 L. Dosing suitability for a crop is not established by this arithmetic.
- BOM generation preserves saved quantities on design changes by matching material ID. Old manually edited/default quantities can survive changed dimensions; distinguish manual overrides from stale calculated quantities.
- Finance recorded revenue = non-draft sale weight × rate. Paid income filters status 'Paid now'; ledger profit = recorded revenue minus recorded expenses, which can include unpaid sales. This is different from cash profit and from projected plan profit. Projections use explicit revenue distribution assumptions.
- Harvest forecasts group by crop ID/name and plot name, use recent positive day intervals and mean yield. Confidence is a heuristic score; historicalAccuracy is retrospective replay, not a calibrated biological confidence probability or stored prospective forecast validation.
- saveSale checks remaining quantity before a separate write; concurrent clients can both pass without a transaction. Harvest edits can also reduce available weight without a shared distributed invariant.

## Seven journey investigations

| Journey | Steps with evidence | Broken/missing/unverified steps and consistency | Assessment |
|---|---|---|---|
| 1 New Farmer | Splash/signup/login form and gate widget tests pass; registration service creates Auth then user_data; verification page exists | Five-page onboarding disconnected; live account/email/SMS/session persistence unverified; restart/retry can bypass verification policy | PARTIAL; no manual E2E pass |
| 2 Planning | Designer setup → location → layout → save → dashboard tested with injected repository; My Plans reopen tests pass; BOM math tested | Actual order saves before optional Materials view; no drafts/templates/delete/real pricing; impossible layouts accepted; live cloud/offline retry unverified | PARTIAL |
| 3 Daily Farming | Home Create Task → AgriculturePage → existing field/crop suggestion → schedule route; schedule writes Farmers.crops; calendar projects embedded crop weeks; fake transaction completion passes | AI-dependent creation route and cloud reload not executed; Home counts may remain stale; tasks are embedded in crop schedules rather than one unified task collection | PARTIAL |
| 4 Fertilizer | Calculator arithmetic and checklist tested | No production greenhouse prefill or durable recipe repository; stage feeding/schedule/reopen/edit/delete missing; generic fertilizer calendar category does not replace feeding records | BROKEN as a complete journey |
| 5 Disease | Camera/gallery chooser, MIME validation and mocked AI request/response/error tests pass; advisory prompt present | Actual picker/upload/live assessment untested; shared history violates account isolation; model initialization is not a successful analysis | PARTIAL |
| 6 Harvest | Calendar opens LogHarvestPage; form fields/history/details/edit/delete methods exist; four screen-render tests pass | Saved Designer plots not linked; photo rule denies upload under repository rules; live save/history/reopen not tested; cycleId missing | PARTIAL |
| 7 Financial Tracking | Local store reload, sale quantity validation/forms/date filter/PDF generation tests pass; harvest repository explicitly syncs to finance | Cloud harvest write followed by local ledger write is not atomic; a new device does not rebuild local finance; local finance sales do not update harvest cloud ledger; full revenue-cost-profit reconciliation not tested | PARTIAL |

## Production readiness gates

Resolve P0 cache ownership first. Restore verification enforcement and user-scoped deletion. Align stable plan/cycle/crop/harvest/task IDs and durable repositories; retain existing tested calculations and screens. Add emulator rules tests and controlled live end-to-end acceptance, then native permission/reminder checks, release signing, operational monitoring and backup/restore. Complete outstanding modules in the roadmap, with localization/visual acceptance against the identified Figma frames.

## Appendix: callback source index

Each row is a declaration location and the literal handler expression at that line. It is deliberately not marked WORKING unless supported by the bounded feature tests above.

| Source location | Declared callback |
|---|---|
| lib/Home/Home.dart:235 | `onDestinationSelected: _selectPrimaryDestination,` |
| lib/Home/Home.dart:256 | `onDestinationSelected: _selectPrimaryDestination,` |
| lib/Home/Home.dart:451 | `onPressed: _retryDashboard,` |
| lib/Home/Home.dart:485 | `onTap: () => _openDestination(const AgriculturePage()),` |
| lib/Home/Home.dart:491 | `onTap: () => _selectPrimaryDestination(1),` |
| lib/Home/Home.dart:497 | `onTap: () => Navigator.push(` |
| lib/Home/Home.dart:508 | `onTap: () => Navigator.push(` |
| lib/Home/Home.dart:519 | `onTap: () => Navigator.push(` |
| lib/Home/Home.dart:530 | `onTap: () => Navigator.push(` |
| lib/Home/Home.dart:541 | `onTap: () => _selectPrimaryDestination(2),` |
| lib/Home/Home.dart:547 | `onTap: () => Navigator.push(` |
| lib/Home/Home.dart:558 | `onTap: () => Navigator.push(` |
| lib/Home/Home.dart:721 | `onPressed: () => setState(() => _selectedIndex = 0),` |
| lib/Home/Home.dart:751 | `onPressed: () => setState(() {}),` |
| lib/Home/Home.dart:761 | `onPressed: () => Navigator.push(` |
| lib/Home/Home.dart:783 | `onPressed: () => Navigator.push(` |
| lib/Home/Home.dart:809 | `onTap: () => _openDestination(CropDetailPage(event: {` |
| lib/Home/Home.dart:1004 | `onTap: () => _openPhoneVerification(user),` |
| lib/Home/Home.dart:1009 | `onTap: () => Navigator.push(` |
| lib/Home/Home.dart:1019 | `onTap: () => Navigator.push(` |
| lib/Home/Home.dart:1029 | `onTap: () => Navigator.push(` |
| lib/Home/Home.dart:1040 | `onPressed: () => _confirmLogout(context, l10n),` |
| lib/Home/Home.dart:1132 | `onTap: onTap,` |
| lib/Home/Home.dart:1176 | `onPressed: onPressed,` |
| lib/Home/Home.dart:1279 | `onTap: () => unawaited(_openMyGreenhouses()),` |
| lib/Home/Home.dart:1326 | `onTap: () => _selectPrimaryDestination(2),` |
| lib/Home/Home.dart:1367 | `onPressed: () => _confirmLogout(context, l10n),` |
| lib/Home/Home.dart:1426 | `onTap: () {` |
| lib/Home/Home.dart:1467 | `onPressed: () => Navigator.pop(context, false),` |
| lib/Home/Home.dart:1471 | `onPressed: () => Navigator.pop(context, true),` |
| lib/Home/Home.dart:1512 | `onTap: () => Navigator.push(` |
| lib/Home/Home.dart:1528 | `onTap: () => Navigator.push(` |
| lib/Home/Home.dart:1549 | `onTap: onTap,` |
| lib/Home/cropdetailpage.dart:133 | `onPressed: () => Navigator.pop(context),` |
| lib/Home/cropdetailpage.dart:146 | `onPressed: () {},` |
| lib/Home/cropdetailpage.dart:161 | `onPressed: () => _showDeleteConfirmation(context),` |
| lib/Home/cropdetailpage.dart:514 | `onTap: () {` |
| lib/Home/cropdetailpage.dart:772 | `onPressed: () {` |
| lib/Home/cropdetailpage.dart:894 | `onPressed: () => Navigator.pop(context),` |
| lib/Home/cropdetailpage.dart:901 | `onPressed: () {` |
| lib/Home/widgets/reference_dashboard.dart:94 | `onTap: onWeather,` |
| lib/Home/widgets/reference_dashboard.dart:128 | `onPressed: onCreateTask,` |
| lib/Home/widgets/reference_dashboard.dart:158 | `onPressed: () => Scaffold.of(context).openDrawer(),` |
| lib/Home/widgets/reference_dashboard.dart:201 | `onPressed: onNotifications ??` |
| lib/Home/widgets/reference_dashboard.dart:233 | `InkWell(onTap: onSettings, child: _avatar()),` |
| lib/Home/widgets/reference_dashboard.dart:311 | `onPressed: onSettings,` |
| lib/Home/widgets/reference_dashboard.dart:370 | `onPressed: onTap,` |
| lib/Home/widgets/dashboard_yield_summary.dart:66 | `onPressed: () => setState(_subscribe),` |
| lib/Home/widgets/dashboard_yield_summary.dart:104 | `onPressed: widget.onOpen,` |
| lib/Home/widgets/dashboard_crop_overview.dart:91 | `onPressed: () => setState(_subscribe),` |
| lib/Home/widgets/dashboard_crop_overview.dart:109 | `onTap: widget.onOpen,` |
| lib/Home/widgets/dashboard_crop_overview.dart:152 | `onPressed: widget.onOpen,` |
| lib/Home/weeklydetailpage.dart:177 | `onPressed: () => Navigator.pop(context),` |
| lib/Home/weeklydetailpage.dart:551 | `onTap: () {` |
| lib/Home/expected_event.dart:173 | `onPressed: () => setState(() => _eventsFuture = _fetchEvents()),` |
| lib/Home/expected_event.dart:248 | `onTap: () => _showTaskDialog(event, gradient),` |
| lib/Home/expected_event.dart:483 | `onTap: () async {` |
| lib/Home/expected_event.dart:605 | `onPressed: () async {` |
| lib/Home/expected_event.dart:640 | `onPressed: () => Navigator.pop(context),` |
| lib/Home/created_task.dart:238 | `onPressed: () => Navigator.of(context).push(` |
| lib/Home/created_task.dart:268 | `onTap: () => Navigator.push(` |
| lib/Home/widgets/home_feature_sections.dart:177 | `onPressed: () => setState(() => _showAll = !_showAll),` |
| lib/Home/widgets/home_feature_sections.dart:223 | `onTap: action.onTap,` |
| lib/Home/widgets/home_feature_sections.dart:252 | `onTap: () => widget.onOpenFeature(entry.destination),` |
| lib/Home/widgets/home_feature_sections.dart:324 | `onTap: onTap,` |
| lib/Home/widgets/home_feature_sections.dart:334 | `onTap: onTap,` |
| lib/features/growing_operations/presentation/fertilizer_mix_checklist_page.dart:71 | `onChanged: (checked) => setState(() {` |
| lib/features/farming_calendar/farming_calendar_page.dart:158 | `onPressed: data.loading ? null : () => _add(data),` |
| lib/features/farming_calendar/farming_calendar_page.dart:386 | `onSelected: (_) {` |
| lib/features/farming_calendar/farming_calendar_page.dart:409 | `onPressed: _retry,` |
| lib/features/farming_calendar/farming_calendar_page.dart:445 | `onPressed: () => _changeMonth(-1),` |
| lib/features/farming_calendar/farming_calendar_page.dart:451 | `onPressed: _chooseMonth,` |
| lib/features/farming_calendar/farming_calendar_page.dart:479 | `onPressed: () => _changeMonth(1),` |
| lib/features/farming_calendar/farming_calendar_page.dart:539 | `onTap: () => _select(date),` |
| lib/features/farming_calendar/farming_calendar_page.dart:692 | `onPressed: () => setState(() {` |
| lib/features/farming_calendar/farming_calendar_page.dart:767 | `onTap: () => _details(item),` |
| lib/features/farming_calendar/farming_calendar_page.dart:901 | `onPressed: () => Navigator.pop(context),` |
| lib/features/farming_calendar/farming_calendar_page.dart:905 | `onPressed: () {` |
| lib/features/farming_calendar/farming_calendar_page.dart:1018 | `onPressed: () => Navigator.pop(dialogContext),` |
| lib/features/farming_calendar/farming_calendar_page.dart:1024 | `onPressed: _updating` |
| lib/features/farming_calendar/farming_calendar_page.dart:1036 | `onPressed: () {` |
| lib/features/farming_calendar/farming_calendar_page.dart:1044 | `onPressed: () {` |
| lib/features/farming_calendar/farming_calendar_page.dart:1052 | `onPressed: () {` |
| lib/features/farming_calendar/farming_calendar_page.dart:1061 | `onPressed: () {` |
| lib/features/growing_operations/presentation/fertilizer_mix_calculator_page.dart:447 | `onChanged: _onInputsChanged,` |
| lib/features/growing_operations/presentation/fertilizer_mix_calculator_page.dart:459 | `onChanged: _onInputsChanged,` |
| lib/features/growing_operations/presentation/fertilizer_mix_calculator_page.dart:509 | `onChanged: onChanged,` |
| lib/features/growing_operations/presentation/fertilizer_mix_calculator_page.dart:604 | `onTap: () => setState(() => _selectedProduct = product),` |
| lib/features/growing_operations/presentation/fertilizer_mix_calculator_page.dart:723 | `onChanged: (value) {` |
| lib/features/growing_operations/presentation/fertilizer_mix_calculator_page.dart:826 | `onChanged: _onInputsChanged,` |
| lib/features/growing_operations/presentation/fertilizer_mix_calculator_page.dart:950 | `onPressed:` |
| lib/features/growing_operations/presentation/fertilizer_mix_calculator_page.dart:991 | `onPressed: _isSaving ? null : _startMixing,` |
| lib/splash/splash_screen.dart:103 | `onTap: () => _selectLanguage(context, 'en'),` |
| lib/splash/splash_screen.dart:108 | `onTap: () => _selectLanguage(context, 'si'),` |
| lib/splash/splash_screen.dart:113 | `onTap: () => _selectLanguage(context, 'ta'),` |
| lib/splash/splash_screen.dart:121 | `onPressed: () => _openSignup(context),` |
| lib/splash/splash_screen.dart:136 | `onPressed: () => _openLogin(context),` |
| lib/splash/splash_screen.dart:197 | `onTap: onTap,` |
| lib/core/widgets/green_plan_header.dart:40 | `onPressed: onMenu,` |
| lib/core/widgets/green_plan_header.dart:90 | `onPressed: onNotifications,` |
| lib/core/widgets/green_plan_header.dart:114 | `onPressed: onProfile,` |
| lib/features/finance/finance_page.dart:216 | `onPressed: addHarvest,` |
| lib/features/finance/finance_page.dart:220 | `onPressed: () => guarded(store.seedDemo),` |
| lib/features/finance/finance_page.dart:257 | `onSelected: (_) => select(s),` |
| lib/features/finance/finance_page.dart:300 | `onPressed: load,` |
| lib/features/finance/finance_page.dart:320 | `onPressed: () => Navigator.pop(context),` |
| lib/features/finance/finance_page.dart:373 | `onPressed: addSale,` |
| lib/features/finance/finance_page.dart:382 | `onPressed: exportAnalytics,` |
| lib/features/finance/finance_page.dart:394 | `onPressed: reminders,` |
| lib/features/finance/finance_page.dart:445 | `onPressed: resetDemo,` |
| lib/features/finance/finance_page.dart:474 | `onPressed: importRecords,` |
| lib/features/finance/finance_page.dart:478 | `onPressed: () =>` |
| lib/features/finance/finance_page.dart:500 | `onTap: () => navigate(i),` |
| lib/features/finance/finance_page.dart:584 | `onPressed: () => Navigator.pop(ctx),` |
| lib/features/finance/finance_page.dart:610 | `onPressed: () => Navigator.pop(ctx),` |
| lib/features/finance/finance_page.dart:981 | `onTap: onTap,` |
| lib/features/finance/finance_page.dart:1184 | `onPressed: () async {` |
| lib/features/finance/finance_page.dart:1241 | `onTap: sale ? () => saleDetails(r) : null,` |
| lib/features/finance/finance_page.dart:1248 | `onPressed: () => setState(` |
| lib/features/finance/finance_page.dart:1269 | `onTap: () => addSale(s),` |
| lib/features/finance/finance_page.dart:1291 | `onTap: buyers,` |
| lib/features/finance/finance_page.dart:1477 | `onTap: () => financeEditor(context, store, 'Plan'),` |
| lib/features/finance/finance_page.dart:1511 | `onPressed: buyers,` |
| lib/features/finance/finance_page.dart:1516 | `onPressed: addHarvest,` |
| lib/features/finance/finance_page.dart:1521 | `onPressed: () => financeEditor(context, store, 'Expense'),` |
| lib/features/finance/finance_page.dart:1526 | `onPressed: () => financeEditor(context, store, 'Plan'),` |
| lib/features/finance/finance_page.dart:1530 | `onPressed: importRecords,` |
| lib/features/finance/finance_page.dart:1560 | `onPressed: () async {` |
| lib/features/finance/finance_page.dart:1595 | `onTap: () async {` |
| lib/features/finance/finance_page.dart:1630 | `onPressed: () => Navigator.pop(ctx),` |
| lib/features/finance/finance_page.dart:1634 | `onPressed: () async {` |
| lib/features/finance/finance_page.dart:1642 | `onPressed: () async {` |
| lib/features/finance/finance_page.dart:1681 | `onTap: () {` |
| lib/features/finance/finance_page.dart:1693 | `onPressed: () => Navigator.pop(ctx),` |
| lib/features/finance/finance_page.dart:1822 | `onPressed: () => Navigator.pop(ctx, false),` |
| lib/features/finance/finance_page.dart:1826 | `onPressed: () => Navigator.pop(ctx, true),` |
| lib/auth/verification/signup_verification_page.dart:215 | `onTap: _sendEmail,` |
| lib/auth/verification/signup_verification_page.dart:232 | `onPressed: _loading ? null : _confirmEmail,` |
| lib/auth/verification/signup_verification_page.dart:249 | `onTap: _openPhoneVerification,` |
| lib/auth/verification/signup_verification_page.dart:322 | `onTap: enabled ? onTap : null,` |
| lib/features/farming_calendar/add_farming_activity_form.dart:133 | `onChanged: _saving` |
| lib/features/farming_calendar/add_farming_activity_form.dart:158 | `onChanged: _saving` |
| lib/features/farming_calendar/add_farming_activity_form.dart:182 | `onPressed: _saving` |
| lib/features/farming_calendar/add_farming_activity_form.dart:202 | `onPressed: _saving` |
| lib/features/farming_calendar/add_farming_activity_form.dart:235 | `onChanged: _saving` |
| lib/features/farming_calendar/add_farming_activity_form.dart:259 | `onPressed:` |
| lib/features/farming_calendar/add_farming_activity_form.dart:268 | `onPressed: _saving ? null : _save,` |
| lib/onboarding/onboarding_page.dart:112 | `onPressed: _skip,` |
| lib/onboarding/onboarding_page.dart:167 | `onPressed: _nextPage,` |
| lib/task_management/list_suggestion.dart:296 | `onTap: () {` |
| lib/task_management/list_suggestion.dart:359 | `onPressed: fetchCropSuggestions,` |
| lib/task_management/list_suggestion.dart:388 | `onTap: () {` |
| lib/task_management/list_suggestion.dart:480 | `onPressed: () {` |
| lib/task_management/list_suggestion.dart:675 | `onPressed: () {` |
| lib/task_management/list_suggestion.dart:714 | `onPressed: () {` |
| lib/features/greenhouse_designer/presentation/greenhouse_designer_module.dart:179 | `onPressed: _loadPlans,` |
| lib/features/greenhouse_designer/presentation/greenhouse_designer_module.dart:301 | `onPressed: () => setState(() {` |
| lib/features/greenhouse_designer/presentation/greenhouse_designer_module.dart:339 | `onTap: () => setState(() {` |
| lib/features/greenhouse_designer/presentation/greenhouse_designer_module.dart:563 | `TextButton(onPressed: onRetry, child: const Text('Sync')),` |
| lib/task_management/descrition.dart:55 | `onTap: () {` |
| lib/task_management/descrition.dart:129 | `onPressed: () {` |
| lib/task_management/descrition.dart:153 | `onPressed: () {` |
| lib/task_management/descrition.dart:168 | `onPressed: () {` |
| lib/auth/signup/sign_up.dart:112 | `onPressed: () async {` |
| lib/auth/signup/sign_up.dart:191 | `onTap: _isLoading ? null : _showCountryPicker,` |
| lib/auth/signup/sign_up.dart:376 | `onChanged: _isLoading` |
| lib/auth/signup/sign_up.dart:432 | `onChanged: _isLoading` |
| lib/auth/signup/sign_up.dart:457 | `onPressed: _isLoading ? null : _handleSignup,` |
| lib/auth/signup/sign_up.dart:500 | `onPressed: _isLoading` |
| lib/auth/signup/sign_up.dart:589 | `onPressed: onToggleVisibility,` |
| lib/features/greenhouse_designer/presentation/greenhouse_dashboard_page.dart:55 | `onSelected: (action) {` |
| lib/features/greenhouse_designer/presentation/greenhouse_dashboard_page.dart:211 | `onPressed: () => Navigator.pop(context),` |
| lib/features/greenhouse_designer/presentation/greenhouse_dashboard_page.dart:215 | `onPressed: () {` |
| lib/features/greenhouse_designer/presentation/greenhouse_dashboard_page.dart:261 | `onPressed: () async {` |
| lib/features/greenhouse_designer/presentation/greenhouse_dashboard_page.dart:279 | `onPressed: () => Navigator.pop(context),` |
| lib/features/greenhouse_designer/presentation/greenhouse_dashboard_page.dart:283 | `onPressed: () {` |
| lib/features/greenhouse_designer/presentation/greenhouse_dashboard_page.dart:389 | `TextButton(onPressed: onRetry, child: const Text('Sync')),` |
| lib/features/greenhouse_designer/presentation/greenhouse_dashboard_page.dart:481 | `onPressed: onStartCrop,` |
| lib/features/greenhouse_designer/presentation/greenhouse_dashboard_page.dart:541 | `onPressed: onEditLayout,` |
| lib/features/greenhouse_designer/presentation/greenhouse_dashboard_page.dart:583 | `onPressed: onEditLocation,` |
| lib/features/greenhouse_designer/presentation/greenhouse_dashboard_page.dart:626 | `onPressed: onWater,` |
| lib/features/greenhouse_designer/presentation/greenhouse_dashboard_page.dart:631 | `onPressed: onFertilize,` |
| lib/features/greenhouse_designer/presentation/greenhouse_dashboard_page.dart:636 | `onPressed: onHarvest,` |
| lib/features/greenhouse_designer/presentation/greenhouse_dashboard_page.dart:641 | `onPressed: onTask,` |
| lib/features/greenhouse_designer/presentation/greenhouse_dashboard_page.dart:646 | `onPressed: onScan,` |
| lib/features/greenhouse_designer/presentation/greenhouse_dashboard_page.dart:651 | `onPressed: onMaterials,` |
| lib/features/greenhouse_designer/presentation/greenhouse_dashboard_page.dart:679 | `onPressed: onPressed,` |
| lib/features/finance/finance_forms.dart:98 | `onPressed: () => Navigator.pop(context),` |
| lib/features/finance/finance_forms.dart:102 | `onPressed: () => Navigator.pop(context, controller.text.trim()),` |
| lib/features/finance/finance_forms.dart:205 | `onPressed: () => Navigator.pop(ctx, c),` |
| lib/features/finance/finance_forms.dart:300 | `onSelected: (v) => setState(` |
| lib/features/finance/finance_forms.dart:307 | `onPressed: _addPreferredCrop,` |
| lib/features/finance/finance_forms.dart:336 | `onChanged: (_) => setState(() => terms = t),` |
| lib/features/finance/finance_forms.dart:597 | `onChanged: (v) => setState(() => harvestId = v),` |
| lib/features/finance/finance_forms.dart:608 | `onPressed: saving ? null : addHarvest,` |
| lib/features/finance/finance_forms.dart:718 | `onChanged: (v) => setState(() => buyerId = v),` |
| lib/features/finance/finance_forms.dart:722 | `onPressed: saving ? null : addBuyer,` |
| lib/features/finance/finance_forms.dart:735 | `onPressed: () async {` |
| lib/features/finance/finance_forms.dart:768 | `onPressed: () async {` |
| lib/features/finance/finance_forms.dart:813 | `onPressed: saving` |
| lib/features/finance/finance_forms.dart:866 | `onChanged: (v) => setState(() => method = v!),` |
| lib/features/finance/finance_forms.dart:1026 | `onPressed: () async {` |
| lib/features/finance/finance_forms.dart:1046 | `onPressed: busy ? null : () => Navigator.pop(ctx, false),` |
| lib/features/finance/finance_forms.dart:1050 | `onPressed: busy` |
| lib/features/notifications/notifications_page.dart:88 | `onDestinationSelected: widget.onDestination,` |
| lib/features/notifications/notifications_page.dart:124 | `onPressed: () => Navigator.pop(context),` |
| lib/features/notifications/notifications_page.dart:166 | `onPressed: inbox.unreadCount == 0 //` |
| lib/features/notifications/notifications_page.dart:187 | `onSelected: (_) =>` |
| lib/features/notifications/notifications_page.dart:230 | `onPressed: widget.onRetry,` |
| lib/features/notifications/notifications_page.dart:399 | `onPressed: _saving` |
| lib/features/privacy/privacy_page.dart:46 | `onChanged: (value) => setState(() => _analyticsEnabled = value),` |
| lib/features/privacy/privacy_page.dart:53 | `onChanged: (value) => setState(() => _locationEnabled = value),` |
| lib/features/privacy/privacy_page.dart:60 | `onChanged: (value) => setState(() => _dataSharingEnabled = value),` |
| lib/features/privacy/privacy_page.dart:73 | `onChanged: (value) => setState(() => _offlineModeOnly = value),` |
| lib/features/privacy/privacy_page.dart:112 | `onTap: _exportData,` |
| lib/features/privacy/privacy_page.dart:120 | `onTap: _clearLocalData,` |
| lib/features/privacy/privacy_page.dart:131 | `onTap: _showDeleteAccountDialog,` |
| lib/features/privacy/privacy_page.dart:174 | `onPressed: _showPrivacyPolicy,` |
| lib/features/privacy/privacy_page.dart:181 | `onPressed: _showTermsOfService,` |
| lib/features/privacy/privacy_page.dart:230 | `onChanged: onChanged,` |
| lib/features/privacy/privacy_page.dart:288 | `onPressed: () => Navigator.pop(context, false),` |
| lib/features/privacy/privacy_page.dart:292 | `onPressed: () => Navigator.pop(context, true),` |
| lib/features/privacy/privacy_page.dart:353 | `onPressed: () => Navigator.pop(context, false),` |
| lib/features/privacy/privacy_page.dart:357 | `onPressed: () => Navigator.pop(context, true),` |
| lib/features/privacy/privacy_page.dart:462 | `onPressed: () => Navigator.pop(context),` |
| lib/features/privacy/privacy_page.dart:480 | `onPressed: () => Navigator.pop(context),` |
| lib/features/greenhouse_designer/presentation/greenhouse_location_page.dart:195 | `onPressed: widget.onBack,` |
| lib/features/greenhouse_designer/presentation/greenhouse_location_page.dart:225 | `onPressed: _isLocating ? null : _useDeviceLocation,` |
| lib/features/greenhouse_designer/presentation/greenhouse_location_page.dart:274 | `onChanged: (value) {` |
| lib/features/greenhouse_designer/presentation/greenhouse_location_page.dart:295 | `onChanged: (value) {` |
| lib/features/greenhouse_designer/presentation/greenhouse_location_page.dart:305 | `onPressed: _continue,` |
| lib/features/greenhouse_designer/presentation/greenhouse_location_page.dart:390 | `onPressed: _isLoadingWeather ? null : _loadCurrentWeather,` |
| lib/features/greenhouse_designer/presentation/greenhouse_location_page.dart:448 | `onPressed: _selectLandPhoto,` |
| lib/features/greenhouse_designer/presentation/greenhouse_design_page.dart:100 | `onPressed: () async {` |
| lib/features/greenhouse_designer/presentation/greenhouse_design_page.dart:120 | `onPressed: () => Navigator.pop(context, false),` |
| lib/features/greenhouse_designer/presentation/greenhouse_design_page.dart:124 | `onPressed: () => Navigator.pop(context, true),` |
| lib/features/greenhouse_designer/presentation/greenhouse_design_page.dart:223 | `onPressed: widget.onBack,` |
| lib/features/greenhouse_designer/presentation/greenhouse_design_page.dart:261 | `onChanged: () => setState(() {}),` |
| lib/features/greenhouse_designer/presentation/greenhouse_design_page.dart:279 | `onChanged: (value) {` |
| lib/features/greenhouse_designer/presentation/greenhouse_design_page.dart:296 | `onPressed: _continue,` |
| lib/features/greenhouse_designer/presentation/greenhouse_design_page.dart:459 | `onChanged: onChanged,` |
| lib/features/greenhouse_designer/presentation/greenhouse_design_page.dart:468 | `onChanged: onChanged,` |
| lib/features/greenhouse_designer/presentation/greenhouse_design_page.dart:477 | `onChanged: onChanged,` |
| lib/features/greenhouse_designer/presentation/greenhouse_design_page.dart:490 | `onChanged: onChanged,` |
| lib/features/greenhouse_designer/presentation/greenhouse_design_page.dart:499 | `onChanged: onChanged,` |
| lib/features/greenhouse_designer/presentation/greenhouse_design_page.dart:538 | `onChanged: (_) => onChanged(),` |
| lib/features/greenhouse_designer/presentation/greenhouse_design_page.dart:632 | `onPressed: onSelect,` |
| lib/features/harvest/harvest_detail_page.dart:43 | `onPressed: () => Navigator.of(context).maybePop(),` |
| lib/features/harvest/harvest_detail_page.dart:120 | `onPressed: () => _shareReport(context, record),` |
| lib/features/harvest/harvest_detail_page.dart:124 | `onSelected: (action) {` |
| lib/features/harvest/harvest_detail_page.dart:548 | `onPressed: () => _addBuyer(context),` |
| lib/features/harvest/harvest_detail_page.dart:555 | `onPressed: () => Navigator.of(context).push(` |
| lib/features/harvest/harvest_detail_page.dart:612 | `onPressed: () => Navigator.pop(context, false),` |
| lib/features/harvest/harvest_detail_page.dart:616 | `onPressed: () => Navigator.pop(context, true),` |
| lib/features/harvest/harvest_detail_page.dart:700 | `onChanged: (_) => setState(() {}),` |
| lib/features/harvest/harvest_detail_page.dart:720 | `onPressed: () => Navigator.pop(context),` |
| lib/features/harvest/harvest_detail_page.dart:724 | `onPressed: _name.text.trim().isEmpty` |
| lib/features/harvest/harvest_detail_page.dart:791 | `onChanged: (value) => setState(() => _buyerId = value),` |
| lib/features/harvest/harvest_detail_page.dart:814 | `onChanged: (value) =>` |
| lib/features/harvest/harvest_detail_page.dart:828 | `onChanged: (value) => setState(() => _method = value ?? 'Cash'),` |
| lib/features/harvest/harvest_detail_page.dart:835 | `onPressed: () => Navigator.pop(context),` |
| lib/features/harvest/harvest_detail_page.dart:839 | `onPressed: _buyerId == null` |
| lib/features/greenhouse_designer/presentation/greenhouse_materials_page.dart:78 | `onPressed: widget.onBack,` |
| lib/features/greenhouse_designer/presentation/greenhouse_materials_page.dart:108 | `onPressed: _save,` |
| lib/features/greenhouse_designer/presentation/greenhouse_materials_page.dart:133 | `onChanged: (selected) {` |
| lib/features/ai_doctor/widgets/advisor_welcome.dart:158 | `onTap: () => widget.onLanguage(entry.$1),` |
| lib/features/ai_doctor/widgets/advisor_welcome.dart:190 | `onTap: () => widget.onTool(tool.$1),` |
| lib/features/ai_doctor/widgets/advisor_welcome.dart:229 | `onPressed: () => setState(() => _showNotice = false),` |
| lib/features/ai_doctor/widgets/advisor_welcome.dart:285 | `onTap: () => widget.onPrompt(question),` |
| lib/features/harvest/harvest_calendar_page.dart:69 | `onPressed: () => showHarvestReminders(context),` |
| lib/features/harvest/harvest_calendar_page.dart:185 | `onTap: () => setState(() {` |
| lib/features/harvest/harvest_calendar_page.dart:301 | `onPressed: () => entries.isEmpty` |
| lib/features/harvest/harvest_calendar_page.dart:317 | `onTap: () => _shareReport(` |
| lib/features/harvest/harvest_calendar_page.dart:561 | `onChanged: (done) => _saveChecklist(` |
| lib/features/harvest/harvest_calendar_page.dart:631 | `onTap: () => _openDetail(recent[index]),` |
| lib/features/harvest/harvest_calendar_page.dart:706 | `onTap: () {` |
| lib/features/harvest/harvest_calendar_page.dart:794 | `onPressed: () => showHarvestReminders(` |
| lib/features/harvest/harvest_calendar_page.dart:852 | `onTap: onPressed,` |
| lib/features/harvest/log_harvest_page.dart:244 | `onPressed: () => Navigator.pop(context, false),` |
| lib/features/harvest/log_harvest_page.dart:248 | `onPressed: () => Navigator.pop(context, true),` |
| lib/features/harvest/log_harvest_page.dart:292 | `onPressed: () => Navigator.pop(context),` |
| lib/features/harvest/log_harvest_page.dart:296 | `onPressed: () => Navigator.pop(context, controller.text.trim()),` |
| lib/features/harvest/log_harvest_page.dart:596 | `onPressed: _reloadCrops,` |
| lib/features/harvest/log_harvest_page.dart:632 | `onTap: () => setState(() => _selectCrop(crop)),` |
| lib/features/harvest/log_harvest_page.dart:665 | `onTap: _openCropPicker,` |
| lib/features/harvest/log_harvest_page.dart:810 | `onChanged: (value) {` |
| lib/features/harvest/log_harvest_page.dart:837 | `onPressed: _addPlot,` |
| lib/features/harvest/log_harvest_page.dart:852 | `onTap: _pickDate,` |
| lib/features/harvest/log_harvest_page.dart:860 | `onTap: _pickTime,` |
| lib/features/harvest/log_harvest_page.dart:874 | `onChanged: (_) => setState(() {}),` |
| lib/features/harvest/log_harvest_page.dart:911 | `onTap: () => setState(() => _quality = quality),` |
| lib/features/harvest/log_harvest_page.dart:989 | `onTap: _pickPhoto,` |
| lib/features/harvest/log_harvest_page.dart:1113 | `onPressed: _requestClose,` |
| lib/features/harvest/log_harvest_page.dart:1129 | `onPressed: _isSubmitting ? null : _saveHarvest,` |
| lib/features/harvest/log_harvest_page.dart:1162 | `onTap: onTap,` |
| lib/features/harvest/log_harvest_page.dart:1199 | `onChanged: onChanged,` |
| lib/features/harvest/log_harvest_page.dart:1367 | `onChanged: (value) => setState(() => _query = value),` |
| lib/features/harvest/log_harvest_page.dart:1374 | `onPressed: () {` |
| lib/features/harvest/log_harvest_page.dart:1392 | `onPressed: widget.onAddCustom,` |
| lib/features/harvest/log_harvest_page.dart:1409 | `onPressed: widget.onAddCustom,` |
| lib/features/harvest/log_harvest_page.dart:1449 | `onTap: () => Navigator.pop(context, crop),` |
| lib/features/harvest/log_harvest_page.dart:1556 | `onChanged: (_) => setState(() => _saveError = null),` |
| lib/features/harvest/log_harvest_page.dart:1581 | `onSelected: (_) => setState(() => _emoji = emoji),` |
| lib/features/harvest/log_harvest_page.dart:1601 | `onPressed: _saving ? null : () => Navigator.pop(context),` |
| lib/features/harvest/log_harvest_page.dart:1605 | `onPressed: _saving ? null : _save,` |
| lib/features/greenhouse_designer/presentation/my_greenhouses_page.dart:198 | `onPressed: () => Navigator.of(context).maybePop(),` |
| lib/features/greenhouse_designer/presentation/my_greenhouses_page.dart:221 | `onPressed: widget.ownerUid == null` |
| lib/features/greenhouse_designer/presentation/my_greenhouses_page.dart:304 | `onTap: () => _openDesigner(planId: plan.id),` |
| lib/features/greenhouse_designer/presentation/my_greenhouses_page.dart:312 | `onPressed: () => _openDesigner(createNew: true),` |
| lib/features/greenhouse_designer/presentation/my_greenhouses_page.dart:329 | `onPressed: _searchController.clear,` |
| lib/features/greenhouse_designer/presentation/my_greenhouses_page.dart:386 | `onSelected: (_) => setState(() => _filter = filter),` |
| lib/features/greenhouse_designer/presentation/my_greenhouses_page.dart:475 | `onTap: onTap,` |
| lib/features/greenhouse_designer/presentation/my_greenhouses_page.dart:800 | `onPressed: onPressed,` |
| lib/features/greenhouse_designer/presentation/my_greenhouses_page.dart:849 | `onPressed: onSync,` |
| lib/features/greenhouse_designer/presentation/my_greenhouses_page.dart:904 | `onPressed: onAction,` |
| lib/features/greenhouse_designer/presentation/greenhouse_setup_page.dart:91 | `onPressed: widget.onBack,` |
| lib/features/greenhouse_designer/presentation/greenhouse_setup_page.dart:179 | `onChanged: (value) {` |
| lib/features/greenhouse_designer/presentation/greenhouse_setup_page.dart:187 | `onPressed: _continue,` |
| lib/auth/login/login.dart:180 | `onPressed: () => Navigator.pop(dialogContext),` |
| lib/auth/login/login.dart:184 | `onPressed: () async {` |
| lib/auth/login/login.dart:240 | `onChanged: (code) {` |
| lib/auth/login/login.dart:252 | `onPressed: () => Navigator.maybePop(context),` |
| lib/auth/login/login.dart:295 | `onPressed: () =>` |
| lib/auth/login/login.dart:315 | `onChanged: _isLoading` |
| lib/auth/login/login.dart:324 | `onPressed: _isLoading ? null : _showPasswordResetDialog,` |
| lib/auth/login/login.dart:339 | `onPressed: _isLoading ? null : _signIn,` |
| lib/auth/login/login.dart:357 | `onPressed: () => Navigator.of(context).push(` |
| lib/core/widgets/green_plan_bottom_navigation_bar.dart:61 | `onTap: () => onDestinationSelected(index),` |
| lib/settings/settings_page.dart:116 | `onPressed: () => Navigator.pop(context),` |
| lib/settings/settings_page.dart:201 | `onTap: () => Navigator.push(` |
| lib/settings/settings_page.dart:213 | `onTap: _showChangePasswordDialog,` |
| lib/settings/settings_page.dart:245 | `onChanged: (code) async {` |
| lib/settings/settings_page.dart:272 | `onChanged: (value) async {` |
| lib/settings/settings_page.dart:294 | `onChanged: (value) async {` |
| lib/settings/settings_page.dart:317 | `onChanged: (value) async {` |
| lib/settings/settings_page.dart:335 | `onTap: () =>` |
| lib/settings/settings_page.dart:343 | `onTap: () => _showComingSoon(` |
| lib/settings/settings_page.dart:365 | `onChanged: (value) async {` |
| lib/settings/settings_page.dart:376 | `onChanged: (value) async {` |
| lib/settings/settings_page.dart:390 | `onPressed: _clearCache,` |
| lib/settings/settings_page.dart:399 | `onTap: _clearCache,` |
| lib/settings/settings_page.dart:406 | `onTap: () =>` |
| lib/settings/settings_page.dart:422 | `onChanged: (value) async {` |
| lib/settings/settings_page.dart:433 | `onChanged: (value) async {` |
| lib/settings/settings_page.dart:443 | `onTap: () =>` |
| lib/settings/settings_page.dart:451 | `onTap: () =>` |
| lib/settings/settings_page.dart:477 | `onTap: () {},` |
| lib/settings/settings_page.dart:484 | `onTap: _clearAIHistory,` |
| lib/settings/settings_page.dart:491 | `onTap: () =>` |
| lib/settings/settings_page.dart:510 | `onTap: () => Navigator.push<void>(` |
| lib/settings/settings_page.dart:522 | `onTap: () {},` |
| lib/settings/settings_page.dart:529 | `onTap: () => _showComingSoon(l10n.text('rateApp')),` |
| lib/settings/settings_page.dart:536 | `onTap: () => _showComingSoon(l10n.text('shareApp')),` |
| lib/settings/settings_page.dart:543 | `onTap: () => _showComingSoon(l10n.text('helpSupport')),` |
| lib/settings/settings_page.dart:712 | `onChanged: (code) async {` |
| lib/settings/settings_page.dart:753 | `onChanged: onChanged,` |
| lib/settings/settings_page.dart:786 | `onTap: onTap,` |
| lib/settings/settings_page.dart:827 | `onChanged: onChanged,` |
| lib/settings/settings_page.dart:836 | `onTap: _showLogoutDialog,` |
| lib/settings/settings_page.dart:889 | `onPressed: () => Navigator.pop(context),` |
| lib/settings/settings_page.dart:893 | `onPressed: () async {` |
| lib/settings/settings_page.dart:934 | `onPressed: () => Navigator.pop(context),` |
| lib/settings/settings_page.dart:938 | `onPressed: () {` |
| lib/settings/settings_page.dart:974 | `onPressed: () => Navigator.pop(context),` |
| lib/settings/settings_page.dart:978 | `onPressed: () async {` |
| lib/settings/settings_page.dart:1033 | `onPressed: () => Navigator.pop(context),` |
| lib/settings/settings_page.dart:1037 | `onPressed: () async {` |
| lib/features/ai_doctor/ai_crop_doctor_page.dart:568 | `onTap: () {` |
| lib/features/ai_doctor/ai_crop_doctor_page.dart:577 | `onTap: () {` |
| lib/features/ai_doctor/ai_crop_doctor_page.dart:598 | `onTap: onTap,` |
| lib/features/ai_doctor/ai_crop_doctor_page.dart:669 | `currentIndex: 2, onDestinationSelected: _navigateStandalone)` |
| lib/features/ai_doctor/ai_crop_doctor_page.dart:690 | `onPressed: () => Navigator.pop(context),` |
| lib/features/ai_doctor/ai_crop_doctor_page.dart:737 | `onPressed: widget.onNotifications,` |
| lib/features/ai_doctor/ai_crop_doctor_page.dart:742 | `onSelected: (value) {` |
| lib/features/ai_doctor/ai_crop_doctor_page.dart:789 | `onPressed: _isLoading ? null : _showImageSourceDialog,` |
| lib/features/ai_doctor/ai_crop_doctor_page.dart:827 | `onPressed: _isLoading ? null : _toggleListening,` |
| lib/features/ai_doctor/ai_crop_doctor_page.dart:843 | `onPressed: _isLoading` |
| lib/features/ai_doctor/ai_crop_doctor_page.dart:936 | `onTap: () {` |
| lib/features/ai_doctor/ai_crop_doctor_page.dart:1008 | `onPressed: () => Navigator.pop(context),` |
| lib/core/widgets/green_plan_navigation.dart:70 | `onTap: () => onDestinationSelected(i),` |
| lib/auth/phone_verification/verify_otp_page.dart:134 | `onPressed: () => Navigator.maybePop(context),` |
| lib/auth/phone_verification/verify_otp_page.dart:176 | `onChanged: (value) {` |
| lib/auth/phone_verification/verify_otp_page.dart:201 | `onPressed:` |
| lib/auth/phone_verification/verify_otp_page.dart:206 | `onPressed: _remaining == 0 && !_verifying ? _start : null,` |
| lib/features/harvest/harvest_ui.dart:79 | `onTap: onBack,` |
| lib/features/harvest/harvest_ui.dart:147 | `onTap: onPressed,` |
| lib/features/harvest/harvest_ui.dart:308 | `onPressed: onAction,` |
| lib/features/harvest/harvest_ui.dart:503 | `onPressed: onPressed,` |
| lib/features/harvest/harvest_ui.dart:535 | `onPressed: onPressed,` |
| lib/features/harvest/harvest_prediction_page.dart:119 | `onChanged: (value) {` |
| lib/features/harvest/harvest_prediction_page.dart:158 | `onPressed: () => Navigator.of(context).push(` |
| lib/features/harvest/harvest_prediction_page.dart:458 | `onPressed: () {` |
| lib/features/harvest/harvest_reminders.dart:57 | `onPressed: () => Navigator.pop(context, days),` |
| lib/features/harvest/harvest_reminders.dart:159 | `onChanged: _saving` |
| lib/features/harvest/harvest_reminders.dart:167 | `onPressed: _saving` |
| lib/features/harvest/harvest_reminders.dart:214 | `onPressed: () => Navigator.pop(context),` |
| lib/features/harvest/harvest_reminders.dart:218 | `onPressed: _saving ? null : _addReminder,` |
