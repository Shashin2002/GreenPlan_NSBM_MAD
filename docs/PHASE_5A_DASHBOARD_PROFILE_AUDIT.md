# Phase 5A — Dashboard and Profile Integration Audit

## Executive summary

This is a code audit of `dev-chamoth` at `0056724`. No live Firebase data,
Figma file, or production account was used. The app has a functional
authenticated root (`AuthSessionGate` → `Home_Screen`), but its dashboard and
profile surfaces use three independent Firestore contracts. They must not be
merged speculatively in Phase 5B.

## Canonical screen inventory

| Surface | Canonical implementation | Status |
|---|---|---|
| Auth root | `lib/stream/stream_provider.dart` | Routes signed-out users to Splash and authenticated users to Home; holds only an in-progress canonical Signup registration. |
| Dashboard | `lib/Home/Home.dart` (`Home_Screen`) | Connected to weather cache/service and `Farmers/{uid}` crop/task data. |
| Account profile tab | `Home_Screen._buildProfilePage` | Auth display name/email/avatar initial; links to farm profile, settings, privacy, logout. |
| Farm profile editor | `lib/features/farm_profile/farm_profile_page.dart` | Full editable farm questionnaire backed by lowercase `farmers/{uid}` plus offline cache. |
| Personal edit profile | `SettingsPage` | Placeholder: “Edit Profile” shows Coming Soon. |

## Dashboard audit

| Section | Current source | Status / dependency |
|---|---|---|
| Hero/greeting/weather | `AnimatedHeroSection`, cached weather then `WeatherService` | Connected; weather failures fall back to placeholder values. It does not receive the Signup `user_data` name. |
| Crop/task stats | one `Farmers/{uid}` read in `_loadDashboardData` | Connected only for the legacy capitalized farmer schema; derives task count by traversing embedded crops/weeks/tasks. Missing document yields zero/empty presentation. |
| Crops tab | `Farmers/{uid}` snapshot | Connected, with loading and empty states. |
| Quick actions | direct `MaterialPageRoute` calls | Connected to Agriculture/task creation, disease detection, market, weather, knowledge base, AI doctor, yield prediction, and field mapping where those pages exist. Feature behavior remains team-owned. |
| Analytics | local Home implementation | Present; data ownership requires a separate feature audit. |
| Profile | Firebase Auth `displayName`/email | Connected to Auth only; no `user_data` read or automatic refresh after profile edits. |

Verified risks: dashboard fetches occur from `initState`, not repeated builds, and guarded `mounted` checks exist in the initial data path. It does not surface a user-facing Firestore error state, and `Farmers` absence is indistinguishable from zero plans.

## Profile and edit-profile audit

The Home profile tab displays `FirebaseAuth.currentUser.displayName`, email,
and an initial/emoji avatar. No Firebase Storage photo integration is present.
Logout is implemented in Home and Settings and the auth stream returns the root
to Splash; imperative Login navigation is also used by those screens.

`FarmProfilePage` edits farm-specific fields such as farmer name, phone, farm
size, region, soil/irrigation, crops, equipment, market and transport. It
loads local cache first, then lowercase `farmers/{uid}`, saves cache first, and
uses Firestore merge writes when online. It queues offline changes on failures.
This is not an implementation of the Signup personal profile contract.

Settings exposes a personal “Edit Profile” item but it is explicitly a
placeholder. No canonical personal edit screen was found. Therefore Phase 5B
must not repurpose FarmProfile fields as mandatory Signup data.

## Firestore compatibility map

| Path | Calling code | Contract / operations | Compatibility concern |
|---|---|---|---|
| `user_data/{uid}` | `FirebaseRegistrationService`, privacy flow | Canonical Signup `firstName`, `lastName`, email, phone, country, uid, createdAt; create/read/delete owner-only | Dashboard/profile do not read it. |
| `users/{uid}` | `AuthRepositoryImpl` | Alternate auth repository profile/update/delete path | Not wired to canonical Signup UI. |
| `Farmers/{uid}` | Home, task/crop/yield/field modules | Crop/farmer feature data, often embedded crops/tasks | Dashboard depends on this capitalized path. |
| `farmers/{uid}` | `FarmProfilePage` | Farm questionnaire document | A fourth casing-sensitive contract; rule exists separately. |

