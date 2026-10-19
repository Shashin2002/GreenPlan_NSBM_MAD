# GreenPlan source publication and handover plan

Status: proposed nine-person allocation of the current working tree. This is a transparent import of an existing project, not a claim that these commits reconstruct its original development. Use real current timestamps and each person's own account. Source imported from earlier work must retain attribution. Do not use another member's identity or backdate commits.

Destination: `https://github.com/Shashin2002/GreenPlan_NSBM_MAD.git`. Its emptiness and access permissions have not been verified. No push is authorized by this plan. Main: `main`; integration: `dev`.

## Project overview & tech stack

Flutter/Dart application (`smart_gebere`, version 1.0.0+1, Dart constraint ^3.5.4) with Android/iOS/Web and desktop scaffolding. Firebase Authentication and Firestore back accounts and crop data; Hive caches local data and queues synchronization. Provider supplies settings/connectivity state; GetIt defines repository/use-case registrations. Gemini uses google_generative_ai, weather uses HTTP/OpenWeather/Open-Meteo, geolocation uses Geolocator, charts use fl_chart, media uses image_picker/file_picker/compression. Tests use flutter_test, mockito, mocktail and fake_cloud_firestore. No Node application exists; node_modules is ignored defensively for local tooling.

Folders: `lib/core` cross-feature services/models/contracts; `lib/features` modular pages/domain/data; `lib/auth`, `lib/stream`, `lib/splash` authentication entry; `lib/Home`, `lib/task_management`, `lib/scheduling` older dashboard/crop/task UI; `lib/settings` and `lib/l10n` preferences/localization; `lib/geo_Location` weather/location; `test` existing tests; `docs` historical technical documentation; platform folders contain host applications.

The repository mixes older direct Firestore UI calls with newer repository/use-case classes. `main.dart` does not currently call `initDependencies()`; do not claim all screens use GetIt. `Farmers` and `farmers` are distinct collections. Existing rules cover only direct user documents, not nested records/disease results or content collections. Those requests can be denied: agree the data model and test rules before production, rather than relaxing to allow-all.

### Snapshot and security findings

- This plan covers current working-tree files only. The separate `.git-history-backup-*` includes a different 77-file stash; it is excluded and must not be merged into this snapshot without re-planning.
- `.env` contains populated `API_KEY`, `GEMINI_API_KEY`, and `OPENWEATHER_API_KEY`; values are intentionally not reproduced. Review/rotate any previously shared credentials. `GEMINI_MODEL` is a model setting, not a password.
- `lib/firebase_options.dart` and `android/app/google-services.json` contain Firebase client API keys and point to `smart-gebere-d230e`. Client configuration is not a service-account credential, but it belongs to the prior Firebase project: excluded pending team project approval and regeneration.
- `firebase.json` also refers to that existing project. M1 must regenerate/review it for the approved project before public publication; Git ownership does not grant Firebase IAM access.
- No service-account private key was found in the inspected source files. This check is not an audit of ignored backups or GitHub history. Never distribute `.env`, `.git`, build outputs, history backups, credentials or signing keys.
- `pubspec.yaml` bundles `.env` as an asset. Gitignore protects source publication only; real keys included in a Flutter web/mobile bundle are extractable. Use blank values for validation artifacts; move privileged AI/weather calls behind a backend before treating keys as secret in a deployed app.
- `.env.example` is a blank template, now aligned with actual dotenv reads. `--dart-define` is not the current configuration mechanism. Historical docs under `docs/` may contain older instructions; README is the current setup reference.
- Existing CI targets `develop` rather than `dev`, pins a Flutter version not verified here, and assumes the full source is present. M1 must update branch triggers and validate the SDK before enabling it as a required gate. Ignored Firebase client files must be generated/provided through an approved build setup; do not inject private keys into web artifacts.

## Team & ownership table

This is a proposed allocation; confirm it with all members before they publish. Unknown names/usernames/emails are explicit placeholders. Example identity line: `Shashin Sandeepa / Shashin2002 / shashinsandeepa2002@gmail.com`. Never run a TBD git identity command.

| Member | GitHub / email | Branch | Module | Exact files |
|---|---|---|---|---|
| M1 Shashin Sandeepa | Shashin2002 / shashinsandeepa2002@gmail.com | `feature/shashin-foundation` | foundation | 170; enumerated in M1 checklist and `handover/ownership.json` |
| M2 Chamoth (full name unconfirmed) | TBD_CHAMOTH_USERNAME / peshanchamoth759@gmail.com | `feature/chamoth-authentication` | authentication | 19; enumerated in M2 checklist and `handover/ownership.json` |
| M3 Sachintha Dilshan | dilshan24142 / dilshans626@gmail.com | `feature/sachintha-dashboard` | dashboard | 7; enumerated in M3 checklist and `handover/ownership.json` |
| M4 Member 4 (name unconfirmed) | TBD_MEMBER4_USERNAME / sudeesharavisara2@gmail.com | `feature/member4-crop-management` | crop-management | 13; enumerated in M4 checklist and `handover/ownership.json` |
| M5 Member 5 (name unconfirmed) | TBD_MEMBER5_USERNAME / wijesekarahansi85@gmail.com | `feature/member5-scheduling` | scheduling | 5; enumerated in M5 checklist and `handover/ownership.json` |
| M6 Member 6 (name unconfirmed) | Madushi200310 (confirm) / TBD_MEMBER6_EMAIL | `feature/member6-crop-health` | crop-health | 4; enumerated in M6 checklist and `handover/ownership.json` |
| M7 Member 7 (name unconfirmed) | kavishka608 / kavishkadewduni@gmail.com | `feature/member7-weather-yield-mapping` | weather-yield-mapping | 6; enumerated in M7 checklist and `handover/ownership.json` |
| M8 Member 8 (details missing) | TBD_MEMBER8_USERNAME / TBD_MEMBER8_EMAIL | `feature/member8-farm-business` | farm-business | 5; enumerated in M8 checklist and `handover/ownership.json` |
| M9 Member 9 (details missing) | TBD_MEMBER9_USERNAME / TBD_MEMBER9_EMAIL | `feature/member9-settings-knowledge` | settings-knowledge | 12; enumerated in M9 checklist and `handover/ownership.json` |

Ownership is exclusive for every publishable file. All platform scaffolding, shared contracts, DB rules, dependency versions, root docs, and technical docs belong to M1. `lib/main.dart` and `lib/core/di/injection.dart` belong only to M1; feature owners request integration edits through M1. `lib/core/services/content_service.dart`, knowledge/market models and offline cache also belong only to M1. No shared writable file is implicitly assigned to everyone. Historical documents have not been rewritten as claims of new authorship.

## Dependency / merge order diagram (Mermaid)

This diagram is the publication sequence, not a claim that existing source imports form an acyclic graph:

