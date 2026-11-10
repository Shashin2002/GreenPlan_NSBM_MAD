# Farming Calendar implementation

The Calendar destination in the existing five-tab shell now shows the reference-style green header, greenhouse banner, category chips, month grid, activity cards, and Add Activity control. The previous Home and AI Crop Doctor updates remain in the working tree.

## Navigation and UI
- Home owns the single Home / Designer / AI Bot / Calendar / Analytics navigation bar. Selecting Calendar changes the selected tab instead of opening the old harvest-only calendar route.
- Sunday-first dynamic months include adjacent dates, previous/next navigation, a date picker, today/selected styles, activity dots, and a category legend.
- Date selection, categories, upcoming activities, all activities, source detail links, and completion actions use the same projected records.
- Responsive layouts use vertical content on mobile and calendar/activity columns on larger screens. English, Sinhala, and Tamil layouts are tested at 320 and 1200 pixels with 1.6 text scaling.

## Data and persistence
- New files: `lib/features/farming_calendar/{farming_activity.dart,farming_calendar_gateway.dart,farming_calendar_page.dart,add_farming_activity_form.dart}`.
- Existing upper-case `Farmers/{uid}` crop weekly tasks and greenhouse plans, and lower-case `farmers/{uid}` harvests, records, and reminders are adapted without creating a separate calendar database.
- Existing owned device greenhouse plans are merged with cloud plans. Actual harvests and legacy same-id record mirrors are deduplicated. Invalid dates are skipped; no sample production activities are inserted.
- Weekly tasks retain their saved date ranges. Greenhouse harvest estimates require saved planting dates and crop durations. Completed states require saved completion flags or actual recorded actions; elapsed time alone never completes a task.
- Add Activity requires a real crop/greenhouse subject and saves through HarvestRepository with a stable ID for retries. Optional reminder model fields preserve legacy records. Completing crop tasks updates both existing completion representations in the original crop schedule transaction.
- Account checks guard calendar reads and mutations. Loading, partial-source failures, retry, empty/signed-out views, validation, save progress, and save errors are visible.
- Notification inbox links typed farming reminders to Calendar. Native alerts use the existing notification service. Web explains that background alerts are unavailable.
- AI account context includes scheduled farming reminders and the existing greenhouse collection.

## Localization
`lib/l10n/farming_calendar_strings.dart` adds matching English/Sinhala/Tamil keys through the existing AppLocalizations lookup and key-parity mechanism. Existing localizations remain intact.

## Validation
- Flutter pub get completed.
- Calendar unit, fake-Firestore persistence/ownership, existing local repository round-trip, and interaction/responsive tests added under `test/features/farming_calendar/`.
- Focused analysis across calendar and integrated Home/harvest/notification/AI files: zero errors and zero warnings; 58 informational style/lint findings remain.
- Full-suite verification found and fixed an existing expected-events live-update callback returning a Future from setState in `lib/Home/expected_event.dart`.
- Final full-suite and Chrome startup results are recorded below after completion.

## Deployment and device limits
The checked-in Firestore rules now contain owner-only access for the existing farm subcollections. They have not been deployed. Real cloud writes require compatible deployed rules and a signed-in account; no real-account end-to-end cloud write is claimed. Native reminders require device permissions and have not been validated on Android because no Android device/emulator is connected. Preview screenshots use test fixtures only.

## Git
Existing uncommitted Home, AI, authentication, and other project updates are preserved. No reset, stash, commit, push, merge, or rules deployment was performed.

## Final verification results
- Full Flutter suite: 295 passed, 1 skipped, zero failures (build/calendar-full-tests.txt).
- Chrome release compiled successfully and is running at http://localhost:8080/. Chrome DevTools verified greenplanReady=true and title GreenPlan.
- Calendar preview fixture test passed at 390 and 1440 pixels. Signed-in real-cloud calendar behavior still requires an authenticated account and compatible deployed rules.
- Git changes remain uncommitted; previous Home and AI implementation reports and assets are retained.
