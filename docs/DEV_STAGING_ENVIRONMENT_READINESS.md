# Development and Staging readiness

| Requirement | Development state | Staging state | Verified evidence | Blocker | Action needed |
| --- | --- | --- | --- | --- | --- |
| Preserved shared branch | Existing `dev` retained | No `staging` branch | Audit: `dev` contains five unmerged feature commits | Approved staging base absent | Team approves a `dev` commit and PR |
| Android flavor | Configured | Configured | Gradle `dev` / `staging` flavors and distinct IDs | None | Build after config approval |
| App label | GreenPlan Dev configured | GreenPlan Staging configured | Flavor `resValue` and manifest resource | None | Verify on device |
| Dart entrypoint | Configured | Configured | `main_dev.dart` | None | Compile in CI/local build |
| Firebase project | Not configured | Not configured | Existing project is rejected for non-production | Separate approved projects/apps unavailable | Register apps and export values |
| Google Services file | Missing by design | Missing by design | Scripts require exact flavor path | Firebase access unavailable | Place verified exports locally |
| REST API | No app REST backend found | No app REST backend found | Repository scan found Firebase/public weather/Gemini use | N/A | Define only if a REST backend is introduced |
| Release signing | Debug signing configured | Debug signing configured | `android/app/build.gradle` | Approved keystore unavailable | Configure approved non-versioned credentials |
| APK artifact | Not built | Not built | No real Firebase flavor config supplied | Build prerequisites missing | Run supplied scripts after setup |
| Runtime/co-install test | Not run | Not run | No device/emulator session | Device and isolated backends unavailable | Install both verified APKs |
| Automated isolation tests | Added | Added | `test/core/config/app_environment_test.dart` | Pending execution | Run Flutter test suite |
| Bug tracking | Ready | Ready | `docs/bug_tracking/` | None | Log only observed defects |
| Firebase project designation | Pending | Pending | Authenticated CLI inventory has no approved GreenPlan Dev/Staging mapping | Owner designation/authorization absent | Provide exact two project IDs or authorize creation |
| Android wrapper | Pending repair | Pending repair | Only `gradle-wrapper.properties` is tracked; scripts/JAR are absent | No trusted local wrapper source | Restore with approved Gradle/Flutter tooling |
| Android device | Pending | Pending | Flutter found only Windows/web targets | No Android device or `adb` | Connect approved emulator/device for co-installation testing |
