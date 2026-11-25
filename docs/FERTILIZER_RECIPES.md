# Fertilizer recipes

Production Home injects `FirestoreFertilizerRecipeRepository` into the existing
calculator. The in-memory repository is used only by the development preview and
tests. Authentication itself is unchanged.

## Cloud contract

`users/{uid}/fertilizer_recipes/{recipeId}` contains exactly:

| Field | Value |
| --- | --- |
| `product` | `npk202020`, `calciumNitrate`, or `potassiumSulfate` |
| `plantCount` | Positive integer |
| `waterPerPlantMl` | Positive finite number, ml |
| `concentrationGramsPerLitre` | Number from 0.5 through 4, g/L |
| `tankCapacityLitres` | Positive finite number, L |
| `savedAt` | Firestore server timestamp |

Calculated quantities are not stored. Reopening restores the product and inputs,
then uses `FertilizerMixCalculation` to recompute results. Saving a new recipe
creates a new document; editing existing documents is not offered. Each recipe
card offers Reopen and confirmed Delete. Rules allow owner reads/deletes and
validated owner creates. Unrelated rules are preserved.

The exact rules diff is the single new nested
`match /fertilizer_recipes/{recipeId}` block in `firestore.rules`, inside the
existing `match /users/{uid}`. It reuses the existing `isOwner(uid)` helper:

| Operation | New recipe permission |
| --- | --- |
| Read/get/list | `isOwner(uid)` |
| Create | `isOwner(uid) && validRecipe()` |
| Delete | `isOwner(uid)` |
| Update | Always denied |

The incremental Delete change inside that existing recipe match is exactly:

```diff
-        allow update, delete: if false;
+        allow delete: if isOwner(uid);
+        allow update: if false;
```

Owner reads and `validRecipe()` create validation are unchanged by Delete.

`validRecipe()` requires exactly the six fields above, the three enum names,
positive integer plant count, positive finite water/tank values, concentration
within the existing calculator range, and `savedAt == request.time` as a
timestamp. Server timestamp transforms satisfy this check. Extra calculated
fields and client-selected timestamps are rejected. The existing parent/profile,
farmer and default-deny rules are unchanged. No alternative schema is proposed.

## Account and offline behavior

Each repository captures a UID and always uses that UID's collection path.
Reads/writes check the current Firebase Auth UID. Logout/account changes clear
calculator inputs, close child recipe/checklist routes, and remove the old
library view. Reopen the calculator from Home for the new account.

