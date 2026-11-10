# Fertilizer Schedule delivery plan

Branch: `dev-sudeesha`; base: `737c1d4`. Preserve existing published history.
Use the configured Git identity. Stage only the paths/hunks below, review the
staged diff, and run `git diff --cached --check` before each commit.

1. `refactor(schedule): add compact batch summaries and status presentation`
   - `lib/features/growing_operations/presentation/fertilizer_schedule_widgets.dart`
   - `test/features/growing_operations/fertilizer_schedule_widgets_test.dart`
   - Standalone presentation helpers and their batch/filter/responsive tests.
2. `feat(schedule): support Designer references and transactional deletion`
   - `lib/features/growing_operations/domain/fertilizer_feeding_entry.dart`
   - `lib/features/growing_operations/domain/fertilizer_schedule_repository.dart`
   - `lib/features/growing_operations/data/firestore_fertilizer_schedule_repository.dart`
   - `test/features/growing_operations/firestore_fertilizer_schedule_repository_test.dart`
   - Only the deletion test-double members in `test/features/growing_operations/fertilizer_schedule_page_test.dart`.
   - Keep the repository interface and its test implementation buildable together.
3. `feat(schedule): integrate Designer and improve feeding workflow`
   - `lib/features/growing_operations/presentation/fertilizer_schedule_page.dart`
   - Remaining changes to `test/features/growing_operations/fertilizer_schedule_page_test.dart`
   - `test/features/greenhouse_designer/greenhouse_designer_flow_test.dart`
   - `test/Home/home_feature_sections_test.dart`
   - Designer navigation/refresh, responsive UI, filters, deletion confirmation/recovery and regressions.
4. `feat(schedule): validate Designer crops and allow owner deletion`
   - `firestore.rules`
   - `test/firestore_rules/schedules.test.cjs`
   - Preserve create/update restrictions and verify owner-only deletion in isolated fixtures. No deployment.
5. `docs(schedule): record verified delivery and deployment limitations`
   - `COMMIT_PLAN.md`
   - `docs/FERTILIZER_SCHEDULE_CONTRACT_PROPOSAL.md`
   - `docs/FERTILIZER_SCHEDULE_VERIFICATION.md`
   - `docs/FERTILIZER_SCHEDULE_UI_UX.md`
   - `docs/FERTILIZER_SCHEDULE_DELIVERY.md`

The first two commits provide independently tested helpers/repository capabilities;
the third wires them into the screen. Tests stay with the corresponding change.
No temporary production stubs, empty commits or history rewrites are required.

Exclude `android/gradle.properties`, secrets, local configuration, generated files,
logs, caches and build outputs. Keep excluded changes locally. Fetch origin and
check divergence again before a normal push only to `origin dev-sudeesha`.
