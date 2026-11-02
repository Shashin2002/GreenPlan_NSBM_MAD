# Phase 15: Personal Profile Photo Management

New profile images use Cloudinary through the authenticated
`greenplan-profile-api` Worker. Existing Firebase Storage `photoPath` records
remain readable and removable. The Flutter application never receives a
Cloudinary API secret and never writes Cloudinary metadata directly to
Firestore.

## Upload and persistence flow

1. The edit-profile screen selects and previews JPEG, PNG, or WebP bytes,
   verifies the byte signature, and enforces the 5 MB limit.
2. On Save Changes, Flutter obtains the current Firebase ID token and requests
   an upload signature from `POST /v1/profile-image/upload-signature`.
3. The Worker verifies the Firebase token, assigns the user-owned upload
   session and public ID, and signs fixed Cloudinary parameters.
4. Flutter uploads bytes directly to Cloudinary using that short-lived
   authorization.
5. Flutter sends only the upload-session ID to `POST /v1/profile-image/commit`.
   The Worker reads the asset from Cloudinary's Admin API, checks its public
   ID, folder, resource type, format, and size, then writes the trusted
   `profileImage` map to `user_data/{uid}` using an update-time precondition.
6. Firestore profile snapshots reload the saved URL after navigation and
   subsequent sign-in. `profileImage` is displayed ahead of a legacy
   `photoPath`.
7. `DELETE /v1/profile-image` clears the Cloudinary reference. Legacy Storage
   paths continue to use the authenticated Firebase Storage gateway.

Replacement queues the prior Cloudinary asset before changing Firestore.
Durable Object alarms re-read the authoritative profile before deletion,
protect active assets, retry failed deletion with backoff, and reconcile
expired uncommitted uploads. Profile mutations and cleanup are serialized by
the account's Durable Object. Rate limits use shared Durable Object state for
per-IP unauthenticated requests and per-user operations; missing rate-limit
bindings fail closed with HTTP 503, and limited requests return HTTP 429 with
`Retry-After`.

The shared Firestore rules deny client create/update changes to the
server-managed `profileImage` field. The Worker uses a service account to write
that field with narrow update masks and `currentDocument.updateTime`.

## Non-production configuration

The API base URL has no production default. Configure an approved Worker URL
explicitly at build time:

```text
--dart-define=PROFILE_IMAGE_API_BASE_URL=<approved-non-production-worker-url>
```

The development and staging config examples each contain a blank
`PROFILE_IMAGE_API_BASE_URL` value. Build with only the approved environment's
config file. Leave it blank until project owners approve that environment. The Worker staging configuration also
contains project/origin placeholders and will reject profile operations until
they are replaced with approved non-production values.

Worker secrets are encrypted Cloudflare secrets and must be configured
separately for the approved environment:

- `CLOUDINARY_CLOUD_NAME`
- `CLOUDINARY_API_KEY`
- `CLOUDINARY_API_SECRET`
- `FIREBASE_SERVICE_ACCOUNT_EMAIL`
- `FIREBASE_SERVICE_ACCOUNT_PRIVATE_KEY`

Provision the `greenplan_profile` Cloudinary upload preset as a signed preset
and configure restrictions for approved image formats and the 5 MB
profile-photo limit. The Cloudinary environment must expose dynamic
`asset_folder` metadata because the Worker verifies the returned folder.
The Worker also verifies Cloudinary's authoritative format, folder, and byte
count before saving Firestore metadata; invalid or expired uploads are removed
by the Durable Object cleanup alarm. The Upload API request sends only
supported signed parameters; `allowedFormats` is client-validation metadata,
not an upload-call parameter.

The selected Firebase project must match the one issuing the Flutter user's
ID token. The service account needs only the approved Firestore access for
`user_data/{uid}`. `ALLOWED_ORIGINS` must contain the exact approved Flutter
Web origins. Worker Durable Object bindings and migrations must be provisioned
in the same isolated environment.

Do not deploy the Firestore rules or Worker, enable billing, or use the shared
Firebase project without explicit project-owner approval. Do not copy
production secrets, buckets, or service-account credentials into staging.
Cloudflare WAF/rate-limit policies should additionally protect the public
Worker endpoint from large-scale unauthenticated floods; application-level
per-IP Durable Object limits do not replace provider-level abuse controls.

## Automated and live verification

Unit tests use fake Firebase, Cloudinary, and HTTP services. They do not prove
live Cloudinary uploads or real Firebase persistence. Live Web and Android QA
must use an approved non-production Firebase project and isolated Worker:

1. Upload a JPEG/PNG/WebP under 5 MB and confirm the avatar reloads from
   Firestore.
2. Refresh/restart and sign out/in; confirm the same image remains.
3. Replace the image and confirm the old asset is cleaned up safely.
4. Remove the image and confirm the default avatar returns.
5. Verify cross-user isolation, invalid-image rejection, and API error handling.
6. Confirm legacy `photoPath` images still load and can be removed.

Until that approved environment and authenticated QA are available, permanent
storage in a real user session remains unverified.
