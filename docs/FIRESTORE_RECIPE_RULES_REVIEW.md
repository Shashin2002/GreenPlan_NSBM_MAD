# Firestore recipe rules review

Review date: 1 November 2026 (Asia/Colombo). Branch: `dev-sudeesha`.
Local baseline: `f16db97d4445aa3d9c3c192ef6744cb157a894e6` (HEAD at review time).
Status: local proposal reviewed; deployed-source comparison unavailable. No deployment authorized or performed.

## Runtime identity and explicit target

Read-only Edge DevTools inspection of `http://localhost:53744/` returned:

```json
{
  "name": "[DEFAULT]",
  "projectId": "smart-gebere-d230e",
  "appId": "1:530152096547:web:edd671227b281d91008296"
}
```

This is the running Firebase SDK's app identity, not only a source-code assumption.
`lib/main.dart` uses `productionEnvironmentConfig()`, which takes its Firebase
options from `lib/firebase_options.dart`; both agree with the runtime identity.
The recipe adapter uses the default `FirebaseFirestore.instance`.
Read-only inspection of that running modular Firestore SDK instance also
confirmed `projectId: smart-gebere-d230e`, `databaseId: (default)` and
`host: firestore.googleapis.com` (not an emulator endpoint).

Explicit deployment target: project **`smart-gebere-d230e`**, database
**`(default)`**, rules source **`firestore.rules`**, configuration **`firebase.json`**.
There is no `.firebaserc` in the repository. The Flutter platform metadata in
`firebase.json` is not a deployment alias; use the explicit `--project` below.
The separate `firebase.recipes-test.json` / `demo-greenplan-recipes` configuration
is exclusively for emulator tests and is not the deployment target.

## Deployed-rules access result

The existing Firebase CLI account is `sudeesharavisara2@gmail.com`. Read-only
Rules Management API requests with that account returned HTTP 403,
`The caller does not have permission`, for all three endpoints:

- `GET https://firebaserules.googleapis.com/v1/projects/smart-gebere-d230e/releases/cloud.firestore`
- `GET https://firebaserules.googleapis.com/v1/projects/smart-gebere-d230e/releases/cloud.firestore/(default)`
- `GET https://firebaserules.googleapis.com/v1/projects/smart-gebere-d230e/releases`

No active ruleset name, release timestamp or deployed source could be retrieved.
The exact reason for the access denial beyond that API message was not established.
Deployment permission was not tested and must not be inferred from CLI login or
from the app's ordinary Firestore access.

A principal with read access to the active release and source (for example,
Firebase Rules Viewer) needs to retrieve/export the current default-database
rules. Required read permissions include `firebaserules.releases.get`,
`firebaserules.releases.list` and `firebaserules.rulesets.get`.
No IAM changes or new login were performed.

## Full local proposal

**This diff is against review-time local HEAD, not against deployed rules.** It is the complete
`git diff --unified=1 f16db97 -- firestore.rules`: 25 added lines, no removed lines. It includes
save/create validation, list/get access and delete, not just the delete addition.

```diff
diff --git a/firestore.rules b/firestore.rules
index 9869c76..3d6dff4 100644
--- a/firestore.rules
+++ b/firestore.rules
@@ -19,2 +19,27 @@ service cloud.firestore {
       allow read, write: if isOwner(uid);
+
+      // Preparation recipes only. No inventory or application records.
+      match /fertilizer_recipes/{recipeId} {
+        function validRecipe() {
+          let data = request.resource.data;
+          return data.keys().hasAll(['product', 'plantCount', 'waterPerPlantMl',
+              'concentrationGramsPerLitre', 'tankCapacityLitres', 'savedAt'])
+            && data.keys().hasOnly(['product', 'plantCount', 'waterPerPlantMl',
+              'concentrationGramsPerLitre', 'tankCapacityLitres', 'savedAt'])
+            && data.product in ['npk202020', 'calciumNitrate', 'potassiumSulfate']
+            && data.plantCount is int && data.plantCount > 0
+            && data.waterPerPlantMl is number && data.waterPerPlantMl > 0
+            && data.waterPerPlantMl - data.waterPerPlantMl == 0
+            && data.concentrationGramsPerLitre is number
+            && data.concentrationGramsPerLitre >= 0.5
+            && data.concentrationGramsPerLitre <= 4
+            && data.tankCapacityLitres is number && data.tankCapacityLitres > 0
+            && data.tankCapacityLitres - data.tankCapacityLitres == 0
+            && data.savedAt is timestamp && data.savedAt == request.time;
+        }
+        allow read: if isOwner(uid);
+        allow create: if isOwner(uid) && validRecipe();
+        allow delete: if isOwner(uid);
+        allow update: if false;
+      }
     }
```

## Unrelated/shared rules

Against local HEAD there are no unrelated rules changes. These existing blocks
are unchanged: helpers `isSignedIn` / `isOwner`, owner access to `/user_data/{uid}`,
`/users/{uid}`, `/Farmers/{uid}`, `/farmers/{uid}`, and the default-deny catch-all.
Their pre-existing profile write policies have not been broadened or tightened.
Only `/users/{uid}/fertilizer_recipes/{recipeId}` is added. Owner reads cover both
get and list. Creates require exactly the product/four inputs/server timestamp;
updates are denied; deletes require ownership and do not touch other records.

Newer shared/cloud rules cannot be identified or certified as preserved without
the deployed source. No local rules were overwritten, and no shared/cloud rules
were changed during this review. Do not treat the local HEAD version as the live
baseline. Before deployment, retrieve the latest source and merge only the recipe
block into it while retaining newer shared rules, then review the **entire**
resulting live-to-proposed diff and rerun the isolated rules tests. Review any
overlapping allow matches in that source too; an explicit false update rule
cannot revoke another matching allow.

CLI deployment replaces the selected database's ruleset; it does not merge the
recipe block into the existing cloud source. The comparison gap therefore remains
a prerequisite to a preservation-safe deployment, even though the local proposal
passed the prior isolated emulator suite. Do not run `firebase init` to obtain
rules over the uncommitted working file.

## Exact rules-only deployment command (not executed)

After the deployed-source comparison/merge is complete and the resulting file is
reviewed and explicitly approved, run from this workspace with an authorized
Firebase CLI account:

```powershell
Set-Location 'D:\3rd Year\GreenPlan_NSBM_MAD'
node .\test\firestore_rules\node_modules\firebase-tools\lib\bin\firebase.js deploy --only firestore:rules --project smart-gebere-d230e --config .\firebase.json --non-interactive
```

This uses the installed CLI rather than assuming a global `firebase` executable.
It selects only Firestore rules: no Firestore indexes, Storage rules, Hosting,
Functions or application deployment. No deployment, dry-run deployment, ruleset
creation, IAM change, commit or push was performed in this review. Production Edge
was inspected read-only and left running.

Reviewed local file SHA-256:
`CCA1539F38929A112B6970EF0996F89FA2117DC76B425A5C6DFEC7B3D26AAC8E`.
Any merge of newer shared rules changes the reviewed source and needs a fresh
review/checksum; this checksum is not evidence of a cloud comparison.

References:
- [Firebase rules management and deployment](https://firebase.google.com/docs/rules/manage-deploy)
- [Firebase Rules IAM permissions](https://docs.cloud.google.com/iam/docs/roles-permissions/firebaserules)
