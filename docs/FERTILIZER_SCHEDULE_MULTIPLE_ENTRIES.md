# Same-plan multiple feeding investigation

Branch: `dev-sudeesha`. Existing uncommitted creation diagnostics and UI/filter
changes are preserved. No live records were created, edited or deleted; no commit,
push, branch integration or rules deployment was performed.

## Persistence reproduction

The two-entry persistence reproduction **passed on the current uncommitted
production code** before the display correction for this request:

1. Save a valid plan through the real `GreenhousePlanRepository` into isolated fake
   Firestore, with one owned active crop.
2. Open Schedule and Add feeding, choose day 10 in the date picker, fill valid
   quantities and confirm the save through the real schedule adapter.
3. Use Add feeding again for the same crop, choose day 11 and save.
4. Create a fresh schedule repository, reopen the page and Refresh.
5. Verify two distinct entry IDs, the same crop ID/source, both original dates,
   and both individually keyed cards in the reloaded UI.
6. Edit and complete the first, cancel the second, then delete the first. Verify
   the other record's identity/date/notes/status are unaffected by each operation
   and the original Designer plan remains unchanged.

Production `newId()` uses `_entries.doc().id`; each new form calls it once, while
an edit keeps its existing entry ID. Save targets `_entries.doc(entry.id)` and
creation rejects an already-existing ID. The link to the common plan/crop is the
separate cropId/cropSource pair; it is not the document ID. Listings are keyed by
entry ID, not crop ID. Local rules impose no one-entry-per-crop constraint.

No production ID, schema or rule change is required: the adapter already creates
separate records. The existing uncommitted post-save filter reset is preserved.

## Confirmed display cause and correction

The user clarified that the second Save succeeds but only one entry is shown.
At a 1000×800 viewport, a new visibility assertion reproduced the display gap:
the list returns to the top and orders by earliest scheduled date, putting the
later second feeding below the first card. There was no result count to make the
retained second record obvious. This is a reproducible UI visibility defect,
not an overwrite or a one-entry-per-plan persistence restriction.

The page now displays the filtered/total feeding count and temporarily puts the
acknowledged entry first, labelled **Just saved**. Other entries remain intact.
Refresh or a deliberate crop/status filter change clears the temporary priority
and restores scheduled-time ordering. No record or ID is changed to implement
this view behavior. The regression now checks the new entry's heading is visible
immediately after the later second save, the list reports **2 feedings**, and
refresh retains both entries/dates and clears the temporary label.

Local evidence: `.dart_tool/schedule-two-visibility-before.log` records the
offscreen-card assertion failure; `.dart_tool/schedule-two-visibility-fixed.log`
records the passing regression checking the saved heading, count and reload.

## Confirmed test defect corrected

The previous widget-test fake always returned `new-entry` and replaced its entire
list with `[entry]` on each save. It could not faithfully test multiple entries.
It now issues a distinct ID for each new form and updates only the selected entry,
retaining others. This was a test-double defect, **not evidence of the live app's
root cause**. The new integration test deliberately uses the real adapter instead.

## Verification

- `fertilizer_schedule_multiple_entries_test.dart`: complete two-form reproduction
  passed, including list reload and mutation isolation.
- Final full Flutter suite after the visibility fix: **300 passed**
  (`.dart_tool/schedule-multiple-visibility-full.log`).
- Isolated rules/emulator suite: **21 passed, 0 failed**
  (`.dart_tool/schedule-multiple-rules.log`). New test uses independent generated
  Firestore IDs for two entries on the same plan, two UTC dates, a fresh client
  server query, and per-entry edit/complete/cancel/delete assertions.
- Changed Dart files formatted. Final focused analysis: **No issues found**
  (`.dart_tool/schedule-multiple-visibility-analysis.log`).
- The known emulator shutdown stall required stopping its identified demo Java
  process after the complete passing summary; this is not a clean automatic
  runner shutdown. No production Firebase mutation was used for verification.

The user's reported outcome now matches the reproduced display behavior. Actual
live database contents and post-fix browser acceptance were not inspected or
mutated automatically; those remain distinct from fixture/emulator evidence.
Rules and existing saved data remain unchanged.