```mermaid
flowchart TD
    Seed[Reviewed documentation seed on main and dev] --> F[M1 foundation commits 1 to 5]
    F --> Settings[M9 settings localization and knowledge]
    Settings --> Health[M6 crop health]
    Health --> Weather[M7 weather yield and mapping]
    Weather --> Business[M8 farm profiles records and markets]
    Business --> Crops[M4 crop domain and recommendations]
    Crops --> Tasks[M5 schedules and tasks]
    Tasks --> Auth[M2 authentication]
    Auth --> Dashboard[M3 dashboard and navigation]
    Dashboard --> Integration[M1 commit 6 startup and dependency wiring]
    Integration --> Verify[Full checks and peer review on dev]
    Verify --> Main[Reviewed dev to main release PR]
```

### Real dependency limits and forward imports

Core contracts precede repositories; entities precede use cases and screens; cache/connectivity precede pages; locale state/resources precede localized views; diagnosis model/reliability precede doctor screens; weather/location precede recommendations and weekly weather views; task UI and feature pages precede dashboard wiring.

There are existing import cycles: `Home.dart` imports task creation/recommendations/auth, while scheduling, crop details, signup and auth session gate reference Home. Crop recommendations import scheduling; scheduling references Home. The knowledge content service needs both knowledge and market models, so those contracts are deliberately M1-owned.

Consequently a strict order of nine whole-file imports cannot make every intermediate snapshot compile. Do not disguise this or invent past successful builds. This plan uses a documented source-import window on dev: review each import and run meaningful available subset checks; the branch is not releasable until all forward imports and M1 startup are present. If the team requires every dev merge to build, first refactor the actual cycles behind callbacks/routes in an explicitly reviewed preparation change, then regenerate the manifest and plan. That refactor has not been performed here.

### Prerequisites before merging each branch

| Member | Must already be merged | Forward references resolved by final integration |
|---|---|---|
| M1 commits 1–5 | Documentation seed only | M1 commit 6 waits for all eight feature branches |
| M9 | M1 1–5 | Entry point is deferred |
| M6 | M1 1–5, M9 | Entry point/dashboard deferred |
| M7 | M1 1–5, M9, M6 | Crop data is existing Firestore schema; dashboard deferred |
| M8 | M1 1–5, M9 | Full root app deferred; ordered after M7 for review workload |
| M4 | M1 1–5, M9, M7 | Recommendations/crop detail reference M5 and M3 |
| M5 | M1 1–5, M9, M6, M7, M4 | Home references resolved by M3 |
| M2 | M1 1–5 | Session/signup reference M3 Home; import after M5 by convention |
| M3 | M1 1–5, M2, M4, M5, M6, M7, M8, M9 | All dashboard imports now available |

## Per-member commit checklist

Messages describe publication of existing feature source, not fictional authorship. Include a commit-body note such as `Import existing project source; reviewed and maintained by this contributor. Original license retained.` All commits use the actual current time. Files are added whole unless the checklist explicitly calls for a later integration phase.

### M1: Shashin Sandeepa — `feature/shashin-foundation`

170 files; 2,951 Dart lines including existing tests; 6 logical commits.

- [ ] 1. `docs: document source attribution and team handover`.
  - `CHANGELOG.md`
  - `COMMIT_PLAN.md`
  - `CONTRIBUTING.md`
  - `LICENSE`
  - `README.md`
  - `docs/API_REFERENCE.md`
  - `docs/ARCHITECTURE.md`
  - `docs/ENTERPRISE_REVIEW.md`
  - `docs/FEATURES.md`
  - `docs/GREENPLAN_CLEANUP_AUDIT.md`
  - `docs/GREENPLAN_CLEANUP_REPORT.md`
  - `docs/GREENPLAN_FUTURE_MODULES.md`
  - `docs/GREENPLAN_PHASE1C_REPORT.md`
  - `docs/GREENPLAN_STABILIZATION_REPORT.md`
  - `docs/QUICK_REFERENCE_AM.md`
  - `docs/README.md`
  - `docs/SETUP.md`
  - `docs/USER_GUIDE.md`
  - `handover/HANDOVER.md`
  - `handover/ownership.json`
  - `test.md`
  - `tools/prepare_handover.py`
