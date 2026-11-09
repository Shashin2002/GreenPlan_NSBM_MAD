# GreenPlan Popup UI Audit

## Scope and counting method

This is a static-source inventory of transient user-facing overlays in `lib/`:
SnackBars, dialog routes, modal bottom sheets, popup menus, and the Material
date/time pickers. Each row groups repeated call sites in the same screen and
summarizes their displayed text; localized copy is identified by its
localization key or source rather than duplicated in every language.

**Design count: 12 visual/component patterns.** This count groups by the
component structure and explicit visual treatment, not by each message,
button combination, or call site:

| # | Pattern | Where it appears |
|---|---|---|
| 1 | Theme-default SnackBar | Most status, success, and error messages across Home, profile, farm records, harvest, finance, and greenhouse flows. |
| 2 | Explicitly styled SnackBar (color, floating behavior, shape, duration, or action) | Settings, AI/disease tools, crop details, field mapping, fertilizer tools, and selected designer flows. |
| 3 | Theme-default `AlertDialog` | Information, confirmation, and data-entry dialogs throughout the app. |
| 4 | Branded/rounded `AlertDialog` with explicit icon or action styling | Settings, Home, crop deletion, AI tips, crop-cycle and fertilizer confirmations. |
| 5 | Custom `Dialog` layout | Settings sign-out confirmation. |
| 6 | `SimpleDialog` choice list | Finance contact selection and harvest reminder lead-time selection. |
| 7 | Material modal bottom sheet with default surface treatment | Crop-recommendation alerts, harvest history, and other simple informational sheets. |
| 8 | Custom rounded/transparent modal sheet | Disease analysis/history, crop guides/details, task details, image-source pickers, crop pickers, and record details. |
| 9 | Material `PopupMenuButton` menu | AI Crop Doctor, greenhouse dashboard, and harvest detail. |
| 10 | Progress-content dialog | Privacy data export/deletion and planting-guide upload; loading content is a spinner plus a short label. |
| 11 | Material date-picker dialog | Finance, farm records, harvest, greenhouse design, and fertilizer scheduling. |
| 12 | Material time-picker dialog | Finance forms, harvest logging, and fertilizer scheduling. |

These are 12 audit-level patterns, not a claim that every instance is pixel
identical: app theme, platform, copy length, and content affect the rendered
result. No native Toast/Fluttertoast API, `OverlayEntry`, or `showGeneralDialog`
implementation was found. Finance's `toast()` helper is just a wrapper around a
standard `ScaffoldMessenger` SnackBar. Inline page loading states and inline
spinners are called out separately below and are not counted as popup designs.

The app's shared popup theme now applies a white, softly elevated, rounded
surface and GreenPlan typography/color defaults to dialogs, SnackBars, bottom
sheets, popup menus, and date/time pickers. Explicit error/success colors and
custom sheet layouts remain where they carry meaning or define screen-specific
content. Shared feedback helpers are available for severity-colored SnackBars.
The temporary standalone gallery and its gallery-only tests have been removed;
neither was used by production navigation or application tests.

## Screen and source inventory

