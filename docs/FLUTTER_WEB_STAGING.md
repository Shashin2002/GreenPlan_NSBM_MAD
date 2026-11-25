# Flutter Web staging launch

Run the local Flutter Web app at the fixed origin allowed by the staging Worker:

```powershell
flutter run -d chrome -t lib/main.dart --web-hostname=localhost --web-port=8080
```

This does not configure profile-image API calls. Once the staging Worker is approved and deployed, use its approved URL explicitly:

```powershell
flutter run -d chrome -t lib/main.dart --web-hostname=localhost --web-port=8080 --dart-define="PROFILE_IMAGE_API_BASE_URL=https://ACTUAL-STAGING-WORKER-URL"
```

Do not substitute an existing production or health-only Worker URL.
