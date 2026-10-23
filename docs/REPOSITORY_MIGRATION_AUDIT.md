# GreenPlan Repository Migration Audit

**Inspection date:** 2026-10-23

## A. Repository identity

| Repository | Branch | Commit |
|---|---|---|
| Source `https://github.com/chamodyha123/GreenHouse_mobile_app.git` | `main` | `0342059e20f1adbb621e5058b21d04715069a0c4` |
| Source | `dev-chamoth` | `813eb7c1d35b5d82ad8211d11e4161563b76ea22` |
| Target `https://github.com/Shashin2002/GreenPlan_NSBM_MAD.git` | `main` (fetched `origin/main`) | `a17b38477b23650660ef28ff86dbe334e3ec9e8d` |
| Target | local `dev-chamoth` at inspection | `214a988daa600d4b6e2adce318ca5fedbecb76e8` |
| Target | fetched `origin/dev-chamoth` | `ca3d47d0200864d45ce33ceace80108b298ece52` |

The reported source development commit `813eb7c1...` is not reachable from
source `main`; it is the tip of source `dev-chamoth`. The target worktree was
clean. Local target `dev-chamoth` was 11 commits ahead of its remote tracking
branch and was an ancestor of the fetched target `main`. Target `main` had
seven commits not yet in the local feature branch; the changed paths do not
overlap, and Git's merge-tree check found no conflicts.

## B. Repository differences

| Feature/File | Source Main | Target Main | Target dev-chamoth at inspection | Action | Priority |
|---|---|---|---|---|---|
| Splash / Login / Signup | Older Smart Gebere pages; the GreenPlan redesign is only in source `dev-chamoth` | GreenPlan welcome, login, and signup already exist | Same GreenPlan pages and reusable widgets already exist | Preserve target implementation; do not copy or cherry-pick source history | P2 |
| Authentication session | Legacy auth stream exists; source `dev-chamoth` adds an injectable gate | Target has `AuthSessionGate` and widget tests | Same gate and tests exist | Preserve; do not add a second auth UI or gate | P2 |
| Signup service and profile writes | Source `main` does not contain the injectable GreenPlan registration service | Target registration service creates Firebase Auth account, updates display name, then writes `user_data/{uid}` | Same implementation | Keep the target schema; profile-write failure can leave a signed-in partial account | P1 |
| Signup tests | Dedicated mocked Signup page tests are absent from source `main` and source `dev-chamoth` | No dedicated Signup page test | No dedicated Signup page test | Add only after test/build prerequisites are restored | P2 |
| Phone verification | No verified Firebase Phone Auth flow found | No `verifyPhoneNumber` / phone-auth provider flow; Signup only validates a phone string | Same | Blocked on approved Firebase project and Phone provider configuration | P1 |
| Dashboard | Existing field/crop-oriented Smart Gebere dashboard | Existing field/crop-oriented dashboard; not a greenhouse-plan dashboard | Same | Do not import another copy of the legacy dashboard; agree route contracts with feature owners | P1 |
| Profile | Farm profile and settings pages exist in source `main` | Auth repository supports basic Firebase display-name/photo updates; no dedicated account profile editor found | Same auth contract; no dedicated account profile editor found | User profile/edit UI remains incomplete; do not change Firestore schemas without agreement | P1 |
| Farm profile / records / market prices | Some modules exist in source `main` | Latest target `main` adds farm profile, farm records, and market-price files | These five main-only files are not in the inspected feature branch | Integrate latest target `main` by fast-forward; do not reimplement these modules | P1 |
| App entry point | `lib/main.dart` exists and wires providers, localization, storage, and Firebase initialization | `lib/main.dart` is absent | `lib/main.dart` is absent | Build is blocked; source startup cannot be copied as-is because it depends on old Firebase options and omitted modules | P0 |
| Localization and settings | `lib/l10n/` and `lib/settings/` exist, with Amharic/Oromo legacy translations | These directories are absent although target code imports them | Same | Restore only after owners agree on the Sri Lankan locale contract and shared dependencies | P0 |
| Knowledge library | Exists in source `main` | `Home.dart` imports it, but the target file is absent | Same | Member 9/feature owner must supply or confirm this module; do not migrate unreviewed UI | P0 |
| Firebase client configuration | Source options and Android config identify `smart-gebere-d230e` | Client-specific options are ignored/not tracked; tracked `firebase.json` still names `smart-gebere-d230e` | Same | Do not copy old credentials/config; confirm the team's approved Firebase project first | P0 |
| Environment file | `.env` is ignored and included as an asset by the manifest | `pubspec.yaml` includes `.env` as an asset; local file has non-empty API-key variables | Same | Do not copy or commit values; client-bundled keys require owner review and an appropriate backend/restriction strategy | P0 |
| Firestore contracts | Historical code uses multiple farm/user collections | Signup writes `user_data`; auth repository writes `users` and `Farmers`; other modules also reference `farmers` | Same | Preserve collection names; reconcile ownership and deletion behavior before schema or data changes | P1 |
| CI | Source-specific setup | CI validates `main` PRs, uses `develop` for push triggers, and builds web with `.env.example` | Same | Align push triggers with the team's branch policy separately; it does not fix the missing app entry point | P2 |

