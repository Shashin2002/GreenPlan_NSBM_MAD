# Changelog

All notable changes to **GreenPlan** are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed
- Rewrote the project documentation (README, architecture, setup, features,
  user guide and API reference) to match the current app.

## [1.0.0] - 2026-11-26

First GreenPlan release (`version: 1.0.0+3` in `pubspec.yaml`).

### Added
- **Accounts:** email sign-up and login, phone number verification by OTP, password
  recovery, personal and farm profiles, and profile photos.
- **Dashboard:** home dashboard with crop summaries, tasks and expected events.
- **Greenhouse:** greenhouse designer with setup flow, saved plans, cost
  estimates and bill of materials, plus field mapping.
- **Crops:** crop library, crop recommendations and farming calendar.
- **Fertilizer:** recipes, multi-entry schedules, growth stages, inventory
  with barcode scanning and purchase history, mix calculator, mixing
  checklist and timer.
- **Harvest:** harvest records with photos, calendar sync, reports and yield
  prediction.
- **AI advice:** AI crop doctor and disease detection powered by Google
  Gemini, plus a greenhouse advisor.
- **Weather:** weather advisor powered by Open-Meteo.
- **Business:** finance tracking with PDF export, market prices and farm
  records.
- **Knowledge base** with farming articles.
- **Settings:** language, AI reply language, measurement units, password
  change and privacy controls.
- **Languages:** English, Sinhala and Tamil.
- **Environments:** production, dev and staging builds with separate Android
  flavors.
- **Backend:** Firestore security rules with emulator tests, a Cloud Function
  for yield prediction, and a Cloudflare Worker for profile photo uploads.
- **Branding:** GreenPlan app icon and onboarding artwork.
