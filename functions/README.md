# GreenPlan callable functions

`predictYield` is a second-generation callable in `asia-south1`. It requires
an authenticated Firebase user and verifies a selected greenhouse against
`Farmers/{uid}.greenhousePlans` before requesting Gemini.

## Deployment checklist

Do not deploy from an account or project that has not been approved for
GreenPlan. This repository has no `.firebaserc`; select the project explicitly.

1. Confirm the intended project and account:

   ```text
   firebase login
   firebase use smart-gebere-d230e
   firebase projects:list
   ```

2. Confirm that Firebase Authentication and Cloud Firestore are enabled, and
   that the selected account may deploy second-generation Cloud Functions.
   The project needs billing enabled for Cloud Functions v2, Artifact Registry,
   Cloud Build, Secret Manager, and Gemini usage.

3. Enable the Gemini API for the same Google Cloud project and create a Gemini
   API key with suitable API restrictions. Store its value only as a Firebase
   Functions secret; never add it to Flutter, `.env`, or source control:

   ```text
   firebase functions:secrets:set GEMINI_API_KEY --project smart-gebere-d230e
   ```

4. Build and deploy the callable explicitly:

   ```text
   cd functions
   npm ci
   npm run build
   firebase deploy --only functions:predictYield --project smart-gebere-d230e
   ```

5. Sign in with a test farmer, ensure `Farmers/{uid}` exists, and (when used)
   ensure its `greenhousePlans` entry has matching `id` and `ownerUid`. Request
   one prediction and verify that invalid area, another user's greenhouse,
   missing authentication, malformed responses, and quota failures surface as
   expected.

6. Test the Home dashboard separately with the same signed-in account. Verify
   its UID matches `Farmers/{uid}`, the deployed Firestore rule allows that
   owner read, a missing document produces an empty dashboard, and retry works
   for transient network errors.

Do not deploy Firestore rules as part of this function deployment unless they
have been separately reviewed and approved.