- [ ] 2. `chore: configure Flutter platform scaffolding and dependency locks`.
  - `.env.example`
  - `.github/workflows/ci.yml`
  - `.gitignore`
  - `analysis_options.yaml`
  - `android/.gitignore`
  - `android/app/build.gradle`
  - `android/app/src/debug/AndroidManifest.xml`
  - `android/app/src/main/AndroidManifest.xml`
  - `android/app/src/main/kotlin/com/example/smart_gebere/MainActivity.kt`
  - `android/app/src/main/res/drawable-v21/launch_background.xml`
  - `android/app/src/main/res/drawable/launch_background.xml`
  - `android/app/src/main/res/mipmap-hdpi/ic_launcher.png`
  - `android/app/src/main/res/mipmap-mdpi/ic_launcher.png`
  - `android/app/src/main/res/mipmap-xhdpi/ic_launcher.png`
  - `android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png`
  - `android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png`
  - `android/app/src/main/res/values-night/styles.xml`
  - `android/app/src/main/res/values/styles.xml`
  - `android/app/src/profile/AndroidManifest.xml`
  - `android/build.gradle`
  - `android/gradle.properties`
  - `android/gradle/wrapper/gradle-wrapper.properties`
  - `android/settings.gradle`
  - `devtools_options.yaml`
  - `firebase.json`
  - `firestore.rules`
  - `ios/.gitignore`
  - `ios/Flutter/AppFrameworkInfo.plist`
  - `ios/Flutter/Debug.xcconfig`
  - `ios/Flutter/Release.xcconfig`
  - `ios/Runner.xcodeproj/project.pbxproj`
  - `ios/Runner.xcodeproj/project.xcworkspace/contents.xcworkspacedata`
  - `ios/Runner.xcodeproj/project.xcworkspace/xcshareddata/IDEWorkspaceChecks.plist`
  - `ios/Runner.xcodeproj/project.xcworkspace/xcshareddata/WorkspaceSettings.xcsettings`
  - `ios/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme`
  - `ios/Runner.xcworkspace/contents.xcworkspacedata`
  - `ios/Runner.xcworkspace/xcshareddata/IDEWorkspaceChecks.plist`
  - `ios/Runner.xcworkspace/xcshareddata/WorkspaceSettings.xcsettings`
  - `ios/Runner/AppDelegate.swift`
  - `ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json`
  - `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png`
  - `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-20x20@1x.png`
  - `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-20x20@2x.png`
  - `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-20x20@3x.png`
  - `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-29x29@1x.png`
  - `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-29x29@2x.png`
  - `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-29x29@3x.png`
  - `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-40x40@1x.png`
  - `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-40x40@2x.png`
  - `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-40x40@3x.png`
  - `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-60x60@2x.png`
  - `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-60x60@3x.png`
  - `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-76x76@1x.png`
  - `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-76x76@2x.png`
  - `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-83.5x83.5@2x.png`
  - `ios/Runner/Assets.xcassets/LaunchImage.imageset/Contents.json`
  - `ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage.png`
  - `ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage@2x.png`
  - `ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage@3x.png`
  - `ios/Runner/Assets.xcassets/LaunchImage.imageset/README.md`
  - `ios/Runner/Base.lproj/LaunchScreen.storyboard`
  - `ios/Runner/Base.lproj/Main.storyboard`
  - `ios/Runner/Info.plist`
  - `ios/Runner/Runner-Bridging-Header.h`
  - `ios/RunnerTests/RunnerTests.swift`
  - `linux/.gitignore`
  - `linux/CMakeLists.txt`
  - `linux/flutter/CMakeLists.txt`
  - `linux/flutter/generated_plugin_registrant.cc`
  - `linux/flutter/generated_plugin_registrant.h`
  - `linux/flutter/generated_plugins.cmake`
  - `linux/main.cc`
  - `linux/my_application.cc`
  - `linux/my_application.h`
  - `macos/.gitignore`
  - `macos/Flutter/Flutter-Debug.xcconfig`
  - `macos/Flutter/Flutter-Release.xcconfig`
  - `macos/Flutter/GeneratedPluginRegistrant.swift`
  - `macos/Runner.xcodeproj/project.pbxproj`
  - `macos/Runner.xcodeproj/project.xcworkspace/xcshareddata/IDEWorkspaceChecks.plist`
  - `macos/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme`
  - `macos/Runner.xcworkspace/contents.xcworkspacedata`
  - `macos/Runner.xcworkspace/xcshareddata/IDEWorkspaceChecks.plist`
  - `macos/Runner/AppDelegate.swift`
  - `macos/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json`
  - `macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_1024.png`
  - `macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_128.png`
  - `macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_16.png`
  - `macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_256.png`
  - `macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_32.png`
  - `macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_512.png`
  - `macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_64.png`
  - `macos/Runner/Base.lproj/MainMenu.xib`
  - `macos/Runner/Configs/AppInfo.xcconfig`
  - `macos/Runner/Configs/Debug.xcconfig`
  - `macos/Runner/Configs/Release.xcconfig`
  - `macos/Runner/Configs/Warnings.xcconfig`
  - `macos/Runner/DebugProfile.entitlements`
  - `macos/Runner/Info.plist`
  - `macos/Runner/MainFlutterWindow.swift`
  - `macos/Runner/Release.entitlements`
  - `macos/RunnerTests/RunnerTests.swift`
  - `pubspec.lock`
  - `pubspec.yaml`
  - `web/favicon.png`
  - `web/icons/Icon-192.png`
  - `web/icons/Icon-512.png`
  - `web/icons/Icon-maskable-192.png`
  - `web/icons/Icon-maskable-512.png`
  - `web/index.html`
  - `web/manifest.json`
  - `web/preview.json`
  - `windows/.gitignore`
  - `windows/CMakeLists.txt`
  - `windows/flutter/CMakeLists.txt`
  - `windows/flutter/generated_plugin_registrant.cc`
  - `windows/flutter/generated_plugin_registrant.h`
  - `windows/flutter/generated_plugins.cmake`
  - `windows/runner/CMakeLists.txt`
  - `windows/runner/Runner.rc`
  - `windows/runner/flutter_window.cpp`
  - `windows/runner/flutter_window.h`
  - `windows/runner/main.cpp`
  - `windows/runner/resource.h`
  - `windows/runner/resources/app_icon.ico`
  - `windows/runner/runner.exe.manifest`
  - `windows/runner/utils.cpp`
  - `windows/runner/utils.h`
  - `windows/runner/win32_window.cpp`
  - `windows/runner/win32_window.h`
- [ ] 3. `feat: add shared error handling and validation contracts`.
  - `lib/core/errors/exceptions.dart`
  - `lib/core/errors/failures.dart`
  - `lib/core/network/network_info.dart`
  - `lib/core/services/logger_service.dart`
  - `lib/core/usecases/usecase.dart`
  - `lib/core/utils/input_validator.dart`
  - `test/core/utils/input_validator_test.dart`
- [ ] 4. `feat: add offline cache and connectivity infrastructure`.
  - `lib/core/services/connectivity_io.dart`
  - `lib/core/services/connectivity_service.dart`
  - `lib/core/services/connectivity_stub.dart`
  - `lib/core/services/connectivity_web.dart`
  - `lib/core/services/offline_storage.dart`
- [ ] 5. `feat: add content contracts and shared theme foundations`.
  - `lib/core/models/knowledge_article.dart`
  - `lib/core/models/market_price.dart`
  - `lib/core/services/content_service.dart`
  - `lib/utils/theme/app_theme.dart`
- [ ] 6. `feat: wire application startup and dependency registration`. **DEFER until all feature PRs merge; same branch can be reopened for this commit.**
  - `lib/core/di/injection.dart`
  - `lib/main.dart`

### M2: Chamoth (full name unconfirmed) — `feature/chamoth-authentication`

19 files; 2,562 Dart lines including existing tests; 6 logical commits.

- [ ] 1. `feat: add authentication entities and repository contract`.
  - `lib/features/auth/domain/entities/user_entity.dart`
  - `lib/features/auth/domain/repositories/auth_repository.dart`
- [ ] 2. `feat: add Firebase authentication repository and use cases`.
  - `lib/features/auth/data/repositories/auth_repository_impl.dart`
  - `lib/features/auth/domain/usecases/login_usecase.dart`
  - `lib/features/auth/domain/usecases/logout_usecase.dart`
  - `lib/features/auth/domain/usecases/signup_usecase.dart`
- [ ] 3. `feat: add reusable authentication widgets`.
  - `lib/features/chamoth/presentation/widgets/green_plan_auth_scaffold.dart`
  - `lib/features/chamoth/presentation/widgets/green_plan_benefit_card.dart`
  - `lib/features/chamoth/presentation/widgets/green_plan_logo.dart`
  - `lib/features/chamoth/presentation/widgets/green_plan_primary_button.dart`
- [ ] 4. `feat: add login registration and welcome screens`.
  - `lib/auth/login/login.dart`
  - `lib/auth/signup/registration_service.dart`
  - `lib/auth/signup/sign_up.dart`
  - `lib/splash/splash_screen.dart`
- [ ] 5. `feat: route sessions through the authentication gate`.
  - `lib/stream/stream_provider.dart`
- [ ] 6. `test: cover authentication use cases and session screens`.
  - `test/features/auth/domain/usecases/login_usecase_test.dart`
  - `test/features/chamoth/presentation/pages/login_page_test.dart`
  - `test/features/chamoth/presentation/pages/splash_welcome_page_test.dart`
  - `test/features/chamoth/stream/auth_session_gate_test.dart`

### M3: Sachintha Dilshan — `feature/sachintha-dashboard`

7 files; 3,332 Dart lines including existing tests; 5 logical commits.

- [ ] 1. `feat: add dashboard brand assets`.
  - `assets/image_1.jpg`
  - `assets/image_2.jpg`
- [ ] 2. `feat: add dashboard hero presentation`.
  - `lib/Home/widgets/animated_hero_section.dart`
