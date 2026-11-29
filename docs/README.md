# GreenPlan Documentation

Developer and user documentation for GreenPlan. Start with the project
[README](../README.md) for a summary.

- [Architecture](ARCHITECTURE.md): how the app is put together, folders, data and services
- [Setup](SETUP.md): prerequisites, environment keys, Firebase, running and building
- [Features](FEATURES.md): feature list with status
- [User guide](USER_GUIDE.md): how to use the app
- [API reference](API_REFERENCE.md): external APIs and internal services
- [Android release build](ANDROID_RELEASE_BUILD.md): building and signing the APK

The other files in this folder are dated reports and audits from development
phases.

## Conventions

- Commands assume you are in the repository root unless a page says otherwise.
- Pull requests target `dev`, and `dev` is merged into `main` for releases. See
  [CONTRIBUTING.md](../CONTRIBUTING.md).
- Environment keys are listed in `.env.example`. Never commit a real `.env`.

If something here is out of date, fix it in the same pull request as the code
change.
