# Phase 15: Personal Profile Photo Management

Profile photos are optional personal-account metadata. The Firestore document
`user_data/{uid}` stores only `photoPath`; raw bytes and arbitrary URLs are
never written to Firestore.

## Flow and storage

- The edit-profile screen picks JPEG, PNG, or WebP bytes from the gallery.
- Byte signatures and a 5 MB input limit are verified before upload.
- Images are resized by the picker to a maximum of 1024 by 1024 pixels.
- A replacement is uploaded to `users/{uid}/profile/{uuid}.{extension}`.
- Firestore is updated only after upload succeeds; the previous object is
  deleted only after the new reference persists.
- Removal first clears only `photoPath` from `user_data/{uid}`, then attempts
  deletion of the verified user-owned object. A cleanup failure does not restore
  a stale reference.

## Required Firebase configuration

Firebase Storage must be enabled separately for each approved Dev/Staging
project. No credentials or Storage configuration are included here. Rules must
restrict `users/{uid}/profile/{file}` to `request.auth.uid == uid`, require an
image content type, and cap the object size at 5 MB. Example rule intent:

```text
allow read, write: if request.auth != null && request.auth.uid == uid
  && request.resource.size < 5 * 1024 * 1024
  && request.resource.contentType.matches('image/(jpeg|png|webp)');
```

Do not deploy rules, enable billing, or copy the production bucket into Dev or
Staging without project-owner approval. Live upload is not exercised by tests.

## Manual QA

1. Upload a JPEG/PNG below 5 MB and confirm the profile avatar after relogin.
2. Replace it and confirm the new object path prevents stale caching.
3. Remove it and confirm the default avatar returns.
4. Verify a second account cannot access or delete the first account's path.