- [ ] 3. `feat: add first-run onboarding and loading screen`.
  - `lib/Loading/loading.dart`
  - `lib/onboarding/onboarding_page.dart`
- [ ] 4. `feat: add privacy and account data controls`.
  - `lib/features/privacy/privacy_page.dart`
- [ ] 5. `feat: integrate dashboard feature navigation`.
  - `lib/Home/Home.dart`

### M4: Member 4 (name unconfirmed) — `feature/member4-crop-management`

13 files; 3,138 Dart lines including existing tests; 6 logical commits.

- [ ] 1. `feat: add farmer crop field and week entities`.
  - `lib/features/farmer/domain/entities/crop_entity.dart`
  - `lib/features/farmer/domain/entities/farmer_entity.dart`
  - `lib/features/farmer/domain/entities/field_entity.dart`
  - `lib/features/farmer/domain/entities/week_entity.dart`
- [ ] 2. `feat: add farmer repository contract and use cases`.
  - `lib/features/farmer/domain/repositories/farmer_repository.dart`
  - `lib/features/farmer/domain/usecases/get_crops_usecase.dart`
  - `lib/features/farmer/domain/usecases/get_farmer_usecase.dart`
  - `lib/features/farmer/domain/usecases/save_crop_usecase.dart`
- [ ] 3. `feat: add Firestore farmer repository`.
  - `lib/features/farmer/data/repositories/farmer_repository_impl.dart`
- [ ] 4. `feat: add crop recommendation entry and results`.
  - `lib/task_management/descrition.dart`
  - `lib/task_management/list_suggestion.dart`
- [ ] 5. `feat: add crop detail presentation`.
  - `lib/Home/cropdetailpage.dart`
- [ ] 6. `test: cover crop entity behavior`.
  - `test/features/farmer/domain/entities/crop_entity_test.dart`

### M5: Member 5 (name unconfirmed) — `feature/member5-scheduling`

5 files; 3,497 Dart lines including existing tests; 5 logical commits.

- [ ] 1. `feat: generate crop schedules with Gemini`.
  - `lib/scheduling/schedule.dart`
- [ ] 2. `feat: show weekly crop tasks`.
  - `lib/Home/weeklydetailpage.dart`
- [ ] 3. `feat: show expected crop events`.
  - `lib/Home/expected_event.dart`
- [ ] 4. `feat: display saved tasks and completion state`.
  - `lib/Home/created_task.dart`
- [ ] 5. `feat: add dashboard task creation actions`.
  - `lib/Home/task_creation.dart`

### M6: Member 6 (name unconfirmed) — `feature/member6-crop-health`

4 files; 2,894 Dart lines including existing tests; 4 logical commits.

- [ ] 1. `feat: add crop diagnosis history model`.
  - `lib/core/models/detection_history.dart`
- [ ] 2. `feat: add reusable AI request reliability helpers`.
  - `lib/core/services/ai_reliability.dart`
- [ ] 3. `feat: add image-based disease detection workflow`.
  - `lib/Disease_page/DiseaseDetection.dart`
- [ ] 4. `feat: add AI crop doctor and diagnosis history`.
  - `lib/features/ai_doctor/ai_crop_doctor_page.dart`

### M7: Member 7 (name unconfirmed) — `feature/member7-weather-yield-mapping`

6 files; 3,386 Dart lines including existing tests; 4 logical commits.

- [ ] 1. `feat: add location and weather data services`.
  - `lib/core/services/weather_service.dart`
  - `lib/geo_Location/location.dart`
  - `lib/geo_Location/wetherdata.dart`
- [ ] 2. `feat: add weather advisory presentation`.
  - `lib/features/weather_advisor/weather_advisor_page.dart`
- [ ] 3. `feat: add GPS field mapping and area management`.
  - `lib/features/field_mapping/field_mapping_page.dart`
- [ ] 4. `feat: add yield prediction and chart presentation`.
  - `lib/features/yield_prediction/yield_prediction_page.dart`

### M8: Member 8 (details missing) — `feature/member8-farm-business`

5 files; 2,712 Dart lines including existing tests; 5 logical commits.

- [ ] 1. `feat: add farm profile domain model`.
  - `lib/core/models/farm_profile.dart`
- [ ] 2. `feat: add farm profile editor and persistence`.
  - `lib/features/farm_profile/farm_profile_page.dart`
- [ ] 3. `feat: add farm record domain model`.
  - `lib/core/models/farm_record.dart`
- [ ] 4. `feat: add farm records and offline synchronization UI`.
  - `lib/features/farm_records/farm_records_page.dart`
- [ ] 5. `feat: add market pricing and analysis screen`.
  - `lib/features/market_prices/market_prices_page.dart`

### M9: Member 9 (details missing) — `feature/member9-settings-knowledge`

12 files; 2,753 Dart lines including existing tests; 5 logical commits.

- [ ] 1. `feat: add locale persistence across platforms`.
  - `lib/settings/locale_store.dart`
  - `lib/settings/locale_store_io.dart`
  - `lib/settings/locale_store_stub.dart`
  - `lib/settings/locale_store_web.dart`
- [ ] 2. `feat: add localization resources and fallback delegates`.
  - `lib/l10n/app_am.arb`
  - `lib/l10n/app_en.arb`
  - `lib/l10n/app_localizations.dart`
  - `lib/l10n/app_om.arb`
  - `lib/l10n/fallback_localizations.dart`
- [ ] 3. `feat: add shared application settings state`.
  - `lib/settings/app_settings.dart`
- [ ] 4. `feat: add application preferences screen`.
  - `lib/settings/settings_page.dart`
- [ ] 5. `feat: add searchable knowledge library`.
  - `lib/features/knowledge_base/knowledge_base_page.dart`

## Step-by-step Git commands for each member

### Maintainer bootstrap (instructions only; no push performed)

An empty remote has no main/dev to clone. Shashin's five foundation commits have been created locally on `feature/shashin-foundation`; startup/DI remain deferred. The first local commit is the documentation seed (including attribution, handover metadata and the packaging tool). Have another member review that seed before publishing it. Create main and dev at that SAME root commit, then publish the foundation branch and open its PR to dev for commits 2–5. Do not independently initialize main in another clone: unrelated root commits prevent normal pull requests. These commands are future instructions only; no remote was configured or pushed by the preparation work.

```powershell
# Run in the existing local project with the five foundation commits.
git remote add origin https://github.com/Shashin2002/GreenPlan_NSBM_MAD.git
git ls-remote --heads origin
# STOP if the remote is not empty; inspect and reconcile rather than force-push.
$seedCommit = git rev-list --max-parents=0 feature/shashin-foundation
git branch main $seedCommit
git branch dev $seedCommit
git push -u origin main
git push -u origin dev
git push -u origin feature/shashin-foundation
# GitHub: PR feature/shashin-foundation -> dev; request M2 review.
```

Do not recreate main if the remote is already initialized. Fetch and inspect first. Do not force-push. Configure main/dev to require PRs and one approval by someone other than the author. All feature work targets dev. Preserve individual feature commits with a merge commit instead of squash if the team wants the small commits visible.

