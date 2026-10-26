# Dev/Staging branch audit

Audit performed against `origin` after a non-pruning fetch on 2026-10-26.

| Item | Evidence |
| --- | --- |
| Remote | `https://github.com/Shashin2002/GreenPlan_NSBM_MAD.git` |
| `origin/main` | `3d04f467944b65089ecd741345f0df1f8a12bb11` |
| `origin/dev` | `e4b1a2f83b51e65b3171136639e99a121396917f` |
| `origin/staging` | Does not exist |
| `origin/dev-chamoth` | `d3a1477` (its work is merged by `origin/main` commit `3d04f46`) |
| Local `main` | `28ea18c`, 58 commits behind `origin/main` |
| Checked-out branch during audit | `dev-chamoth`, locally one commit ahead of its remote |

## Branch inventory

Remote branches found: `main`, `dev`, `dev-chamoth`, `dev-sudeesha`,
`dev-yathu`, `feature/kavishka-weather-yield-mapping`,
`feature/madushi-scheduling`, `feature/member6-crop-health`,
`feature/member9-settings-knowledge`, `feature/sachintha-dashboard`,
`feature/shashin-foundation`, and `feature/sudeesha-crop-management`.

No remote `staging` branch was found. Existing local refs were `main` and
`dev-chamoth`; neither local ref is a substitute for the current remote audit.

## `dev` comparison and classification

`git merge-base origin/main origin/dev` is
`9d06a674f25eea019f741902d4f4e3f368aea071`. `origin/main...origin/dev` has
`30` commits unique to main and `6` unique to dev. `git cherry -v origin/main
origin/dev` identifies these five non-equivalent, unmerged commits:

| Commit | Valuable work |
| --- | --- |
| `96ff4b2` | Locale persistence across platforms |
| `ce9efab` | Localization resources and fallback delegates |
| `287c63c` | Shared application-settings state |
| `3d46880` | Application preferences screen |
| `53e5158` | Searchable knowledge library |

The sixth dev-only commit is merge commit `e4b1a2f` for PR #25. Its feature
commits above are also reachable from `origin/feature/member9-settings-knowledge`.
They are still not contained in `origin/main`; they must be retained as active
feature work or integrated by a reviewed PR. The change set contains 12 new
files and 2,859 inserted lines, including `lib/settings/`, `lib/l10n/`, and
`lib/features/knowledge_base/`. It is not redundant.

`origin/main` contains the Chamoth merge and other work not in `dev`; it also
differs in CI, Gradle, Firebase, documentation, screens, tests, and module
files. No direct remote-PR metadata was available locally, so open-PR
dependencies must be confirmed in GitHub before any remote branch mutation.

**Classification: CASE B — `dev` has valuable unique work.** It is not safe to
repurpose, reset, delete, or force-update `dev`. Explicit approval would still
be required for any history-changing operation, and that operation is not
recommended.

## Recommended safe strategy

1. Keep `origin/dev` as the integration branch and preserve its current tip
   `e4b1a2f`.
2. Review the knowledge/settings work into `dev` or promote it through the
   team's normal PR process; do not merge it automatically.
3. Create `staging` only through an approved PR from a selected, tested `dev`
   commit. Its initial commit must be agreed by the team.
4. Promote reviewed PRs as `feature branch -> dev -> staging -> main`.
5. The flavor infrastructure is on local branch
   `feature/dev-staging-environments`, based on `origin/main` `3d04f46`; open
   a reviewed PR to the team-approved target rather than pushing directly.

No branch history was rewritten, deleted, rebased, reset, or force-pushed.
