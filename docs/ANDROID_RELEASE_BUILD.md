# Android release build

The Android project uses Groovy Gradle scripts. The existing toolchain is JDK 17,
Gradle wrapper 8.14, Android Gradle Plugin 8.11.1 (the plugins DSL in
`android/settings.gradle`), Kotlin 2.2.20, compile/target SDK 36, and NDK
28.2.13676358. The legacy AGP buildscript declaration and the unused
`distributionUrl` entry in `android/gradle.properties` do not select the wrapper
version; they were not changed for this fix.

## Notification dependency

The installed `flutter_local_notifications` 22.3.3 requires application-level core
library desugaring. `android/app/build.gradle` enables it, declares
`com.android.tools:desugar_jdk_libs:2.1.4`, and aligns Java and Kotlin targets to 17,
as specified by the installed plugin's Android setup instructions. No package or
toolchain upgrade is needed for this correction.

## Kotlin caches on different Windows drives

With the repository/build output on D: and the Pub cache on C:, Kotlin incremental
compilation fails while relativizing source paths. Observed failures affected
`rive_common`, `flutter_image_compress_common`, `share_plus`, and
`shared_preferences_android`. Removing their project-local Kotlin caches alone
did not prevent the exception from recurring.

`android/build.gradle` therefore disables Kotlin incremental compilation only for
subprojects whose source directory and the Android root project are on different
filesystem roots. It leaves the app and same-drive modules incremental. On a
single-drive checkout/cache layout (and on Unix), the condition does not apply.
The override runs after project evaluation so Kotlin plugin defaults cannot
replace it, and uses task capabilities rather than a KGP-specific classloader.
This avoids editing the Pub cache or globally disabling incremental compilation.
Revisit the conditional workaround after changing the drive layout or adopting a
separately tested Kotlin fix.

Before clearing failed caches, stop this project's idle Gradle/Kotlin daemons.
The disposable directories used for this repair were `android/.gradle/kotlin`
and `build/<plugin>/kotlin` for the four plugins above. Their disposable
`build/<plugin>/tmp/kotlin-classes/release` outputs were also removed for the final
verification to force fresh compilation. Global Gradle/Pub caches,
source files and native build outputs were preserved.

## Build the configured flavor

```powershell
flutter pub get
flutter build apk --release --flavor production
```

The project has `production`, `dev` and `staging` flavors. The checked-in Firebase
Android configuration matches only `com.example.smart_gebere` (production).
`flutter build apk --release` attempts all release variants and fails for the dev
package because it has no matching Firebase client. Dev/staging require their
own authorized Firebase configuration; do not reuse production credentials or
remove the environment suffixes to bypass this check.

The production output location is
`build/app/outputs/flutter-apk/app-production-release.apk`.
Check the build exit code, fresh file timestamp, APK metadata and signature before
claiming a successful build. An older file at that path is not sufficient evidence.

The existing release build type uses `signingConfigs.debug`. This repair does not
create or change distribution signing credentials. Release-mode compilation does
not imply Play Store/distribution signing has been configured.

## Verification on 2026-11-07

- `flutter pub get` completed without changing the dependency lockfile.
- The final `flutter build apk --release --flavor production` completed with exit
  code 0 in 94.5 seconds. The four affected plugin Kotlin outputs were freshly
  regenerated; the final log contains no cross-drive cache exceptions, compiler
  daemon failures or Kotlin fallback messages.
- Effective configuration inspection confirmed Java source/target 17, AGP 8.11.1,
  desugaring enabled with 2.1.4, app Kotlin incremental compilation enabled, and
  incremental compilation disabled for the four cross-drive plugin modules.
- The fresh APK is 90,692,487 bytes. Android SDK `aapt dump badging` reports
  `com.example.smart_gebere`, GreenPlan, version 1.0.0 (code 1), min SDK 24, target
  SDK 36, and arm64-v8a/armeabi-v7a/x86_64 native libraries.
- `apksigner verify --verbose --print-certs` passed (APK Signature Scheme v2),
  using the existing Android Debug certificate.
- SHA-256: `79BBBF2E1B6D0E40457DF3854A62BE905F68B4B2CFDB672601576D0107362111`.
- Dart analysis remains at the merge baseline: 0 errors, 54 warnings and 275
  informational findings. Flutter also reports future AGP/Kotlin support warnings
  and an Android SDK XML-version warning; neither blocked this build. No toolchain
  upgrade, Firebase change, source-feature edit, commit or push was performed.

Local command evidence is in the ignored `.dart_tool/apk-release-final.log`,
`.dart_tool/apk-effective-config.log`, `.dart_tool/apk-signature-verification.log`
and `.dart_tool/apk-metadata-verification.log` files. This verifies generation and
APK integrity, not installation or notification behavior on a device.

## Additional verification on 2026-11-08

- `flutter build apk --release --flavor production` completed with exit code 0
  in 146.3 seconds.
- The APK at `build/app/outputs/flutter-apk/app-production-release.apk` was
  freshly generated at 12:48 local time and is 90,692,531 bytes.
- `aapt dump badging` reports `com.example.smart_gebere`, version 1.0.0 (code
  1), compile SDK 36.
- `apksigner verify --verbose --print-certs` passed with APK Signature Scheme
  v2 and the existing Android Debug certificate.
- SHA-256:
  `0270AC226DF2B64E1B289DA7D83175BC70818204DF1727E9076E3DA20B3475B7`.
- Flutter reported future-support warnings for Gradle, AGP, and Kotlin, plus an
  Android SDK XML-version warning. These did not block the build.