### Copy and commit rules

Each member downloads their own ZIP under `handover/packages/`. Extract it to a staging folder OUTSIDE their clone, preserving paths. Copy only the files for the next checklist commit into the clone; never copy .git or an entire old project. `git add` below stages exact checklist paths. Inspect `git diff --cached --name-only` and `git diff --cached --check` before committing; inspect content privately without pasting credentials. Do not run `git add .` or `git add -A`.

Commands below are for the named person on their own machine. Missing identities MUST be replaced first. No command sets any other person's authorship. Open each PR in the GitHub UI, base `dev`, compare your feature branch; include attribution, changed behavior, validation, limitations and a reviewer. Local repository preparation does not push anything automatically.

### M1: Shashin Sandeepa

The five initial commits already exist locally. Do not recreate them with the commands below. Use the bootstrap procedure to publish their shared ancestry, then resume this same feature branch only for deferred commit 6 after all feature branches merge. The commands below also document the per-file grouping for a fresh handover; skip files already present in the seed and never create empty duplicate commits. The final foundation commit also includes a correction to these publishing instructions.

```powershell
git clone https://github.com/Shashin2002/GreenPlan_NSBM_MAD.git GreenPlan-shashin
cd GreenPlan-shashin
git config user.name "Shashin Sandeepa"
git config user.email "shashinsandeepa2002@gmail.com"
git checkout dev
git pull --ff-only origin dev
git checkout -b feature/shashin-foundation
# Copy ONLY checklist commit 1 files from the extracted handover into this clone.
git add -- "CHANGELOG.md"
git add -- "COMMIT_PLAN.md"
git add -- "CONTRIBUTING.md"
git add -- "LICENSE"
git add -- "README.md"
git add -- "docs/API_REFERENCE.md"
git add -- "docs/ARCHITECTURE.md"
git add -- "docs/ENTERPRISE_REVIEW.md"
git add -- "docs/FEATURES.md"
git add -- "docs/GREENPLAN_CLEANUP_AUDIT.md"
git add -- "docs/GREENPLAN_CLEANUP_REPORT.md"
git add -- "docs/GREENPLAN_FUTURE_MODULES.md"
git add -- "docs/GREENPLAN_PHASE1C_REPORT.md"
git add -- "docs/GREENPLAN_STABILIZATION_REPORT.md"
git add -- "docs/QUICK_REFERENCE_AM.md"
git add -- "docs/README.md"
git add -- "docs/SETUP.md"
git add -- "docs/USER_GUIDE.md"
git add -- "handover/HANDOVER.md"
git add -- "handover/ownership.json"
git add -- "test.md"
git add -- "tools/prepare_handover.py"
git diff --cached --name-only
git diff --cached --check
git commit -m "docs: document source attribution and team handover" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 2 files from the extracted handover into this clone.
git add -- ".env.example"
git add -- ".github/workflows/ci.yml"
git add -- ".gitignore"
git add -- "analysis_options.yaml"
git add -- "android/.gitignore"
git add -- "android/app/build.gradle"
git add -- "android/app/src/debug/AndroidManifest.xml"
git add -- "android/app/src/main/AndroidManifest.xml"
git add -- "android/app/src/main/kotlin/com/example/smart_gebere/MainActivity.kt"
git add -- "android/app/src/main/res/drawable-v21/launch_background.xml"
git add -- "android/app/src/main/res/drawable/launch_background.xml"
git add -- "android/app/src/main/res/mipmap-hdpi/ic_launcher.png"
git add -- "android/app/src/main/res/mipmap-mdpi/ic_launcher.png"
git add -- "android/app/src/main/res/mipmap-xhdpi/ic_launcher.png"
git add -- "android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png"
git add -- "android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png"
git add -- "android/app/src/main/res/values-night/styles.xml"
git add -- "android/app/src/main/res/values/styles.xml"
git add -- "android/app/src/profile/AndroidManifest.xml"
git add -- "android/build.gradle"
git add -- "android/gradle.properties"
git add -- "android/gradle/wrapper/gradle-wrapper.properties"
git add -- "android/settings.gradle"
git add -- "devtools_options.yaml"
git add -- "firebase.json"
git add -- "firestore.rules"
git add -- "ios/.gitignore"
git add -- "ios/Flutter/AppFrameworkInfo.plist"
git add -- "ios/Flutter/Debug.xcconfig"
git add -- "ios/Flutter/Release.xcconfig"
git add -- "ios/Runner.xcodeproj/project.pbxproj"
git add -- "ios/Runner.xcodeproj/project.xcworkspace/contents.xcworkspacedata"
git add -- "ios/Runner.xcodeproj/project.xcworkspace/xcshareddata/IDEWorkspaceChecks.plist"
git add -- "ios/Runner.xcodeproj/project.xcworkspace/xcshareddata/WorkspaceSettings.xcsettings"
git add -- "ios/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme"
git add -- "ios/Runner.xcworkspace/contents.xcworkspacedata"
git add -- "ios/Runner.xcworkspace/xcshareddata/IDEWorkspaceChecks.plist"
git add -- "ios/Runner.xcworkspace/xcshareddata/WorkspaceSettings.xcsettings"
git add -- "ios/Runner/AppDelegate.swift"
git add -- "ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json"
git add -- "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png"
git add -- "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-20x20@1x.png"
git add -- "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-20x20@2x.png"
git add -- "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-20x20@3x.png"
git add -- "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-29x29@1x.png"
git add -- "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-29x29@2x.png"
git add -- "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-29x29@3x.png"
git add -- "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-40x40@1x.png"
git add -- "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-40x40@2x.png"
git add -- "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-40x40@3x.png"
git add -- "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-60x60@2x.png"
git add -- "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-60x60@3x.png"
git add -- "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-76x76@1x.png"
git add -- "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-76x76@2x.png"
git add -- "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-83.5x83.5@2x.png"
git add -- "ios/Runner/Assets.xcassets/LaunchImage.imageset/Contents.json"
git add -- "ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage.png"
git add -- "ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage@2x.png"
git add -- "ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage@3x.png"
git add -- "ios/Runner/Assets.xcassets/LaunchImage.imageset/README.md"
git add -- "ios/Runner/Base.lproj/LaunchScreen.storyboard"
git add -- "ios/Runner/Base.lproj/Main.storyboard"
git add -- "ios/Runner/Info.plist"
git add -- "ios/Runner/Runner-Bridging-Header.h"
git add -- "ios/RunnerTests/RunnerTests.swift"
git add -- "linux/.gitignore"
git add -- "linux/CMakeLists.txt"
git add -- "linux/flutter/CMakeLists.txt"
git add -- "linux/flutter/generated_plugin_registrant.cc"
git add -- "linux/flutter/generated_plugin_registrant.h"
git add -- "linux/flutter/generated_plugins.cmake"
git add -- "linux/main.cc"
git add -- "linux/my_application.cc"
git add -- "linux/my_application.h"
git add -- "macos/.gitignore"
git add -- "macos/Flutter/Flutter-Debug.xcconfig"
git add -- "macos/Flutter/Flutter-Release.xcconfig"
git add -- "macos/Flutter/GeneratedPluginRegistrant.swift"
git add -- "macos/Runner.xcodeproj/project.pbxproj"
git add -- "macos/Runner.xcodeproj/project.xcworkspace/xcshareddata/IDEWorkspaceChecks.plist"
git add -- "macos/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme"
git add -- "macos/Runner.xcworkspace/contents.xcworkspacedata"
git add -- "macos/Runner.xcworkspace/xcshareddata/IDEWorkspaceChecks.plist"
git add -- "macos/Runner/AppDelegate.swift"
git add -- "macos/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json"
git add -- "macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_1024.png"
git add -- "macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_128.png"
git add -- "macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_16.png"
git add -- "macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_256.png"
git add -- "macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_32.png"
git add -- "macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_512.png"
git add -- "macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_64.png"
git add -- "macos/Runner/Base.lproj/MainMenu.xib"
git add -- "macos/Runner/Configs/AppInfo.xcconfig"
git add -- "macos/Runner/Configs/Debug.xcconfig"
git add -- "macos/Runner/Configs/Release.xcconfig"
git add -- "macos/Runner/Configs/Warnings.xcconfig"
git add -- "macos/Runner/DebugProfile.entitlements"
git add -- "macos/Runner/Info.plist"
git add -- "macos/Runner/MainFlutterWindow.swift"
git add -- "macos/Runner/Release.entitlements"
git add -- "macos/RunnerTests/RunnerTests.swift"
git add -- "pubspec.lock"
git add -- "pubspec.yaml"
git add -- "web/favicon.png"
git add -- "web/icons/Icon-192.png"
git add -- "web/icons/Icon-512.png"
git add -- "web/icons/Icon-maskable-192.png"
git add -- "web/icons/Icon-maskable-512.png"
git add -- "web/index.html"
git add -- "web/manifest.json"
git add -- "web/preview.json"
git add -- "windows/.gitignore"
git add -- "windows/CMakeLists.txt"
git add -- "windows/flutter/CMakeLists.txt"
git add -- "windows/flutter/generated_plugin_registrant.cc"
git add -- "windows/flutter/generated_plugin_registrant.h"
git add -- "windows/flutter/generated_plugins.cmake"
git add -- "windows/runner/CMakeLists.txt"
git add -- "windows/runner/Runner.rc"
git add -- "windows/runner/flutter_window.cpp"
git add -- "windows/runner/flutter_window.h"
git add -- "windows/runner/main.cpp"
git add -- "windows/runner/resource.h"
git add -- "windows/runner/resources/app_icon.ico"
git add -- "windows/runner/runner.exe.manifest"
git add -- "windows/runner/utils.cpp"
git add -- "windows/runner/utils.h"
git add -- "windows/runner/win32_window.cpp"
git add -- "windows/runner/win32_window.h"
git diff --cached --name-only
git diff --cached --check
git commit -m "chore: configure Flutter platform scaffolding and dependency locks" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 3 files from the extracted handover into this clone.
git add -- "lib/core/errors/exceptions.dart"
git add -- "lib/core/errors/failures.dart"
git add -- "lib/core/network/network_info.dart"
git add -- "lib/core/services/logger_service.dart"
git add -- "lib/core/usecases/usecase.dart"
git add -- "lib/core/utils/input_validator.dart"
git add -- "test/core/utils/input_validator_test.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add shared error handling and validation contracts" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 4 files from the extracted handover into this clone.
git add -- "lib/core/services/connectivity_io.dart"
git add -- "lib/core/services/connectivity_service.dart"
git add -- "lib/core/services/connectivity_stub.dart"
git add -- "lib/core/services/connectivity_web.dart"
git add -- "lib/core/services/offline_storage.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add offline cache and connectivity infrastructure" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 5 files from the extracted handover into this clone.
git add -- "lib/core/models/knowledge_article.dart"
git add -- "lib/core/models/market_price.dart"
git add -- "lib/core/services/content_service.dart"
git add -- "lib/utils/theme/app_theme.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add content contracts and shared theme foundations" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
git push -u origin feature/shashin-foundation
# Open PR to dev for commits 1-5; wait for review and merge.
# STOP: commit 6 is performed only after all feature PRs merge.
# Resume this branch, fetch origin and merge origin/dev first.
# Copy ONLY checklist commit 6 files from the extracted handover into this clone.
git add -- "lib/core/di/injection.dart"
git add -- "lib/main.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: wire application startup and dependency registration" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
git push -u origin feature/shashin-foundation
# GitHub: open PR, base dev, compare feature/shashin-foundation.
```