## C. Missing features and status

### Missing and required

- A tracked Flutter app entry point is missing from both target branches. `flutter
  build web --no-pub` fails with `Target file "lib\main.dart" not found`.
- Target source files import missing `lib/l10n/app_localizations.dart`,
  `lib/settings/settings_page.dart`, and
  `lib/features/knowledge_base/knowledge_base_page.dart`. These imports prevent
  the project from compiling; localization and knowledge-library ownership
  must be resolved before restoring them.
- A user account profile/edit screen and actual Firebase Phone OTP flow are
  not present.
- At inspection, no dedicated Signup widget tests were present.

### Present but incomplete

- Signup creates the Firebase Auth user before Firestore profile initialization.
  `AuthSessionGate` follows Firebase auth state without waiting for that profile
  write; a Firestore failure can therefore expose an incomplete account to the
  authenticated flow. This needs an agreed onboarding/security contract before
  changing behavior.
- Login, Signup, profile repository methods, and the legacy `AuthService` are
  separate Firebase entry points. Signup writes `user_data`, while the
  repository's signup path writes `users` and `Farmers`.
- Account deletion removes `users/{uid}` and `Farmers/{uid}` before deleting
  Firebase Auth, but does not remove the `user_data/{uid}` document written by
  the Signup page and has no rollback if an intermediate delete fails.
- The existing dashboard is crop/task-oriented rather than greenhouse-plan
  oriented. Its desired route destinations depend on other developers'
  modules.
- The target `firebase.json` identifies the historical project
  `smart-gebere-d230e`, while project-specific client files are ignored and
  absent. Firebase project authorization/configuration is unresolved.
- The ignored local `.env` contains non-empty API-key variables and is included
  by `pubspec.yaml` as a Flutter asset. The key values were not printed or
  copied. Any values included in a client build are recoverable by its users.

### Present in the target and preserved

- GreenPlan Splash, Login, Signup, reusable auth widgets, and the auth-session
  gate are already on target `dev-chamoth`; the previous source `dev-chamoth`
  commit is not needed to obtain them.
- Login, Splash, and session-gate widget tests exist, but their current test
  files cannot all compile because the target localization and imported feature
  files are absent.
- Firebase Auth / Firestore repository and use-case abstractions, rules, and
  existing crop/task features remain in target code. No cloud data was changed.
- Latest target `main` contains farm profile, records, and market-price work
  absent from the inspected `dev-chamoth` commit. These changes are on separate
  paths and can be integrated without overwriting them.

### Obsolete or deliberately not migrated

- No old Firebase client options, Android service file, or API-key values were
  copied. Source configuration points to the historical project and is not
  evidence of authorization for the target team.
- The old Ethiopian locale/settings behavior and field-farming dashboard were
  not copied as GreenPlan replacements. Target code and ownership still need
  their shared modules and route contracts.
