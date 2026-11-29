# GreenPlan Features

GreenPlan is a greenhouse and crop farming assistant. It helps farmers plan greenhouses, schedule work, manage fertilizer, log harvests, track income and costs, and get AI crop advice.

This page lists what the app can do today and how ready each feature is.

## Status key

| Status | Meaning |
|---|---|
| Available | Built into the app and reachable from a screen. Covered by automated tests where noted in the audit. |
| Needs configuration | Built, but only works when the right service or key is set up (Firebase, Gemini API key, Cloudinary, Cloud Functions). |
| Partial | Works in part, or has known gaps listed in the notes. |
| Not available yet | Shown in the app as "Coming soon", or not built. |

Status is based on the current code in `lib/` and on `docs/GREENPLAN_FULL_FEATURE_AUDIT.md` and `docs/GREENPLAN_TEST_VERIFICATION_REPORT.md`. Some live flows (real sign-up, real AI replies, Android reminders) have not yet been tested end to end on a device.

## Platforms

| Platform | Status | Notes |
|---|---|---|
| Android | Available | Main target. Not yet verified on a physical device in the latest audit. |
| Web (Chrome) | Available | App starts and loads data. Background reminders do not fire in the browser. |
| iOS, Windows, macOS, Linux | Not available yet | The app shows an "unsupported platform" screen. |

## Getting started and account

| Feature | What it does | Status |
|---|---|---|
| Welcome screen | Pick a language, then **Get Started** (sign up) or **Log in**. | Available |
| Sign up | Full name, country, phone, email, password with strength check, terms consent. | Needs configuration (Firebase) |
| Account verification | Verify the new account by email link, or by linking your phone with an SMS code (OTP), then see an "Account created" screen. | Partial: live email/SMS delivery not tested; verification is not re-checked after app restart |
| Log in | Email and password, show/hide password, "Remember me". | Needs configuration (Firebase) |
| Forgot password | Sends a password reset link by email, with a resend timer. | Needs configuration (Firebase) |
| Log out | From the profile menu or settings, with a confirm dialog. | Available |
| Google / Apple sign-in | Not built. | Not available yet |
| First-run onboarding slides | Code exists but is not connected to the app flow. | Not available yet |

## Profile and settings

| Feature | What it does | Status |
|---|---|---|
| My Profile | View and edit personal details. | Available |
| Profile photo | Upload a profile photo. | Needs configuration (profile image service / Cloudinary) |
| Phone verification | Link and verify a phone number on your signed-in account with an SMS code (Sri Lankan numbers supported). It is not a way to log in. | Needs configuration (Firebase phone auth) |
| App language | English, Sinhala and Tamil. Chosen on the welcome screen or in Settings. | Partial: some screens still show English text |
| AI language | Choose English, Sinhala or Tamil for AI replies. | Available |
| Units | Measurement unit for field sizes; Celsius or Fahrenheit. | Available |
| Change / reset password | From Settings. | Needs configuration (Firebase) |
| Clear AI chat history | From Settings. | Available |
| Reminder time, weather alerts, export data, report AI issue, privacy policy, terms | Shown in Settings but open a "Coming soon" message. | Not available yet |
| Privacy controls | Toggles for analytics, location, data sharing and offline-only mode. | Partial: toggles are not saved and do not change app behavior |
| Delete account | Deletes the account and main cloud records. | Partial: some stored data may remain |

## Home and navigation

The app has five main tabs: **Home**, **Designer**, **AI Bot**, **Calendar** and **Analytics**. On wide screens the tabs appear as a side menu. The Android back button returns to the Home tab.

| Feature | What it does | Status |
|---|---|---|
| Dashboard | Greeting, weather, crop and task counts, crop overview, yield summary. | Partial: counts do not include every greenhouse plan |
| Quick actions | Create Task, Scan Disease, Weather, Knowledge, AI Doctor, Yield Prediction, Field Map. | Available |
| Feature shortcuts | Reminders, My Greenhouses, Crop Advisor, Crop Library, Fertilizer Schedule, Mix Calculator, Inventory, Harvest Calendar, Log Harvest, Income Tracker, Cost Analysis. | Available |
| New Plan, Planting Log, Growth Calendar shortcuts | Shown as "Coming soon". Use the Designer tab to create a plan. | Not available yet |
| Market prices card | Opens Market Prices. | Available |
| Notifications inbox | In-app notices with read/unread state and filters; tap to open the related screen. | Available |
| Side menu | My Greenhouses, My Profile, Farm Records, Prices, Weather Advisor, Knowledge Base, AI Crop Doctor, Yield Prediction, Field Mapping, Settings, Privacy. | Available |
| Offline indicator | Shows when the device is offline; some data is cached on the device. | Available |

## Greenhouse Designer

| Feature | What it does | Status |
|---|---|---|
| New plan wizard | Basic setup (name, crop, length, width, height, aisle width, tiers, orientation, budget) → location → layout → review and cost. | Available |
| Templates | Tomato, cucumber and pepper starting templates. | Available |
| Plan from measurement | Enter length, width and height to start a plan. | Available |
| Farm location | Enter latitude/longitude or use device location; pick climate zone and water source. Shows a coordinate preview, not a live map. | Available |
| Layout | Rows, columns, tiers, plant and row spacing, growing system, irrigation method, structure preview. | Partial: does not check that the layout physically fits the greenhouse |
| Bill of materials | Estimated quantities for structure and drip irrigation. | Partial: no real supplier prices |
| Greenhouse dashboard | Current crop cycle, progress, upcoming tasks, recent records, crop history; log watering, fertilizer and harvest; schedule tasks; scan disease. | Available |
| Edit plan | Edit layout and location from the greenhouse dashboard. | Partial: a failed save can still return to the dashboard |
| My Greenhouses | Search, filter, sort, open, edit and delete saved plans. | Available |
| Cloud save and offline sync | Saves to the cloud; offline edits sync later. | Needs configuration (Firebase) |
| Save as draft | Not built. | Not available yet |