### M2: Chamoth (full name unconfirmed)

```powershell
git clone https://github.com/Shashin2002/GreenPlan_NSBM_MAD.git GreenPlan-chamoth
cd GreenPlan-chamoth
git config user.name "TBD_M2_FULL_NAME"
git config user.email "peshanchamoth759@gmail.com"
git checkout dev
git pull --ff-only origin dev
git checkout -b feature/chamoth-authentication
# Copy ONLY checklist commit 1 files from the extracted handover into this clone.
git add -- "lib/features/auth/domain/entities/user_entity.dart"
git add -- "lib/features/auth/domain/repositories/auth_repository.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add authentication entities and repository contract" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 2 files from the extracted handover into this clone.
git add -- "lib/features/auth/data/repositories/auth_repository_impl.dart"
git add -- "lib/features/auth/domain/usecases/login_usecase.dart"
git add -- "lib/features/auth/domain/usecases/logout_usecase.dart"
git add -- "lib/features/auth/domain/usecases/signup_usecase.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add Firebase authentication repository and use cases" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 3 files from the extracted handover into this clone.
git add -- "lib/features/chamoth/presentation/widgets/green_plan_auth_scaffold.dart"
git add -- "lib/features/chamoth/presentation/widgets/green_plan_benefit_card.dart"
git add -- "lib/features/chamoth/presentation/widgets/green_plan_logo.dart"
git add -- "lib/features/chamoth/presentation/widgets/green_plan_primary_button.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add reusable authentication widgets" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 4 files from the extracted handover into this clone.
git add -- "lib/auth/login/login.dart"
git add -- "lib/auth/signup/registration_service.dart"
git add -- "lib/auth/signup/sign_up.dart"
git add -- "lib/splash/splash_screen.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add login registration and welcome screens" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 5 files from the extracted handover into this clone.
git add -- "lib/stream/stream_provider.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: route sessions through the authentication gate" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 6 files from the extracted handover into this clone.
git add -- "test/features/auth/domain/usecases/login_usecase_test.dart"
git add -- "test/features/chamoth/presentation/pages/login_page_test.dart"
git add -- "test/features/chamoth/presentation/pages/splash_welcome_page_test.dart"
git add -- "test/features/chamoth/stream/auth_session_gate_test.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "test: cover authentication use cases and session screens" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
git push -u origin feature/chamoth-authentication
# GitHub: open PR, base dev, compare feature/chamoth-authentication.
```