| Screen / area | Popup type and displayed message/content | Style, colors, buttons/actions | Source |
|---|---|---|---|
| Home Dashboard | Alert: “Notifications unavailable” and explanation that GreenPlan has no notification inbox/unread service. Alert: localized sign-out confirmation. SnackBars: localized phone-verified, add-phone, and profile-load-failed messages. | Notification and phone messages use theme-default AlertDialog/SnackBar. Sign-out alert is a rounded (20 px) AlertDialog, red logout icon and soft-red action, localized Cancel and Logout. | [`Home.dart`](../lib/Home/Home.dart) |
| Home Dashboard — created tasks | SnackBar: “Crop deleted.” | Theme-default SnackBar; no action button. | [`created_task.dart`](../lib/Home/created_task.dart) |
| Home Dashboard — expected events | Custom task bottom sheet showing event name, task checklist, and progress; failed updates display “Could not update tasks. Check your connection and try again.” | White sheet, 75% screen height, 24 px top corners, event-gradient header, task completion controls. Failure uses a theme-default SnackBar. | [`expected_event.dart`](../lib/Home/expected_event.dart) |
| Crop detail / planting progress | Delete confirmation with localized crop-specific warning; status SnackBar after delete or on failure. | Rounded 20 px AlertDialog, red delete icon and soft-red button; SnackBar uses the shared floating feedback style with success/error colors. Cancel/Delete actions. | [`cropdetailpage.dart`](../lib/Home/cropdetailpage.dart) |
| Crop suggestion / planting guide | Localized “Detailed information” alert with precision-farming benefits; suggestion failures show a localized error SnackBar. The crop list also renders loading/error states inline. | Theme-default AlertDialog with Close; theme-default SnackBar. Inline loading uses `LoadingPage`, not a popup. | [`descrition.dart`](../lib/task_management/descrition.dart), [`list_suggestion.dart`](../lib/task_management/list_suggestion.dart) |
| Crop planting schedule | Progress alert “Uploading, please wait”; on completion/error, a result alert with localized upload title, plan-saved or error text and OK; localized “Plant it?” confirmation. | Spinner and label in AlertDialog; result/confirmation alerts use 20 px rounded corners. Confirmation actions are Disagree/Agree, with green Agree button. | [`schedule.dart`](../lib/scheduling/schedule.dart) |
| Disease detection | Localized clear-history confirmation and “history cleared” SnackBar; image-source bottom sheet (camera/gallery); validation SnackBars (select image/model not initialized); copy-to-clipboard SnackBar; analysis-result and history-detail sheets. | Clear-history uses theme AlertDialog. Validation and copy SnackBars use the shared warning/error/success feedback helper with leading icons. Image picker is transparent-backed with a 24 px rounded themed surface. Result/detail sheets are 85% screen height with 24 px corners, drag handle, health/warning icon and color, confidence meter, markdown result, and close control. | [`DiseaseDetection.dart`](../lib/Disease_page/DiseaseDetection.dart) |
| AI Crop Doctor | Error SnackBar; camera/gallery image-source sheet; “Tips for better results” dialog; overflow popup menu with tips action. | Error SnackBar uses shared floating red feedback with an icon. Source sheet is white, 24 px rounded with a handle and Camera/Gallery actions. Tips AlertDialog is rounded 20 px with illustrated tip rows. Menu uses the Material popup-menu treatment. | [`ai_crop_doctor_page.dart`](../lib/features/ai_doctor/ai_crop_doctor_page.dart) |
| Crop recommendations | “How crop matches work” informational dialog; weather-alert information sheet; crop-detail sheet with crop, match score, preferred/current temperature, and Done. | Informational AlertDialog uses theme defaults. Alert information is a simple SafeArea sheet. Crop detail is white, transparent-backed with 24 px top corners, handle and green Done button. | [`crop_recommendation_page.dart`](../lib/features/crop_recommendation/crop_recommendation_page.dart) |
| Crop library | Crop growing-guide sheet with crop identity, variety/cycle, match/difficulty, guide text, and Got it / Use crop in this greenhouse action. | White transparent-backed sheet, rounded 24 px top, handle, green headings and action. | [`crop_library_page.dart`](../lib/features/crop_library/crop_library_page.dart) |
| Farm records | Record-details bottom sheet. Date selection uses Material date picker. | Scroll-controlled sheet with rounded 20 px top corners; date picker uses standard Material style. | [`farm_records_page.dart`](../lib/features/farm_records/farm_records_page.dart) |
| Farm profile | Localized “Please log in first” and “Profile saved” SnackBars. | Theme-default SnackBar. Save message is shown before returning from the form. | [`farm_profile_page.dart`](../lib/features/farm_profile/farm_profile_page.dart) |
| Personal profile editor | SnackBar: “Photo removed. Storage cleanup will be retried safely later.” | Theme-default SnackBar; no action button. Other profile-form errors are inline form messages, not popups. | [`edit_personal_profile_page.dart`](../lib/features/personal_profile/edit_personal_profile_page.dart) |
| Privacy settings | Export progress dialog; localized export-complete SnackBar; clear-local-data confirmation and completion SnackBar; delete-account confirmation (warning, description, password field) and deletion progress dialog; account-deletion error SnackBars; privacy-policy and terms dialogs. | Progress dialogs contain a spinner and localized label. Confirmations use theme AlertDialog; delete action/warning is soft red and local-clear action is orange. Policy/terms use scrollable AlertDialogs with Close. Error SnackBars use the shared red feedback style; success SnackBars use theme defaults. | [`privacy_page.dart`](../lib/features/privacy/privacy_page.dart) |
| Settings | Localized “coming soon”, cache-cleared, and AI-history-cleared SnackBars; clear-cache and clear-AI-history confirmation dialogs; password-reset dialog and success SnackBar; sign-out dialog and failure SnackBar. | SnackBars use shared info/success/error feedback styles with icons. Clear dialogs are rounded 20 px; destructive clear actions use soft red. Password dialog is rounded 20 px, green Send button and inline spinner/error. Sign-out uses a custom 24 px `Dialog`: pale-red icon tile, dark-green title, soft-red Sign out button, outlined Cancel, and inline progress spinner. | [`settings_page.dart`](../lib/settings/settings_page.dart), [`settings_change_password_dialog.dart`](../lib/settings/settings_change_password_dialog.dart) |
| Field mapping | SnackBars for location-services prompt, point added, location error, fewer than three points, missing field name, field saved, and save failure. | Theme-default SnackBars; “point added” is shortened to one second. No actions. | [`field_mapping_page.dart`](../lib/features/field_mapping/field_mapping_page.dart) |
| Yield prediction | Localized prediction-generation failure SnackBar with error substitution. | Theme-default SnackBar; no action. | [`yield_prediction_page.dart`](../lib/features/yield_prediction/yield_prediction_page.dart) |
| Bill of materials | “Edit [item] price” dialog with estimated-price input and validation; status/error messages use a shared SnackBar helper. | Theme-default AlertDialog with Cancel/Save price. SnackBar helper hides the current message before showing the next; no explicit color or shape. | [`bill_of_materials_page.dart`](../lib/features/bill_of_materials/bill_of_materials_page.dart) |
| Finance | “Farm insights” and selected-day summary alerts; buyers bottom sheet; sale details and payment-reminder alerts; clear-demo-ledger confirmation. Multiple operations report results/errors through a shared SnackBar helper. | Dialogs use theme-default AlertDialog with Close/Edit sale/Mark paid or Cancel/Clear demo actions. Buyers sheet is 70% screen height with buyer list and add/edit actions. SnackBars use theme defaults. | [`finance_page.dart`](../lib/features/finance/finance_page.dart) |
| Finance forms | Add custom crop dialog; contact chooser SimpleDialog; buyer/sale/expense/plan forms; form errors and save/load messages in SnackBars. Form date/time controls open standard pickers. | Theme-default AlertDialog and SimpleDialog; form actions are Cancel/Save. Save failure and contact-file validation use theme-default SnackBars. Date/time pickers use Material defaults. | [`finance_forms.dart`](../lib/features/finance/finance_forms.dart) |
| Harvest logging | Discard-unsaved-changes confirmation; add-plot and custom-crop dialogs; crop picker sheet; date/time pickers; SnackBars for load, validation, photo, save, and persistence errors/success. | Theme-default AlertDialogs with Keep editing/Discard or Cancel/Save. Crop-picker sheet is white, 24 px rounded, with search field and handle. SnackBars use theme defaults. | [`log_harvest_page.dart`](../lib/features/harvest/log_harvest_page.dart) |
| Harvest details and sales | Overflow menu with Delete harvest; delete confirmation; Add buyer and Record sale forms; SnackBars for buyer save, export, delete, and sale errors. | Menu uses Material popup-menu styling. Delete confirmation is theme AlertDialog with Cancel/Delete. Buyer and sale forms use theme AlertDialogs with text fields/dropdowns and Cancel/Save actions. SnackBars use theme defaults. | [`harvest_detail_page.dart`](../lib/features/harvest/harvest_detail_page.dart) |
| Harvest calendar | History bottom sheet (including empty state and record navigation); SnackBars for checklist-update and report-export failures. | Scroll-controlled SafeArea sheet, 75% screen height, white/default surface, list of records. SnackBars use theme defaults. | [`harvest_calendar_page.dart`](../lib/features/harvest/harvest_calendar_page.dart) |
| Harvest reminders | Reminder-management AlertDialog with loading, error, empty, and reminder-list states; lead-time SimpleDialog; date picker. | Theme AlertDialog up to 420 px wide; loading indicator is inside the dialog content, not a separate blocking dialog. Lead-time choices are “On harvest day” and 1–3 days before. | [`harvest_reminders.dart`](../lib/features/harvest/harvest_reminders.dart) |
| Legacy greenhouse designer | SnackBars: image-picker failure, “Calculating…”, and calculation result/error messages. | Theme-default SnackBars; previous message is hidden before the next. | [`greenhouse_designer.dart`](../lib/features/designer/greenhouse_designer.dart) |
| Greenhouse setup, location, materials, and design | Setup/location/design status or validation SnackBars; material validation message “Enter a valid non-negative quantity.”; “Start [crop] cycle” dialog with duration/date and Cancel/Start crop. | SnackBars use theme defaults. Crop-cycle AlertDialog uses theme defaults; date selection is a standard Material picker. | [`greenhouse_setup_page.dart`](../lib/features/greenhouse_designer/presentation/greenhouse_setup_page.dart), [`greenhouse_location_page.dart`](../lib/features/greenhouse_designer/presentation/greenhouse_location_page.dart), [`greenhouse_materials_page.dart`](../lib/features/greenhouse_designer/presentation/greenhouse_materials_page.dart), [`greenhouse_design_page.dart`](../lib/features/greenhouse_designer/presentation/greenhouse_design_page.dart) |
| Greenhouse dashboard | App-bar menu (Edit layout, Edit location, Materials & irrigation); “Log harvested yield” and “Schedule greenhouse task” dialogs; date picker for task schedule. | Menu uses Material popup-menu styling. Data-entry alerts use theme AlertDialog and Cancel/Save actions; date picker uses Material defaults. | [`greenhouse_dashboard_page.dart`](../lib/features/greenhouse_designer/presentation/greenhouse_dashboard_page.dart) |
| Greenhouse designer module | Shared status/error SnackBar helper. | Theme-default SnackBar; current message is hidden before showing the next. | [`greenhouse_designer_module.dart`](../lib/features/greenhouse_designer/presentation/greenhouse_designer_module.dart) |
| Fertilizer mix calculator | Validation/result SnackBars, including “Could not complete the action. Please retry.” | Shared floating SnackBar helper with success/error color variants; this flow replaces any currently visible message before showing the next. | [`fertilizer_mix_calculator_page.dart`](../lib/features/growing_operations/presentation/fertilizer_mix_calculator_page.dart) |
| Fertilizer schedule | Plan status and save SnackBars; complete/cancel and delete confirmations; retry SnackBar; scheduled-time confirmation; date/time pickers. | Confirmation dialogs use schedule theme, AlertDialog, and Go back/Confirm or Cancel/Delete. Delete action uses soft-red styling. Retry SnackBar has a Retry action. Date/time pickers use Material defaults. | [`fertilizer_schedule_page.dart`](../lib/features/growing_operations/presentation/fertilizer_schedule_page.dart) |
| Saved fertilizer recipes | Delete confirmation via `DialogRoute`; success/error SnackBars, error with Retry. | Scrollable AlertDialog; green Cancel and soft-red Delete action. SnackBars use theme defaults and the failure version adds Retry. | [`saved_fertilizer_recipes_page.dart`](../lib/features/growing_operations/presentation/saved_fertilizer_recipes_page.dart) |

## Loading and inline states (not separate popup designs)

- Privacy settings uses modal spinner-and-label AlertDialogs for data export and
  account deletion.
- Crop planting uses a modal progress AlertDialog while saving a plan.
- Harvest reminders shows a `CircularProgressIndicator` inside its reminder
  AlertDialog while the stream loads; it is not a second dialog.
- The password-reset button and Settings sign-out confirmation display inline
  spinners while their actions are pending.
- Dashboard cards, form pages, and sync status also contain inline loading
  indicators. These remain part of their page/dialog content and are not
  separate popup instances.

## Coverage notes

- Colors and control labels are reported as explicitly declared in source;
  where no explicit values are set, the app/platform Material theme supplies
  them.
- SnackBar copy that is dynamic is represented by its message purpose and
  interpolation (for example, backend error text or a crop/item name).
- This audit records current source patterns only. It does not evaluate visual
  consistency, localization completeness, runtime reachability, or accessibility.