- No duplicate authentication pages, cloud collection migrations, or
  other developers' feature screens were introduced.

## D. Integration risks

1. **Build/configuration blocker:** no `lib/main.dart` or target Firebase client
   configuration exists in the tracked target tree. The source entry point
   initializes the old Firebase project and imports source-only settings and
   localization modules; copying it would be unsafe.
2. **Missing shared imports:** the target dashboard and feature code reference
   localization, settings, and knowledge-library files missing from target
   `main` and `dev-chamoth`.
3. **Firebase/schema compatibility:** `firebase.json` names
   `smart-gebere-d230e`; Signup, auth repository, and farm services use
   `user_data`, `users`, `Farmers`, and `farmers`. No cloud collection was
   renamed, merged, or deleted.
4. **Registration race / account deletion:** an auth event can arrive before
   profile creation finishes; deletion does not cover the Signup profile
   collection. Fixes require an explicit account lifecycle and schema contract.
5. **Client secrets:** the ignored `.env` is packaged as an asset. The local
   values were not exposed in this report; bundling them in a client build does
   not protect them.
6. **Feature ownership:** dashboard destinations, knowledge library, settings,
   and AI/API integration intersect work assigned to other developers.
7. **Branch integration:** latest target `main` is seven commits ahead of the
   inspected local `dev-chamoth`. The main-only changes have no path overlap;
   a fast-forward is safe. The local branch was also 11 commits ahead of
   `origin/dev-chamoth`, so a normal push must be checked against the freshly
   fetched remote before publishing.

## E. Migration order

1. **Completed:** merged fetched target `main` into `dev-chamoth` without
   conflicts, preserving the farm/profile/business feature commits.
2. Have the team confirm the Firebase project, supported locales, app startup
   contract, and owners for missing shared modules. Do not use the source
   project's Firebase options.
3. Restore a coherent app entry point and its shared imports from team-approved
   sources; verify the project can analyze, test, and build before expanding
   auth work.
4. Add dedicated injected Signup tests, then resolve partial-registration and
   profile deletion behavior with the agreed account lifecycle/schema.
5. Implement phone OTP only after Firebase Phone Auth is enabled and its
   verification UX and tests are agreed.
6. Align dashboard/profile routes with established feature contracts; review
   API-key handling with the service owners before producing client builds.

No legacy application code or configuration is safe to migrate until the
blocking shared-app and Firebase decisions above are resolved. This audit does
not modify application code or cloud data.

## Baseline validation at inspection

- `flutter test --no-pub`: **57 passed; 3 test files failed to compile**. The
  failures trace to missing localization/imported feature files.
- `flutter analyze --no-pub`: **858 issues** (99 errors, 88 warnings, 671
  infos); missing app imports account for multiple errors.
- `flutter build web --no-pub`: failed because `lib/main.dart` is absent.
- `git diff --check`: passed.

## Post-audit safe changes

- Added injected Signup widget tests for required fields, terms consent,
  submitted profile values, Firebase errors, and duplicate-submit prevention.
- Removed the Login and Splash tests' unused dependency on the absent app
  localization package. Production localization behavior was not changed.
- Focused auth page tests: **22 passed**.
- Full suite: **79 passed; 1 test file failed to compile** because
  `Home.dart` imports missing shared modules, starting with
  `lib/settings/settings_page.dart`.
- Static analysis: **847 issues** (91 errors, 88 warnings, 668 infos). Remaining
  errors are existing missing shared imports and other project issues.
- After the target `main` merge, analysis reports **951 issues** (97 errors,
  89 warnings, 765 infos).
- Both `flutter build web --no-pub` and `flutter build apk --debug --no-pub`
  fail because `lib/main.dart` is absent.
- `git diff --check origin/main...HEAD` passed. No production auth, Firebase,
  Firestore, or configuration code was edited; the five target-main feature
  files were merged intact.
- No Flutter app was connected to DTD, so hot restart was unavailable.