Firestore handles caching and queued writes; there is no Hive/preferences recipe
cache or second synchronization queue. Cache queries use the owner-specific
collection path. This feature does not change global Firestore cache settings or
purge other features' caches. Native Firestore disk caching and web's default
memory cache retain their existing platform behavior. In particular, pending web
writes are not promised to survive a browser restart.
See [Firestore's offline/cache behavior](https://firebase.google.com/docs/firestore/manage-data/enable-offline).

Save stays disabled until its write completes or fails. The UI says it is waiting
for cloud confirmation and does not time out a queued write into a false failure
or permit a duplicate retry while that write remains in flight. Saved Recipes
remains available, labels pending documents, and labels cached lists (including
empty cached lists that may be incomplete). The success message is shown only
after the Firestore write future completes. A permission failure leaves inputs
intact and permits retry. Switching accounts suppresses the old operation's
success/failure message. Pending writes retain their original owner path; rules
never allow the new user to write the old user's collection.

Delete first shows the selected product, inputs and saved time alongside
"Delete this recipe? This cannot be undone." Cancel (initial keyboard focus)
does not issue a write. Confirmation calls the same owner-bound library's delete
method; it deletes only the selected recipe document. The adapter rejects IDs
that could contain a document path. Neither confirmation nor deletion can move
an action to another user's path.

Each deletion remains visible with a progress indicator and pending-cloud text
until its SDK future is acknowledged. Its Delete/Reopen actions are disabled,
while other recipe cards remain available. Duplicate repository calls share the
same in-flight future. Transient operation status lives with the repository, so
leaving/reopening Saved Recipes within the calculator session retains it. This
is not a second sync system: Firestore still owns the write queue and rollback.
Pending operation UI status is not persisted across a full app restart or a new
calculator session. Only confirmed deletion persistence is claimed by the
restart tests.

An optimistically removed document remains represented by its pending card.
Missing-document snapshot metadata alone does not prove deletion is confirmed;
the SDK future is the acknowledgement boundary. A rejected write keeps/restores
the recipe card, displays failure and offers Retry delete (with confirmation
again). A cloud success message appears only after acknowledgement, and the
last confirmed deletion leads to the normal empty state. Account changes close
an open confirmation dialog, clear operation view state, and suppress old
success/error messages. The SDK cannot cancel a write already submitted to its
original owner path.

Saving and checklist completion do not change inventory, record application,
complete schedules, send notifications, or run timers.

## Local checks

From the repository root:

```powershell
flutter analyze lib/features/growing_operations test/features/growing_operations
flutter test test/features/growing_operations
flutter test
npm.cmd ci --prefix test/firestore_rules --no-audit --no-fund
npm.cmd test --prefix test/firestore_rules
flutter run -d edge -t lib/main.dart --web-port 53744
```

Rules tests use `firebase.recipes-test.json`, loopback port 8186, and the isolated
`demo-greenplan-recipes` project. They require Java 17+ with the locked Firebase
CLI 14 dependency. No production credentials or deployment are used. Test
fixtures cover valid writes, a fresh client's reads, two owners, anonymous
access, malformed fields, extra fields, missing fields, timestamps, update
denial, unauthorized delete denial, offline pending/acknowledged saves/deletes,
rejected-delete rollback, and separate SDK write/read/delete processes
to verify persistence across a client process restart. Flutter fake tests cover adapter
serialization/recreation and view state; these are not live cloud verification.

## Integration and manual acceptance

The updated `firestore.rules` must be separately reviewed and deployed to the
approved Firebase project before cloud saving works if its deployed rules still
match the original default-deny recipe policy. No rules were deployed, indexes
changed, authentication changed, or live cloud recipes written by this task.
The single-field `savedAt` query uses Firestore's normal single-field index;
custom index exemptions in the live project were not inspected.

At the production URL, review calculator, Saved Recipes, and checklist at 320 px,
desktop widths, and 2x text. Check Tab/Shift+Tab focus, Enter/Space activation,
disabled save/Finish states, readable status text, and scrolling with no clipping.
After an independently authorized rules deployment, verify with two real test
accounts: save and confirm, restart the app and reopen, switch accounts and
confirm isolation, log out during a pending save, and reconnect after an offline
save. Review the Delete dialog and Cancel without changing existing live recipes.
For a separately authorized disposable live fixture, also verify confirmed Delete,
offline pending/rejection recovery, logout/account changes during confirmation
and pending deletion, and absence after restart. Verify rejected writes never show cloud success. Actual browser restart
and live Firebase persistence are acceptance checks, not proven by fakes or the
isolated emulator suite.

## Results from this implementation

- Affected feature analysis: no issues. Repository-wide analysis: 330 baseline
  diagnostics remain outside this feature.
- Focused Flutter tests: 30 passed. Full Flutter suite: 202 passed.
- Isolated Firestore emulator tests: 10 passed with exit code 0, including separate client-process
  save/delete restart, owner delete isolation, offline acknowledgement and
  rejected-delete rollback. Permission denials in the console are expected
  negative fixtures (invalid writes, anonymous/other owners, forbidden updates,
  and a temporary demo-only deny-delete policy for rollback). Emulator test tokens are
  fixtures and do not verify real Firebase authentication or deployed rules.
- Production Edge app: `http://localhost:53744`, launched from `lib/main.dart` and left running.
- User-reported manual checks passed for 320 px / 2x text, visible keyboard focus,
  Tab/Shift+Tab, keyboard buttons/checkboxes, and Saved Recipes displayed state.
  The new Delete confirmation dialog, keyboard access, 320 px / 2x text and Cancel
  leaving a live recipe unchanged also passed user-reported review. No live
  recipe deletion was confirmed during verification.
- Live cloud save/delete/restart/two-account tests remain unconfirmed. Source-only
  commits and a normal push to `origin/dev-sudeesha` were separately authorized
  on 1 November 2026. This does not authorize rules deployment or changes to live
  Firebase configuration/data.

The [deployed-rules review](FIRESTORE_RECIPE_RULES_REVIEW.md) records HTTP 403
for active release reads and listing on `smart-gebere-d230e`. Obtain the latest
deployed source with an authorized account and preserve newer shared rules
before any separately approved deployment. CLI login and passing emulator tests
do not establish deployed-rules compatibility or live cloud verification.

Local tooling note: Firebase CLI 14 left its demo Java emulator process running
after reporting shutdown on Windows. It was stopped only after verifying its
demo project ID, emulator JAR and this repository's absolute rules path. If port
8186 is occupied on a later run, inspect and close that demo emulator before
retrying; do not terminate unrelated Java processes.

The rules runner was verified with Node 24.12.0. It explicitly terminates fixture
SDK clients and uses Node's `--test-force-exit` after all tests/hooks finish:
Firebase/HTTP SDK handles otherwise kept this Windows test worker alive after
all assertions completed. This flag does not bypass assertions, hooks or failed
test exit codes. The emulator CLI then shuts down its services. The production
Edge process is independent and is not stopped by test cleanup.

Files changed for Delete: `firestore.rules`, the domain recipe-library interface,
the Firestore recipe adapter, Saved Recipes page, recipe adapter/widget tests,
new `delete_fertilizer_recipe_test.dart`, rules tests, restart fixture client,
the isolated test runner package/lockfile, and this runbook. Earlier uncommitted
calculator/checklist/Home work is preserved; Delete does not change those flows.
