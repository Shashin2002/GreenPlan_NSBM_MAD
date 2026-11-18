# GreenPlan — Codex Handover

**Snapshot date:** 2026-11-12  
**Repository:** `D:\GreenPlan_NSBM_MAD` (`GreenPlan_NSBM_MAD`)  
**Purpose:** Compact context for continuing this project in a new Codex chat.

## Project

GreenPlan is a Flutter/Dart farming assistant adapted from Smart Gebere. It contains authentication/onboarding, dashboard/navigation, crop library and recommendations, AI crop advice/disease diagnosis, schedules/tasks/calendar/harvest, weather/location, field mapping/yield prediction, greenhouse design, fertilizer operations, profiles/records/finance, market prices, notifications, privacy, and knowledge features.

Stack: Firebase Auth/Firestore/Storage, Provider, GetIt, Hive, Gemini AI, HTTP weather services, Geolocator, `fl_chart`. Package is still `smart_gebere`; `pubspec.yaml` says Dart `^3.5.4`. Android/iOS/Web/Windows/macOS folders exist; iOS build requires macOS/Xcode.

Main code: `lib/core/` shared services; `lib/features/` modules; `lib/Home/` dashboard; `lib/auth/`, `lib/onboarding/`, `lib/splash/`, `lib/stream/` app entry/session; `lib/task_management/`, `lib/scheduling/` farm workflows; `lib/settings/`, `lib/l10n/` settings/localization; `test/` automated tests.

Some docs still describe the original Ethiopian Smart Gebere app or older feature states. Verify claims against current code. Features relying on Firebase, AI, weather, or device notifications may need configuration and live validation; their presence in the UI is not proof they are production-ready.

## Shashin’s recorded work

Git history (commits attributed to Shashin) shows work across:

- **Foundation:** platform/dependency setup, theme/content foundations, offline cache/connectivity, shared error handling/validation, and handover/ownership materials.
- **Dashboard/navigation:** dashboard redesign and widgets, quick actions/crop destinations, auth/session navigation, farming calendar and harvest tracking.
- **Auth:** login/signup/OTP and session flow improvements.
- **AI/localization:** AI Crop Advisor/Doctor, disease diagnosis, multilingual responses and saved AI reply language, app-help context, account-data summaries, greenhouse advice; an opt-in live multilingual smoke check is in history.
- **Farm modules:** crops/recommendations, tasks/scheduling, weather/location, profiles/records, finance, greenhouse designer, market prices, notifications.
- **Settings/docs/UI:** appearance/settings, localization resources, responsive/UI refinements, About Us, buyer/sale flows, feature audits, roadmaps, and verification reports.

This is a history-based summary, not a claim of sole authorship of every feature. Commits use focused `feat`/`fix`/`style`/`test`/`docs`/`chore` messages. History also contains agent checkpoints, merges, and backups; don’t cherry-pick those without inspecting their changes.

## Branch and Git snapshot

Current branch at inspection: `feature/shashin-foundation-clean`, **7 commits ahead** of its remote. It includes merges from `dev` and `dev-chamoth`; recent history includes Sri Lanka onboarding configuration and post-merge fixes. `feature/shashin-foundation` is the other Shashin branch with broad foundation/feature work. Local `dev` was 159 commits behind `origin/dev`, local `main` 72 behind `origin/main`. These are historical counts: check `git status`, remotes, and graph before syncing or pushing. `backup/*` and `restore/*` branches are recovery references; leave intact.

### Uncommitted work seen at inspection

Preserve and inspect before editing, staging, committing, or running commands that rewrite generated files.

- **Staged:** `lib/features/ai_doctor/ai_crop_doctor_page.dart` — speech locale passed through `SpeechListenOptions`.
- **Unstaged app files:** `lib/Home/Home.dart`, `lib/Home/cropdetailpage.dart`, `lib/features/greenhouse_designer/presentation/greenhouse_setup_page.dart`, `lib/features/personal_profile/edit_personal_profile_page.dart`, `lib/onboarding/onboarding_page.dart`.
- **Unstaged tests:** `test/auth/login/login_onboarding_navigation_flow_test.dart`, `test/auth/login/login_session_navigation_test.dart`, `test/features/chamoth/stream/auth_session_gate_test.dart`, `test/features/farm_records/farm_record_greenhouse_link_test.dart`.
- **Dependencies/platform output:** `pubspec.lock`, `macos/Flutter/GeneratedPluginRegistrant.swift`, `windows/flutter/generated_plugin_registrant.cc`, `windows/flutter/generated_plugins.cmake`.

These are the snapshot from 2026-11-12; recheck. `pubspec.lock` then required Dart `>=3.13.0`/Flutter `>=3.44.0`, unlike `pubspec.yaml`’s Dart `^3.5.4`; check installed SDK and lockfile before resolving/building.

## Current IDE focus

Open tabs reported by Shashin: `lib/features/personal_profile/edit_personal_profile_page.dart`, `lib/Home/cropdetailpage.dart`, `lib/onboarding/onboarding_page.dart`, `test/auth/login/login_onboarding_navigation_flow_test.dart`, and `test/auth/login/login_session_navigation_test.dart`. Open tabs alone don’t prove changes or passing tests.

## Setup and cautions

- Start with `README.md` and `docs/SETUP.md`. `.env` is local/ignored; use `.env.example` as the template. Never commit API secrets or service-account credentials.
- Firebase collections include case-sensitive names such as `user_data`, `users`, `Farmers`, and `farmers`. Check ownership and current Firestore rules before remote testing; don’t loosen/deploy rules without review.
- Setup docs say AI/weather clients need service keys and there is no trusted backend key-management replacement in this repo. Live integrations may not work without approved configuration.
- `docs/GREENPLAN_FULL_FEATURE_AUDIT.md` and `docs/GREENPLAN_IMPLEMENTATION_ROADMAP.md` describe gaps/acceptance criteria, including account-scoped data, cloud/offline reconciliation, greenhouse feasibility/lifecycle, and reminder delivery. They are dated; confirm against code.
- `handover/HANDOVER.md`, `COMMIT_PLAN.md`, and `handover/ownership.json` describe team source-package handover. Packages are not standalone apps; ownership manifest is authoritative.

## Continue in a new Codex chat

1. Check `git status --short --branch`, staged/unstaged diffs, current SDK, and relevant source/tests. Preserve all existing changes; don’t reset/clean/revert or overwrite user work.
2. Confirm target branch/PR and inspect ancestry before merge, rebase, cherry-pick, or push.
3. Follow existing localization, navigation, Firebase, and state-management patterns. Compare old docs with code.
4. Don’t run tests/builds unless requested or necessary for an authorized code change. Report commands and results accurately; historical reports are not current verification.
5. Before handoff, summarize changed files, checks performed, and remaining issues.

**Report verification:** This is a repository/Git-history summary. No app files were changed for the report; no tests, analysis, or builds were run. Recheck the dated branch/working-tree snapshot before acting.
