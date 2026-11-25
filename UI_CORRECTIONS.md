# Home, AI Bot and Calendar corrections

- Home uses a single Current Weather card. The duplicate orange weather panel is removed; loading, weather-page navigation, and retry remain available. The header/menu/profile/notifications show at desktop widths as well as mobile widths.
- AI Bot selected from Home's tab, dashboard quick action, or drawer uses the shared five-tab shell. Home passes the destination callback so the embedded advisor suppresses its own bottom bar. Independently opened advisor pages retain their standalone navigation.
- The composer photo button is a 48-pixel camera icon with an accessible tooltip at every screen width. Camera/gallery selection, text entry, microphone and send behavior remain connected.
- Calendar Harvest opens Harvest Calendar; Growth opens the saved crop-plan list; Fertilizer opens Fertilizer Mix Calculator. Filters and calendar markers remain selected after returning. All and Reminders continue filtering within Calendar.
- Growth crop cards now open CropDetailPage and use recorded completion for progress, instead of assuming elapsed weeks were completed. Home task/event widgets explicitly receive the current account ID.
- Existing Home/AI/calendar work is preserved; no reset, commit, push or deployment was performed.

## Verification
The focused advisor/calendar/Home checks passed: 36 tests. Regression checks cover one bottom navigation bar in an embedded advisor, icon-only photo upload opening Gallery, category navigation callbacks, a single weather card and responsive Home layouts.

Full-suite, focused analysis, and updated Chrome results are appended after completion. Cloud services still require a signed-in account, valid service configuration, compatible deployed Firestore rules, and camera/microphone permissions where applicable. Native Android behavior cannot be checked without a connected device. Automated widget/repository tests do not establish that every external service works in a real account.

## Final results
- Full Flutter suite: 297 passed, 1 skipped, zero failures (build/ui-fixes-full-tests.txt).
- Focused analysis: zero errors and warnings; 168 informational style findings remain in the analyzed files.
- Chrome release build succeeded. App running at http://localhost:8080/; Chrome DevTools verified greenplanReady=true and title GreenPlan.
- The final change after the full suite adds explicit Map type arguments; it does not change runtime behavior.