### M3: Sachintha Dilshan

```powershell
git clone https://github.com/Shashin2002/GreenPlan_NSBM_MAD.git GreenPlan-sachintha
cd GreenPlan-sachintha
git config user.name "Sachintha Dilshan"
git config user.email "dilshans626@gmail.com"
git checkout dev
git pull --ff-only origin dev
git checkout -b feature/sachintha-dashboard
# Copy ONLY checklist commit 1 files from the extracted handover into this clone.
git add -- "assets/image_1.jpg"
git add -- "assets/image_2.jpg"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add dashboard brand assets" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 2 files from the extracted handover into this clone.
git add -- "lib/Home/widgets/animated_hero_section.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add dashboard hero presentation" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 3 files from the extracted handover into this clone.
git add -- "lib/Loading/loading.dart"
git add -- "lib/onboarding/onboarding_page.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add first-run onboarding and loading screen" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 4 files from the extracted handover into this clone.
git add -- "lib/features/privacy/privacy_page.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add privacy and account data controls" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 5 files from the extracted handover into this clone.
git add -- "lib/Home/Home.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: integrate dashboard feature navigation" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
git push -u origin feature/sachintha-dashboard
# GitHub: open PR, base dev, compare feature/sachintha-dashboard.
```

### M4: Member 4 (name unconfirmed)

```powershell
git clone https://github.com/Shashin2002/GreenPlan_NSBM_MAD.git GreenPlan-member4
cd GreenPlan-member4
git config user.name "TBD_M4_FULL_NAME"
git config user.email "sudeesharavisara2@gmail.com"
git checkout dev
git pull --ff-only origin dev
git checkout -b feature/member4-crop-management
# Copy ONLY checklist commit 1 files from the extracted handover into this clone.
git add -- "lib/features/farmer/domain/entities/crop_entity.dart"
git add -- "lib/features/farmer/domain/entities/farmer_entity.dart"
git add -- "lib/features/farmer/domain/entities/field_entity.dart"
git add -- "lib/features/farmer/domain/entities/week_entity.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add farmer crop field and week entities" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 2 files from the extracted handover into this clone.
git add -- "lib/features/farmer/domain/repositories/farmer_repository.dart"
git add -- "lib/features/farmer/domain/usecases/get_crops_usecase.dart"
git add -- "lib/features/farmer/domain/usecases/get_farmer_usecase.dart"
git add -- "lib/features/farmer/domain/usecases/save_crop_usecase.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add farmer repository contract and use cases" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 3 files from the extracted handover into this clone.
git add -- "lib/features/farmer/data/repositories/farmer_repository_impl.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add Firestore farmer repository" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 4 files from the extracted handover into this clone.
git add -- "lib/task_management/descrition.dart"
git add -- "lib/task_management/list_suggestion.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add crop recommendation entry and results" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 5 files from the extracted handover into this clone.
git add -- "lib/Home/cropdetailpage.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add crop detail presentation" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 6 files from the extracted handover into this clone.
git add -- "test/features/farmer/domain/entities/crop_entity_test.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "test: cover crop entity behavior" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
git push -u origin feature/member4-crop-management
# GitHub: open PR, base dev, compare feature/member4-crop-management.
```

### M5: Member 5 (name unconfirmed)

```powershell
git clone https://github.com/Shashin2002/GreenPlan_NSBM_MAD.git GreenPlan-member5
cd GreenPlan-member5
git config user.name "TBD_M5_FULL_NAME"
git config user.email "wijesekarahansi85@gmail.com"
git checkout dev
git pull --ff-only origin dev
git checkout -b feature/member5-scheduling
# Copy ONLY checklist commit 1 files from the extracted handover into this clone.
git add -- "lib/scheduling/schedule.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: generate crop schedules with Gemini" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 2 files from the extracted handover into this clone.
git add -- "lib/Home/weeklydetailpage.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: show weekly crop tasks" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 3 files from the extracted handover into this clone.
git add -- "lib/Home/expected_event.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: show expected crop events" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 4 files from the extracted handover into this clone.
git add -- "lib/Home/created_task.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: display saved tasks and completion state" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 5 files from the extracted handover into this clone.
git add -- "lib/Home/task_creation.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add dashboard task creation actions" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
git push -u origin feature/member5-scheduling
# GitHub: open PR, base dev, compare feature/member5-scheduling.
```

### M6: Member 6 (name unconfirmed)

```powershell
git clone https://github.com/Shashin2002/GreenPlan_NSBM_MAD.git GreenPlan-member6
cd GreenPlan-member6
git config user.name "TBD_M6_FULL_NAME"
git config user.email "TBD_MEMBER6_EMAIL"
git checkout dev
git pull --ff-only origin dev
git checkout -b feature/member6-crop-health
# Copy ONLY checklist commit 1 files from the extracted handover into this clone.
git add -- "lib/core/models/detection_history.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add crop diagnosis history model" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 2 files from the extracted handover into this clone.
git add -- "lib/core/services/ai_reliability.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add reusable AI request reliability helpers" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 3 files from the extracted handover into this clone.
git add -- "lib/Disease_page/DiseaseDetection.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add image-based disease detection workflow" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 4 files from the extracted handover into this clone.
git add -- "lib/features/ai_doctor/ai_crop_doctor_page.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add AI crop doctor and diagnosis history" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
git push -u origin feature/member6-crop-health
# GitHub: open PR, base dev, compare feature/member6-crop-health.
```

### M7: Member 7 (name unconfirmed)

```powershell
git clone https://github.com/Shashin2002/GreenPlan_NSBM_MAD.git GreenPlan-member7
cd GreenPlan-member7
git config user.name "TBD_M7_FULL_NAME"
git config user.email "kavishkadewduni@gmail.com"
git checkout dev
git pull --ff-only origin dev
git checkout -b feature/member7-weather-yield-mapping
# Copy ONLY checklist commit 1 files from the extracted handover into this clone.
git add -- "lib/core/services/weather_service.dart"
git add -- "lib/geo_Location/location.dart"
git add -- "lib/geo_Location/wetherdata.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add location and weather data services" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 2 files from the extracted handover into this clone.
git add -- "lib/features/weather_advisor/weather_advisor_page.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add weather advisory presentation" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 3 files from the extracted handover into this clone.
git add -- "lib/features/field_mapping/field_mapping_page.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add GPS field mapping and area management" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 4 files from the extracted handover into this clone.
git add -- "lib/features/yield_prediction/yield_prediction_page.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add yield prediction and chart presentation" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
git push -u origin feature/member7-weather-yield-mapping
# GitHub: open PR, base dev, compare feature/member7-weather-yield-mapping.
```

### M8: Member 8 (details missing)

