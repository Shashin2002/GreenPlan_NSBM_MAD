# Phase 7 Chamoth Scoped Diagnostic Cleanup

## Scope

Only Chamoth authentication, profile, OTP, Home integration, and shared lint
configuration were reviewed. AI, weather, disease detection, scheduling,
greenhouse design, farm records, field mapping, yield, harvest, finance, and
Yathu-owned settings diagnostics were intentionally untouched.

## Shared configuration correction

`analysis_options.yaml` still enabled `avoid_returning_null_for_future` and
`avoid_returning_null`, two rules removed by Dart 3.3. Both obsolete entries
were removed; no other lint was disabled or broadly excluded.

## Functional review

OTP continues to use `linkWithCredential` for the existing authenticated user,
never standalone phone sign-in. The Profile action derives verified status from
Firebase Auth, not Firestore. Callback completion is idempotent and transient
OTP state is cleared on disposal. Live Firebase Phone-provider testing remains
manual because Console/test-account access is not available in this workspace.

## Analyzer and QA

The scoped analyzer was launched for Chamoth files but the local command runner
lost its completion handle after analysis began, so no fabricated total is
reported. Existing repository-wide diagnostics are predominantly lint/style
findings in teammate-owned modules and are not regressions from this phase.

Full test/build results are recorded in the delivery report after completion.

## Handoff

Remaining diagnostics in AI, weather, disease, scheduler/fertilizer, greenhouse
planning, field mapping, records, yield/harvest, finance, and Yathu settings
belong to their corresponding owners. The known Web compiler stall remains a
toolchain/repository-wide validation blocker, not an OTP workaround target.

## Verdict

**READY WITH LIMITATIONS**: obsolete lint configuration is corrected and
Chamoth auth behavior remains guarded; complete analyzer output, Web build, and
live Firebase Phone Auth verification remain outstanding release checks.
