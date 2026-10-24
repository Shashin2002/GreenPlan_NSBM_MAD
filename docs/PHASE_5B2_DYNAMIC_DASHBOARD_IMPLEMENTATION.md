# Phase 5B.2 — Dynamic Home Dashboard Integration

## Architecture and sources

`Home_Screen` reads its summary from the existing case-sensitive
`Farmers/{authenticated uid}` document only. `DashboardSummary` is the
schema-safe read model: it counts valid embedded `crops`, then embedded
`weeks[].tasks`. A missing document or missing/malformed lists is an empty
summary, not a fabricated activity count. Existing crop detail UI remains a
live Firestore stream of that same document.

The Dashboard does not read or write `users/{uid}`, lowercase `farmers/{uid}`
or `user_data/{uid}` for crop/task data. `user_data/{uid}` is read only for the
personalised greeting through the Phase 5B.1 profile gateway. It falls back to
Firebase Auth display name, then email.

## Implemented behaviour

- Summary loading is performed outside `build`, scoped to the active Firebase
  Auth uid, and ignores late results for a signed-out or switched account.
- Logout/account switching clears the displayed crop/task values immediately.
- Permission-denied and recoverable read failures show an accessible message
  and Retry action. Weather remains independently available.
- Missing `Farmers` data reports zero crops and zero total tasks. The existing
  crop page describes the empty crop-plan state and provides its existing plan
  creation route.
- Parsing accepts only maps/lists at each verified nesting level, so malformed
  documents do not crash the dashboard. The crop list stream also renders a
  retryable error presentation.
- The weather integration is unchanged: it uses the existing weather service,
  which returns fresh or cached weather and guards its own location/network
  fallback. No weather request is made from `build`.

## Task semantics and limitations

The verified Farmer contract only exposes a list of task strings per crop
week. The dashboard therefore reports **Total Tasks** only. It does not claim
upcoming, completed, overdue, due-today, greenhouse, archived, or cached task
metrics because the repository has no verified fields for them. Crop deletion
removes an array item; no archived marker is currently established.

## Navigation status

The preserved Home routes connect to existing implementations: task/plan
creation, crop advisor, disease detection, market prices, weather advisor,
knowledge base, AI crop doctor, yield prediction, field mapping, farm profile,
settings, privacy and logout. Calendar, a separate designer, and a confirmed
greenhouse-plan destination are not established by the current repository and
were not invented.

## Automated coverage

`test/Home/dashboard_summary_test.dart` verifies nested crop/task counts and
missing/malformed data safety. Firebase is not used by this test. Full widget
tests for Firebase permission/network emulation, user switching, navigation,
and subscription cleanup remain dependent on a fake injectable Home gateway;
the production Firebase configuration is deliberately not exercised by tests.

## Validation

The requested validation commands were run in this workspace after the change:
`flutter pub get`, `flutter test --no-pub`, `flutter analyze --no-pub`, and
focused dashboard tests/analyzer checks. Build validation and final command
results are recorded in the delivery report after they complete. No Firebase
rules, schemas, collections, credentials, generated files, or build output are
changed by this phase.

## Phase 5B.3 readiness

The dashboard now has a contained, testable summary parser and safe async
state handling. Phase 5B.3 can add richer task metrics only after the Farmer
data owner defines task status/date and any greenhouse/archive fields.