## Crops

| Feature | What it does | Status |
|---|---|---|
| Crop Library | Search crops, view growing guides, add custom crops. | Available |
| Crop Advisor | Scores crops for your greenhouse using current weather and season. | Partial: uses default values if weather is missing |
| Create Task (AI crop plan) | Uses GPS and an optional mapped field to suggest crops, then builds a week-by-week plan and saves it. | Needs configuration (Gemini API key, Firebase) |
| Crop cycles and history | Start a crop cycle in a greenhouse; older cycles move to history. | Available |
| Growth stages | Not built. | Not available yet |

## Calendar and reminders

| Feature | What it does | Status |
|---|---|---|
| Farming calendar | Month view with markers for growth, fertilizer, harvest and reminder activities; filter by category. | Available |
| Add activity | Add a task or reminder with date and details. | Available |
| Activity details | Mark complete, edit or delete your own reminders, jump to the source screen. | Available |
| Upcoming activities and Reminders list | List of what is coming next. | Available |
| Phone reminders (Android) | Local notifications for reminders. | Partial: not tested on a device |
| Browser reminders | Do not fire on the web. | Not available yet |

## Fertilizer

| Feature | What it does | Status |
|---|---|---|
| Mix Calculator | Works out water and fertilizer amounts per plant and per tank batch. | Available |
| Saved recipes | Save, reopen and delete mix recipes. | Needs configuration (Firebase) |
| Mixing checklist and timer | Step-by-step mixing with a timer (start, pause, skip). | Available |
| Fertilizer Schedule | Plan feedings per crop plan; add, edit, delete and mark complete. | Needs configuration (Firebase) |
| Inventory | Track fertilizer stock, low-stock warnings, restock, deduct, barcode scan. | Needs configuration (Firebase) |
| Purchase history | See past restocks with supplier and price. | Needs configuration (Firebase) |
| Auto plant count from greenhouse | Not built; enter plant counts by hand. | Not available yet |

## Harvest

| Feature | What it does | Status |
|---|---|---|
| Harvest Calendar | Upcoming and past harvests by crop. | Available |
| Log Harvest | Weight, date, quality, crates, notes, linked to a greenhouse plan. | Partial: live save and reopen not fully tested |
| Harvest photos | Attach photos to a harvest. | Partial: cloud upload path is not allowed by current storage rules |
| Harvest details | View, edit and delete a harvest; record sales to buyers. | Partial |
| Harvest prediction | Estimates upcoming yield from past harvests. | Partial: simple estimate, not validated |
| Harvest reminders | Save and manage harvest reminders. | Partial |
| Export harvest report | PDF export. | Partial: not tested end to end |

## Finance and analytics

| Feature | What it does | Status |
|---|---|---|
| Analytics tab | Farm summary with income, costs, profit and charts. | Available |
| Income Tracker | Record sales and buyers; mark payments as paid; payment reminders. | Available |
| Cost Analysis | Record expenses by category. | Available |
| Period filters | View by month or period. | Available |
| Projected profit | Forecast from your farm plan. | Partial: an estimate only |
| PDF report | Export an analytics PDF. | Available |
| Import buyers from contacts | Import a `.vcf` contacts file. | Available |
| Cloud backup of finance data | Finance data is stored only on this device. | Not available yet |

## AI and advice

| Feature | What it does | Status |
|---|---|---|
| AI Bot (AI Crop Doctor) | Chat about crops, attach a plant photo, get advice in English, Sinhala or Tamil; saved conversations. | Needs configuration (Gemini API key) |
| Scan Disease | Take or pick a plant photo for AI disease analysis; history is kept per account on the device. | Needs configuration (Gemini API key) |
| Yield Prediction | Enter crop and farm details to get a predicted yield and tips. | Needs configuration (Firebase Cloud Function `predictYield`) |
| Market Prices | Sample crop prices and selling tips. | Partial: AI demo estimates, not live market data |

AI answers can be wrong. They are guidance only, not a confirmed diagnosis.

## Farm tools

| Feature | What it does | Status |
|---|---|---|
| Weather Advisor | Current weather, forecast and farming tips for your location. | Available (Open-Meteo, no key needed; needs location) |
| Knowledge Base | Farming articles for Sri Lankan growers, with categories and search. | Available |
| Field Mapping | Walk your field and add GPS points; the app works out the area and saves the field. | Needs configuration (Firebase); needs location |
| Farm Records | Add, edit and delete records for each greenhouse. | Needs configuration (Firebase) |

## Known limits

- Many saves need a signed-in account and a working Firebase setup.
- AI features need a Gemini API key in the app's `.env` file.
- Some screens still have English-only text.
- Finance data does not sync between devices.
- See `docs/GREENPLAN_FULL_FEATURE_AUDIT.md` for the full list of gaps.