Rules permit owner access to all four paths. They do not establish that their
schemas are equivalent. **Team decision required:** designate read/write
ownership and compatibility/migration rules before a universal profile read or
Dashboard name integration is introduced.

## Navigation map

`Splash → Login/Signup → AuthSessionGate → Home_Screen`. Signup readiness
temporarily blocks Home until `user_data` initialization succeeds. Home bottom
navigation reaches Home, Crops, task creation, Analytics, and Profile. Profile
links to Farm Profile, Settings, Privacy, and logout. Settings' Edit Profile is
disconnected/placeholder. Home's quick actions use direct routes to existing
feature pages; Designer, Calendar, and a distinct greenhouse-plan setup wizard
were not verified as canonical destinations in this audit.

## Design/Figma assessment

No Figma link, screenshot set, or design-token specification was found in the
audited repository. Existing screens use Green tones, Poppins, cards, gradient
headers, bottom navigation, loading spinners and empty crop states. Exact
layout, spacing, accessibility, and responsive conformance cannot be verified
without a supplied Figma reference. Do not infer pixel measurements.

## Hardcoded and technical-risk inventory

1. **High — schema split:** `user_data`, `users`, `Farmers`, and `farmers`
   are separate, casing-sensitive contracts.
2. **High — restart recovery:** an authenticated user lacking `user_data`
   cannot be safely classified as interrupted Signup versus legacy account.
3. **Medium — profile divergence:** Home shows Auth name/email while Farm
   Profile saves independent name/phone data; Settings personal edit is absent.
4. **Medium — dashboard failures:** `_loadDashboardData` logs Firestore errors
   and displays zero-like data instead of an explicit retry/error state.
5. **Medium — data shape coupling:** task counts assume nested crop/week/task
   arrays in `Farmers/{uid}`.
6. **Low — design evidence:** no Figma reference was available.

## Phase 5B roadmap

### 5B.1 Firebase personal profile data

- Files: a new Chamoth-owned profile repository/view model; Home profile tab;
  eventual personal editor.
- Source: `user_data/{uid}` only, after team approval of legacy fallback.
- Tests: loading, missing document, permission/network error, name refresh.
- Acceptance: existing users remain unblocked; no `Farmers` writes occur.

### 5B.2 Edit Profile

- Files: replace the Settings placeholder with a scoped personal editor.
- Fields: only verified Signup fields; do not make farm fields mandatory.
- Tests: validation, owner write failure, cancellation, Auth display-name sync
  decision, offline behavior.
- Risk: update semantics must be agreed with `AuthRepositoryImpl` owners.

### 5B.3 Dashboard dynamic data

- Files: Home dashboard adapters/widgets, only after `Farmers` owner confirms
  schema and plan/task ownership.
- Tests: empty/malformed crops, explicit error/retry, cached weather.
- Acceptance: no invented plan/task counts and no reads in repeated builds.

### 5B.4 Navigation integration

- Inventory each destination with feature owners; replace only verified
  placeholders/routes. Add widget navigation tests.

### 5B.5 UI and QA

- Compare against supplied Figma, test narrow/wide layouts, semantics, text
  scale, loading/empty/error states, and auth sign-out/session transitions.

## Outstanding decisions before Phase 5B

1. Canonical relationship/migration policy for the four profile paths.
2. Owner and schema of Dashboard greenhouse plans/tasks.
3. Whether personal edits update Firebase Auth display name and which fields
   are user-editable.
4. A Figma reference and destination ownership matrix.

## Audit validation

Validation is reported separately for the commit that adds this document. No
Android/Web build is implied by this audit document.
