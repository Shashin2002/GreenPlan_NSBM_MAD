# greenplan-profile-api

Cloudflare Worker API for authenticated GreenPlan profile-image uploads. The
Worker keeps Cloudinary credentials server-side and owns profile-image
verification, Firestore metadata writes, and asset cleanup. It has not been
deployed.

## Implemented lifecycle

- `GET /health` returns service status only.
- `POST /v1/profile-image/upload-signature` verifies a Firebase ID token,
  applies shared rate limits, creates an account-scoped pending upload, and
  signs server-selected Cloudinary parameters.
- Flutter uploads directly to Cloudinary, then calls
  `POST /v1/profile-image/commit`. The Worker verifies the asset through
  Cloudinary's Admin API before writing trusted metadata to
  `user_data/{uid}.profileImage`.
- `DELETE /v1/profile-image` removes the authenticated user's Cloudinary
  reference. Replacement and removal enqueue cleanup; Durable Object alarms
  check Firestore before deleting, retry failures, recover interrupted work,
  and reconcile expired pending uploads.
- Legacy Firebase Storage `photoPath` values remain outside the Worker cleanup
  path.

The Durable Object serializes account operations and stores pending uploads,
cleanup jobs, and rate-limit state. Rate-limited requests return HTTP 429 with
`Retry-After`; missing required bindings/configuration fail closed.

## Local validation

```powershell
npm.cmd run typecheck
npm.cmd test
npx wrangler deploy --dry-run --env staging
```

Tests use local fakes and do not prove an authenticated live upload or
Firestore reload. See [SECURITY.md](SECURITY.md) for trust boundaries and
deployment requirements.

## Deployment gate

No Firebase or Cloudflare environment is configured or deployed by this
repository. Do not deploy, provision secrets, or use a shared Firebase project
without explicit owner approval. Replace the placeholder project/origin values
in `wrangler.toml` only for an approved isolated environment. Configure
Cloudinary and Firebase credentials with encrypted Worker secrets; never add
them to Flutter, source control, or configuration examples.
