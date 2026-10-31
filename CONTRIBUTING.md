# Contributing to GreenPlan

## Ownership and branches

Read COMMIT_PLAN.md and handover/ownership.json before copying source. `main` is the release branch; `dev` is integration. Work on `feature/<member-short-name>-<module>`, using your assigned branch. Changes outside your ownership require the owner's involvement. Only Shashin edits shared dependencies, rules/contracts and root wiring. Do not copy the whole old repository into a branch.

Start after the main/dev documentation seed exists:

```powershell
git clone https://github.com/Shashin2002/GreenPlan_NSBM_MAD.git
cd GreenPlan_NSBM_MAD
git config user.name "YOUR OWN NAME"
git config user.email "YOUR OWN VERIFIED EMAIL"
git checkout dev
git pull --ff-only origin dev
git checkout -b feature/YOUR-SHORT-NAME-YOUR-MODULE
```

Each member commits only their own assigned import from their own machine/account. Use real current timestamps. Do not change another person's author details, backdate commits, or claim imported work as newly authored implementation. Retain original license notices and acknowledge the source in PRs and commit bodies.

## Commit style

Use small logical commits following `type: short description`, optionally `type(scope): description`. Types: feat, fix, refactor, style, docs, test, chore. Example: `feat: add farm profile domain model`. A test commit contains real tests; do not invent tests or arbitrary file edits for contribution counts. Each planned commit lists exact paths in COMMIT_PLAN.md. Stage those paths explicitly and inspect the staged diff. Never use blanket staging for a handover.

## Pull requests and reviews

Push your feature branch and open a PR with base `dev`. Describe the concrete behavior, imported source, files owned, validation run, and known limitations. At least one other member must approve every PR; no self-approval. Follow the reviewer rotation in COMMIT_PLAN.md. Preserve small commits with a merge commit if the team wants the publication history visible. No direct push or force-push to main/dev.

Before updating a PR, commit your work, then `git fetch origin` and `git merge origin/dev`. Resolve conflicts with the file owner, stage only resolved paths, and commit. Use `git merge --abort` to cancel unresolved integration. Request shared-file edits through Shashin rather than overwriting those files from a package.

The existing code has cross-feature import cycles. Dev has a documented source-import window and is not releasable until all features and startup wiring are integrated. Name unresolved imports honestly in intermediate PRs. If every merge must build, perform the route/callback preparation refactor before the import campaign; do not bypass branch protection. Update the existing CI's branch triggers, SDK and Firebase build configuration before requiring it.

After full integration, run dependency resolution, analyzer, existing tests, web build, and Android debug build with the required SDK. Record actual results. Smoke-test the configured Firebase auth/data, offline sync, weather, scheduling, diagnosis, records and privacy workflows. The dev -> main release PR needs a non-author review and successful complete validation.

## Secrets and handover

Never commit .env values, service-account JSON, private signing keys, build artifacts, history backups or handover ZIPs. Blank .env.example and pubspec.lock are intentional source files. Firebase client config is ignored pending team project approval; regenerate it locally with FlutterFire. The inherited firebase.json still needs team review. Do not use `git add -f` to bypass ignore rules.

Run `python tools/prepare_handover.py` to validate exclusive ownership and build the nine local source ZIPs. Extract your ZIP outside your clone, copy one checklist group at a time, and review before committing. Report new files to Shashin so the manifest remains complete. Do not publish local history backups; they include separately stashed work and may contain old credentials.

See LICENSE for the original MIT notice; preserve acknowledgement of Liben Adugna and the immediate source repository.
