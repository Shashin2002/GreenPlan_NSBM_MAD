# GreenPlan callable functions

`predictYield` is deployed to `asia-south1`. It requires an authenticated Firebase user and verifies a selected greenhouse against `Farmers/{uid}.greenhousePlans` before requesting Gemini.

Before deployment, install dependencies, set the Firebase Functions secret, then deploy explicitly:

```text
cd functions
npm ci
firebase functions:secrets:set GEMINI_API_KEY
firebase deploy --only functions:predictYield
```

Do not add the Gemini key to Flutter, `.env`, or source control.