```powershell
git clone https://github.com/Shashin2002/GreenPlan_NSBM_MAD.git GreenPlan-member8
cd GreenPlan-member8
git config user.name "TBD_M8_FULL_NAME"
git config user.email "TBD_MEMBER8_EMAIL"
git checkout dev
git pull --ff-only origin dev
git checkout -b feature/member8-farm-business
# Copy ONLY checklist commit 1 files from the extracted handover into this clone.
git add -- "lib/core/models/farm_profile.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add farm profile domain model" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 2 files from the extracted handover into this clone.
git add -- "lib/features/farm_profile/farm_profile_page.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add farm profile editor and persistence" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 3 files from the extracted handover into this clone.
git add -- "lib/core/models/farm_record.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add farm record domain model" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 4 files from the extracted handover into this clone.
git add -- "lib/features/farm_records/farm_records_page.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add farm records and offline synchronization UI" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 5 files from the extracted handover into this clone.
git add -- "lib/features/market_prices/market_prices_page.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add market pricing and analysis screen" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
git push -u origin feature/member8-farm-business
# GitHub: open PR, base dev, compare feature/member8-farm-business.
```

### M9: Member 9 (details missing)

```powershell
git clone https://github.com/Shashin2002/GreenPlan_NSBM_MAD.git GreenPlan-member9
cd GreenPlan-member9
git config user.name "TBD_M9_FULL_NAME"
git config user.email "TBD_MEMBER9_EMAIL"
git checkout dev
git pull --ff-only origin dev
git checkout -b feature/member9-settings-knowledge
# Copy ONLY checklist commit 1 files from the extracted handover into this clone.
git add -- "lib/settings/locale_store.dart"
git add -- "lib/settings/locale_store_io.dart"
git add -- "lib/settings/locale_store_stub.dart"
git add -- "lib/settings/locale_store_web.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add locale persistence across platforms" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 2 files from the extracted handover into this clone.
git add -- "lib/l10n/app_am.arb"
git add -- "lib/l10n/app_en.arb"
git add -- "lib/l10n/app_localizations.dart"
git add -- "lib/l10n/app_om.arb"
git add -- "lib/l10n/fallback_localizations.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add localization resources and fallback delegates" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 3 files from the extracted handover into this clone.
git add -- "lib/settings/app_settings.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add shared application settings state" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 4 files from the extracted handover into this clone.
git add -- "lib/settings/settings_page.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add application preferences screen" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
# Copy ONLY checklist commit 5 files from the extracted handover into this clone.
git add -- "lib/features/knowledge_base/knowledge_base_page.dart"
git diff --cached --name-only
git diff --cached --check
git commit -m "feat: add searchable knowledge library" -m "Import existing project source; original license retained. Reviewed by the committing contributor."
git push -u origin feature/member9-settings-knowledge
# GitHub: open PR, base dev, compare feature/member9-settings-knowledge.
```

## Conflict-resolution tips and PR review rules

- Before opening/updating a PR, ensure your work is committed, then `git fetch origin` and `git merge origin/dev` on your feature branch. For M1 deferred startup commit, merge origin/dev before copying main.dart and injection.dart. Keep M1's feature branch after its first PR, then reopen it for integration.
- Resolve each conflict with its owner. Remove conflict markers, stage only resolved paths, then `git commit`. `git merge --abort` safely cancels an unresolved merge. Do not choose all ours/theirs or force-push to hide a conflict.
- Only M1 edits pubspec.yaml/pubspec.lock, Firebase schema/rules, shared cache/contracts and startup wiring. Request changes instead of replacing them from another ZIP. Regenerate lockfiles through `flutter pub get`, not by hand merging version numbers.
- Reviewer rotation: M1 reviewed by M2; M2 by M3; M3 by M4; M4 by M5; M5 by M6; M6 by M7; M7 by M8; M8 by M9; M9 by M1. Replace TBD identities before requesting reviews. Nobody approves their own PR.
- Reviewer verifies exclusive ownership, source attribution, no credentials, no artifacts, file paths/case on Linux, schema consistency, and honest validation evidence. Existing auth tests accompany M2 and crop entity test accompanies M4. M1 owns validator tests. No tests are invented merely to inflate contribution counts.
- During the documented import window, unresolved forward imports must be named in PR descriptions. No release approval until the complete source passes checks. If build-required branch protection is mandatory throughout, do the route/callback refactor first; do not bypass required checks.
- Final integration: `flutter pub get`, `flutter analyze --no-fatal-infos`, `flutter test`, `flutter build web`, and an Android debug build with the configured SDK. Record actual outputs and fix errors/warnings; do not mark planned checks passed in advance. Exercise signup/login, cache/offline behavior, scheduling, weather, health, records, privacy and permissions manually with the approved Firebase project. Existing Firestore subcollection/content rule gaps need explicit decisions/tests.
- Final release: open dev -> main PR, obtain a non-author approval (prefer two reviewers for the release), attach validation evidence, merge using a merge commit, then tag a release if desired. No direct push to main.

## .gitignore check

Root ignore rules exclude `.env` variants (except blank `.env.example`), node_modules, Flutter build/cache/generated outputs, coverage, local SDK paths, editor metadata, private keys/certificates/signing files, service-account credentials, local Firebase client configs, history backups and generated member ZIPs. Nested platform .gitignore rules remain active. Keep pubspec.lock for this application. Keep LICENSE and attribution.

Validate locally: `git check-ignore .env node_modules/example build/web/index.html lib/firebase_options.dart android/app/google-services.json`; `git check-ignore .env.example` should print nothing and return 1. Review `git diff --cached --name-only` before every commit. Do not add ignored files with `git add -f`.

## Handover source packages and balance

`python tools/prepare_handover.py` validates all publishable files have exactly one owner and creates nine ZIPs under ignored `handover/packages/`. Each ZIP contains only its owner's source paths; it is not a runnable independent application. Clone the shared repository and apply each package according to the checklist. Never send the entire local project directory. Members review and understand imported code before publishing it under their own maintenance ownership. Packages exclude the prior stash, credentials, .git, local Firebase config and build outputs.

The current package assignment balances Dart source and complexity, not generated icons/scaffolding file counts. M1 has more files because platform hosts and documentation are centralized; M6/M7 have fewer but larger AI/location screens. Existing monolithic screens are kept intact rather than split into arbitrary line ranges. This is approximate workload balance, not a claim of equal historic contribution.

| Member | Files | Dart lines (including tests) | Planned commits |
|---|---:|---:|---:|
| M1 shashin | 170 | 2,951 | 6 |
| M2 chamoth | 19 | 2,562 | 6 |
| M3 sachintha | 7 | 3,332 | 5 |
| M4 member4 | 13 | 3,138 | 6 |
| M5 member5 | 5 | 3,497 | 5 |
| M6 member6 | 4 | 2,894 | 4 |
| M7 member7 | 6 | 3,386 | 4 |
| M8 member8 | 5 | 2,712 | 5 |
| M9 member9 | 12 | 2,753 | 5 |

M1 commits 1–5 can be created locally now; commit 6 is deferred. The source itself has not been refactored to remove cyclic imports. Unknown team identities and Firebase project approval remain human prerequisites. No member is assigned another person's original authorship.
