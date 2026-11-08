# Fertilizer Schedule delivery verification

Reviewed on 2026-11-04 on `dev-sudeesha`, starting from `737c1d4`. That published
commit already contained the original schedule model, repository, UI, navigation,
rules and tests. This delivery adds the pending corrections; it does not recreate
or rewrite that history. See `COMMIT_PLAN.md` for the five coherent commit groups.

## Fresh delivery checks

- Changed Dart files formatted. Focused analysis of growing_operations, its tests,
  the Designer flow test and Home navigation test: **No issues found**.
- Focused Flutter suite: **71 passed**. This covers calculator/checklist/recipes,
  schedule domain/repository/UI, Designer-to-Schedule first use and Home navigation.
- Full Flutter suite: **297 passed**.
- Isolated Firestore emulator: **19 passed, 0 failed** on localhost:8186 with
  `demo-greenplan-recipes` fixtures. Includes crop-reference ownership/reordering,
  schema/status restrictions, offline transaction rejection, independent SDK
  restart persistence and owner-only deletion in every status.
- Repository-wide analysis: **360 pre-existing diagnostics outside this feature**;
  the repository-wide analyzer is not clean. The changed files' focused analysis
  is clean. No unrelated diagnostic cleanup is included.
- `git diff --check` and per-commit `git diff --cached --check` are required.

The initial concurrent focused/full Flutter invocation collided in the shared
compiler cache (`PathExistsException`, errno 183). The colliding focused process
was stopped; the subsequent focused run alone passed all 71 tests. The full run
passed all 297 tests. A failed invocation is not presented as passing.

The Windows emulator runner again stalled after printing the complete passing
summary. Its exact demo Java process was identified and stopped; the runner then
returned 0. This verifies the test assertions, not reliable automatic emulator
shutdown. No repeated stalled run, live fixture or live deletion was used.

Local ignored logs are `.dart_tool/schedule-delivery-analysis.log`,
`schedule-delivery-analysis-repository.log`, `schedule-delivery-focused-serial.log`,
`schedule-delivery-full.log` and `schedule-delivery-rules.log`. Logs and build/cache
outputs are excluded from commits.

## Production browser and remaining checks

Production entry point `lib/main.dart` launched in Edge at
**http://127.0.0.1:7361**, with main-method startup, storage initialization and
connectivity confirmed. This is a debug browser run of the production entry point,
not a release build. The app remains running for review.

Available tool controls were inspected: there is no connected browser automation
tool. Widget tests and startup/HTTP checks do not constitute browser visual
acceptance. Pending manual checks are:

1. Authenticated production Schedule at desktop and 320 px / 2× text: spacing,
   long names/notes, keyboard focus, full batch expansion and action accessibility.
2. Disposable owned entries: create/edit/cancel/complete/delete, confirmation
   cancellation, failed/offline operations and logout/account-switch behavior.
3. Device timezone/DST behavior, browser restart/offline persistence and actual
   deployed-rule access. Emulator SDK restarts do not prove live browser persistence.

Firebase rules have **not been deployed**. Where deployed rules still deny
Designer references or deletion, those live operations remain blocked. No live
persistence or deletion success is claimed. Schedule deletion does not address
recursive account erasure; uppercase `Farmers`, lowercase `farmers` and nested
schedule/recipe cleanup gaps remain documented in the earlier audit.

Calculator math, authentication and unrelated work remain preserved. The local
`android/gradle.properties` change is intentionally excluded. Commit/push is
authorized for this delivery only; Firebase deployment is not authorized.
