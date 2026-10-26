# PR #26 CI Validation Review

Date: 2026-10-24
Branch reviewed: `dev-chamoth`
Commit reviewed: `d3a1477990a46bd2aee7d7ebb87001d66a20c303`
Workflow: `.github/workflows/ci.yml` (`GreenPlan validation`)

## Original failure

The supplied PR #26 `Analyze (pull_request)` log ended with exit code 1 after
repository-wide warnings and informational diagnostics. It did not show an
analyzer error. The workflow currently runs:

```yaml
run: flutter analyze --no-pub
```

Flutter 3.47.0 treats warnings and infos as fatal by default. The workflow
comment says infos are non-blocking during stabilization, but the command does
not implement that policy. Because `test` has `needs: analyze` and `build-web`
has `needs: test`, a failed Analyze job skips both later jobs.

## Environment and analyzer reproduction

CI pins `FLUTTER_VERSION: '3.47.0'`. Local reproduction used Flutter 3.47.0
with Dart 3.13.0. `flutter analyze -h` confirms that both `--no-fatal-infos`
and `--no-fatal-warnings` are supported by that version.

Full diagnostic output was retained in temporary local logs while counting
severities. The reproduced counts were:

| Severity | Count |
| --- | ---: |
| Errors | 0 |
| Warnings | 98 |
| Informational diagnostics | 924 |
| Total | 1,022 |

| Command | Exit status | Result |
| --- | ---: | --- |
| `flutter pub get` | 0 | Passed. |
| `flutter analyze --no-pub` | 1 | Failed because warnings and infos are fatal by default; zero errors were reported. |
| `flutter analyze --no-pub --no-fatal-infos --no-fatal-warnings` | 0 | Confirms that no analyzer errors are present while preserving all diagnostics. |
| `flutter test --no-pub` | 0 | Passed: 101 tests. |
| `flutter test --no-pub --coverage` | 0 | Passed: 101 tests; created `coverage/lcov.info` (89,535 bytes). |

## Policy finding

The repository already documents `flutter analyze --no-fatal-infos` in
`README.md`; the workflow comment also explicitly says existing infos are
non-blocking. The same workflow comment says warnings still fail CI. The
stabilization report records that warnings and infos were deliberately deferred
to a later quality pass, but it does not authorize a non-fatal-warning CI gate.

Therefore, the established policy supports changing the workflow to:

```yaml
run: flutter analyze --no-pub --no-fatal-infos
```

but that change alone remains correctly blocking because the current baseline
has 98 warnings. Changing it further to the following command would make CI
block on errors only while still printing every warning and info:

```yaml
run: flutter analyze --no-pub --no-fatal-infos --no-fatal-warnings
```

That latter policy relaxation requires explicit team approval. It must not be
committed merely to turn the PR green. No analyzer rules were disabled, no
source module was excluded, and `|| true`/`continue-on-error` were not used.

## Job behavior and proposed dependency correction

Current dependencies are serial:

```text
Analyze -> Test -> Build web
```

This is why Test and Build web were skipped after Analyze failed. A minimal,
independent-check configuration removes `needs: analyze` from `test` and
`needs: test` from `build-web`, leaving every command itself fatal. That lets
all three jobs report genuine results in parallel; it does not hide failed
tests, failed builds, or analyzer errors.

This dependency improvement is proposed, not applied in this review, because
the PR's primary analyzer policy change remains awaiting team approval. If
approved, apply it together with the approved analyzer policy so the next run
shows all meaningful checks.

## Web build

The workflow command is `flutter build web --release --no-pub`. One bounded
local attempt reached `Compiling lib\\main.dart for the Web...` but did not
complete or produce a newly verified build artifact. Web build success is not
claimed. The workflow should retain the build and artifact-upload steps.

## PR status and risks

The local branch matched `origin/dev-chamoth` at the reviewed commit. PR #26
was not merged, no force push was made, and generated plugin registrant
line-ending noise was excluded. GitHub PR status could not be queried from this
environment because the GitHub CLI is unavailable and the browser fetch was not
available; the supplied failure log remains the source for the reported
Analyze failure and skipped checks.

Remaining risks are the 98 warnings, 924 informational diagnostics, and the
unverified release Web build. The correct merge-readiness assessment is
**BLOCKED PENDING TEAM CI-POLICY APPROVAL**: approve either a temporary
errors-only analyzer gate with a cleanup deadline, or preserve the current
warning gate and assign/remediate the warning backlog. After that decision, run
a new PR workflow and require its actual Test and Build web outcomes before
merge.
