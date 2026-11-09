# Schedule creation investigation — 2026-11-05

Branch: `dev-sudeesha`. Existing commits were preserved. No commit, push, pull,
merge, reset, Firebase deployment, project change or automatic live-record
creation/deletion was performed. The initial worktree was clean.

## Evidence and scope of the fix

The production diagnostic app is running at **http://127.0.0.1:7362** using
`lib/main.dart`. Login was left to the user. The captured production schedule log
reported `form validation failed` before any repository transaction log appeared.
This identifies the first observed failing step for that attempt, but the old
generic log did not identify which field was invalid. No actual production
Firestore rejection code or live successful save has been captured. Do not infer
deployed permission state from local tests or from a crop option being available.

Confirmed client defects corrected:

1. Form validation errors could be above the visible Save area with no scroll to
   the invalid field. The form now keeps inline errors, scrolls to the first invalid
   field and supplies a live validation summary. Development logs identify only
   fixed field names, never their values.
2. Every exception from submission was flattened to the same connection message.
   The form now shows the actual Firebase code, distinguishes permissions/auth
   failures, and retains input on failure. Timeout messages explicitly state that
   the request may still complete and advise refreshing before retrying. No extra
   timeout was layered over the SDK transaction or used to imply cancellation.
3. An acknowledged create could remain hidden under a previous crop or Completed/
   Cancelled filter. The form now returns the saved entry only after repository
   acknowledgement. The list selects that entry's crop, switches to All statuses,
   refreshes, and explains the view change in the success message. No message is
   shown before acknowledgement or after an account change.

These changes fix the proven client defects. They do **not** establish the exact
server-side cause of the user's reported live failure; that remains dependent on
the actual error from a manual submission.

## Traced path

- Home captures the signed-in UID for its Schedule repository; the production
  Designer reader supplies cloud-saved active crops. Form selection keeps the
  original crop ID/source, not the display label or a stale array position.
- Cancelling either date or time selection leaves a new feeding without a chosen
  date. An explicit selection is required; local time is converted to UTC and its
  offset captured. Notes-only editing retains the original offset.
- Controllers, numeric parsing and calculator validation are unchanged. Invalid
  inputs fail inline before the confirmation or repository call. Save guards cover
  both confirmation and the pending request; the generated entry ID stays stable
  on retry. Inputs remain present after a failed save.
- The repository rereads `Farmers/{captured uid}`, reads the target entry, validates
  the current crop/source and recomputes the original array index, then writes only
  `Farmers/{uid}/fertilizer_entries/{entryId}`. Existing ownership, schema, status,
  timestamps and calculator inputs remain unchanged.
- Safe debug stages are `parent-read`, `entry-read`, `crop-reference-validation`
  and `write-and-server-acknowledgement`, followed by acknowledgement or a code/
  exception type. No UID, ID, label, notes, quantities, credentials, raw payload or
  raw server message is logged. No authentication or calculator logic changed.

## Verification

- Full Flutter suite: **299 passed** (`.dart_tool/schedule-create-full.log`).
- Final focused Schedule/Designer/Home regression suite: **73 passed**
  (`.dart_tool/schedule-create-focused-final.log`). The earlier targeted
  creation/Designer flow run also passed all 24 tests.
- Isolated emulator: **20 passed, 0 failed** (`.dart_tool/schedule-create-rules-final.log`).
  The new scenario uses the Designer payload in an actual SDK transaction, reads
  its nonexistent target, awaits completion, reads it back from the server and
  confirms local listing. It also verifies the actual `permission-denied` code
  for a cross-owner transaction. This does not verify deployed/live permissions.
- The initial cross-owner test used a reference from the wrong fixture instance;
  that test defect was corrected and the entire emulator suite passed. The known
  Windows emulator shutdown stall required stopping its identified demo Java
  process after the test summary; it is not reported as a clean automatic shutdown.
- Dart files formatted; final focused analysis: **No issues found**
  (`.dart_tool/schedule-create-analysis-clean.log`). Repository-wide baseline from
  the previous delivery was 360 unrelated findings; it was not rerun or cleaned
  up in this focused investigation.

Regression coverage includes a different selected Designer crop, date/time picker
cancellation, required fields, invalid plant count, exact UTC storage, pending
acknowledgement/duplicate prevention, explicit permission denial without leaking
raw details, retained values/retry, status-filter reset and successful list refresh.
Existing Designer-to-Schedule integration and legacy repository tests still run.

Browser inspection used the one identified local Edge debugging session in a
read-only manner: known validation text/accessibility flags only. Accessibility
was enabled; no form values or credentials were output and no Save was automated.
Hot reload completed without a captured runtime error. This is not authenticated
visual acceptance or proof of a live cloud save.

## Remaining evidence and maintainer review

Follow-up guidance after the user could not capture an error:

The user subsequently reported that Save produces no visible change. Inspection
found that the previous diagnostic server and debug-browser connection had
stopped, so it could not provide current callback evidence. The production
diagnostic app was restarted at the same URL. A safe `Save tapped` event now logs
before all validation/duplicate guards, distinguishing an unreceived click from
an early callback return. Analysis of that addition is clean.

The user is currently unavailable to log in and leave the form open. Actual
Save-button inspection and live creation therefore remain blocked on that access;
no new live failure cause or successful save is claimed. Resume from the open
form and inspect enabled state/callback events without requesting credentials or
automatically creating a record. Do not assume an earlier diagnostic process is
still running; confirm its availability first.

- The visible sequence is date **OK**, time **OK**, **Save feeding**, then
  **Confirm date and save**. Cancelling either picker does not select a date/time.
- Field errors appear inline and now scroll into view. Submission failures appear
  below Notes and above the save controls, with entered values retained.
- In Edge, **F12 → Console**, filter `FertilizerSchedule`, then attempt Save once.
  The safe log now covers opening the form, date/time picker cancellation or
  selection, confirmation opening/cancellation, validation field names and the
  repository request/acknowledgement/error stages. Only the last matching line(s)
  or which visible step stops are needed; no credentials or field values.
- Do not mark creation verified based on these diagnostics. The follow-up has
  still not supplied an actual live rejection code or acknowledged live save.

The user was asked to log in normally at the diagnostic URL and provide only the
error text/code after manually confirming Save. No credentials or private crop
data are needed. If a failure occurs, the UI code and corresponding safe stage
identify whether it is validation, a parent/target read, reference validation or
the final transaction/acknowledgement.

If the actual code is `permission-denied`, an authorized project maintainer must
review the **deployed** rules for the configured production Firebase project:
owner reads of the parent and even a nonexistent target entry; the fertilizer
entry create grant and exact required/allowed fields (including cropSource);
greenhousePlans owner/index/active-crop reference matching; and Auth/App Check
enforcement where applicable. Compare with local `firestore.rules`, which accepts
the isolated valid payload. Review/deploy the intended rules only through a
separately authorized process; do not weaken checks or switch projects.

Other codes (for example unauthenticated, unavailable or timeout) require their
corresponding auth/network/result-reconciliation checks. Deployed permissions,
normal login, and the final live create/list acknowledgement remain unverified
until that manual attempt supplies the missing evidence.
