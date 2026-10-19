# Source handover

1. Read ../COMMIT_PLAN.md. Confirm the nine identities and proposed allocation.
2. Run `python tools/prepare_handover.py` from the project root. It verifies every publishable path has one owner and rejects ignored files.
3. Send each person only their matching ZIP from `handover/packages/`. Do not send this entire local folder or the hidden Git-history backup. ZIPs contain owned source only and no personal Git author settings.
4. Each person clones the destination repository after main/dev have been seeded, uses their own name/email, and creates the assigned feature branch.
5. Extract the ZIP outside the clone. Copy the exact files for one checklist commit, stage only those paths, inspect and commit. Repeat; push your own branch and open a PR to dev with a different reviewer.
6. Shashin's commits 1–5 are foundation; commit 6 (main.dart and dependency registration) waits until every feature branch has merged. If the seed already contains identical docs, do not manufacture an empty duplicate commit.
7. Source import has known forward imports/cycles; the full application only becomes a release candidate after final integration and validation. Packages are not standalone applications.

`ownership.json` is the authoritative file manifest. No file is assigned to multiple members. Members must review code and preserve the upstream license; the allocation is maintenance responsibility, not a rewritten claim of original authorship.

Local Git commits do not change the ZIP contents. Re-run the generator after any source or documentation change. Adding/removing files requires updating the manifest first; the validator will flag missing ownership. Archives are excluded by .gitignore and must not be committed.
