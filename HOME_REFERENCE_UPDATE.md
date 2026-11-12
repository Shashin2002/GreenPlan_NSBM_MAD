# Home dashboard reference layout

Updated the production Home dashboard to follow the latest supplied image:

- Green header with menu, GreenPlan branding, notifications, and profile avatar on mobile and web.
- Greenhouse illustration banner with saved account name and greeting.
- Three compact summary cards: Active Crops, Total Tasks, and one weather card. No additional weather panel appears below.
- All 17 connected quick actions appear by default in five columns: Create Task, Designer, Scan Disease, Prices, Weather, Knowledge, AI Doctor, Yield Prediction, Field Map, My Greenhouses, Crop Advisor, Crop Library, Mix Calculator, Harvest Calendar, Log Harvest, Income Tracker, Cost Analysis.
- Compact Created Tasks cards show crop imagery where available, saved stage, days since planting, recorded completion progress, and open crop details. Expected Events keep their saved task statuses and completion controls.
- Extra desktop progress/yield panels were removed from Home to keep the same composition as the reference. Their features remain reachable from the existing destinations.
- Home content is limited to 760 pixels on wide browsers. The shared five-tab navigation remains intact, including the earlier AI Bot duplicate-navigation fix.

Names, totals, tasks, dates, and progress use real account data. Screenshot sample values are not inserted into production storage. The phone bezel, status bar, and surrounding photographic backdrop are presentation elements from the supplied mockup and are not part of the app screen.

Files: lib/Home/Home.dart, lib/Home/widgets/reference_dashboard.dart, lib/Home/widgets/home_feature_sections.dart, lib/Home/widgets/dashboard_stat_card.dart, lib/Home/created_task.dart. Regression coverage updated in test/Home/reference_dashboard_test.dart and test/Home/home_feature_sections_test.dart.

Validation: all 23 Home tests pass, including responsive widths, all 17 default quick actions, single weather card, account isolation, task updates, notifications, and larger-text layouts. Focused analysis found no errors or warnings; informational style findings remain. A separate visual fixture uses sample data only for the preview image in build/home-reference-preview.png.

Chrome release build succeeded and is running at http://localhost:8080/. Browser first-frame check passed. The visual fixture preview also passed without layout exceptions.

## Responsive fit corrections
Summary cards now share an equal height. Create Task follows the event cards in normal layout so it cannot cover activities. Home navigation is centered to the same maximum width as content on web. The quick-action grid uses four columns on screens below 340 pixels or with text scaling above 1.4, and five columns otherwise; card heights adapt to available width and text size. Bottom padding no longer reserves an oversized empty floating-button area.
Validation: 23 Home tests and 14 responsive/action checks passed, including widths 320/390/768/1440 at text scales 1.0 and 1.6 and the Create Task callback. Visual fixture passed. Analysis has no errors/warnings (72 informational findings).

## Desktop width correction
Removed the 760px Home and shared-navigation width limits in response to the browser screenshot. Home now fills available width, matching the other pages. Header and bottom navigation stretch across the window. Wide screens use nine quick-action columns (17 actions in two rows), medium widths use six, and mobile keeps its responsive four/five-column grid. Desktop cards remain at most 92 logical pixels high at normal text scaling. Desktop banner height is 155 pixels and content uses 24-pixel side padding.
Verification: all 30 Home tests passed, including explicit full-width assertions at 1920px, large text, and the nine-column compact desktop grid. Earlier mentions of a centered 760px desktop layout are superseded by this correction.
