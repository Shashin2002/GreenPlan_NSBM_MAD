# Fertilizer schedule contract proposal — awaiting agreement

No schedule cloud writes, rules changes or production routes have been implemented against this proposal. Existing recipe/calculator/checklist behavior remains unchanged.

## Existing architecture

- `CropPlantingScreen` saves real plans as embedded maps in `Farmers/{uid}.crops`, with generated string `id`, name, ISO createdAt and weekly task/stage/date-range data. Optional field references are already supported; greenhouse records are not required or invented.
- `HomeDashboardRepository` and `FarmerRepositoryImpl` use this same uppercase `Farmers` document. Weekly tasks are strings with completion indices, not typed fertilizer entries with product, quantities or individual scheduled instants.
- Home has a disabled Fertilizer Schedule action. Designer's existing `AgriculturePage` leads to crop selection, the planting guide and saving a real plan. `CropDetailPage` receives the saved crop ID.
- Existing rules allow owner access to the parent farmer document, but do not grant subcollection access. Recipe rules remain undeployed; previous deployed-rules comparison returned HTTP 403. This proposal does not assume deployed access.

## Proposed extension, not a replacement calendar

Path: `Farmers/{uid}/fertilizer_entries/{entryId}`. These structured, manually entered feeding events extend the existing plan; they do not replace weekly crop tasks or modify their completion.

| Field | Type / constraints |
| --- | --- |
| cropId | Nonempty string; immutable existing parent crops item ID |
| cropIndex | Nonnegative integer; validated location hint in parent crops array |
| product | Existing FertilizerProduct enum name |
| scheduledAt | Firestore timestamp representing a UTC instant |
| utcOffsetMinutes | Integer -840 through 840, captured from device at selection |
| plantCount | Positive integer |
| waterPerPlantMl | Positive finite number |
| concentrationGramsPerLitre | Finite number 0.5 through 4; existing calculator range |
| tankCapacityLitres | Positive finite number |
| status | scheduled, completed, cancelled |
| notes | String, at most 2000 characters; empty allowed |
| createdAt, updatedAt | Server timestamps; createdAt immutable |
| completedAt | Null unless completed, then server timestamp |

Use generated entry IDs and require exactly these fields. Recompute results with FertilizerMixCalculation, never persist calculated quantities or recommendations.

Create only scheduled entries. Permit edits only while scheduled, keeping cropId and createdAt immutable. Permit scheduled → completed or scheduled → cancelled only. Terminal entries remain readable and cannot be edited, reopened or deleted. Completion requires a dedicated confirmation; calculator/checklist/recipe actions have no schedule effects. Completed entries do not deduct inventory or mutate weekly task progress.

## Ownership and reference validation

Bind the repository to the UID captured on entry and invalidate view state on account changes. All reads and writes remain under that UID. Re-read the parent crop list before writes and resolve cropId to the current index. Rules check authenticated UID ownership, parent existence, index bounds and `parent.crops[cropIndex].id == cropId`; never trust a passed crop label or array index alone. If the crop is deleted or reordered concurrently, reject the write and ask for refresh. Existing historical entries remain readable if a referenced crop is later removed, with an unavailable-crop label; mutations require a valid reference. Do not alter parent document rules or unrelated recipe rules.

Parent crops is currently an embedded array, so this ownership check uses an index hint rather than inventing a separate crops collection. Validate it in emulator fixtures before relying on it.

## Dates, queries and offline behavior

The form selects device-local date and time, converts to UTC for storage, and captures the selected date's local offset. Display in the current device timezone, clearly labelled, with the captured offset available for context. This is a single instant, not a recurring timezone-aware programme. DST ambiguity needs an explicit instant/offset confirmation before save. Do not silently assign Asia/Colombo to all users.

Upcoming means scheduledAt >= now and status scheduled; overdue means scheduledAt < now and status scheduled. Completed/cancelled labels take precedence. If a week filter is used, Monday local midnight inclusive to next Monday local midnight exclusive; construct calendar boundaries instead of adding 168 hours. Only show stages present in existing plan date ranges; otherwise show no stage.

Read only the owner's entry collection and sort/filter locally initially, with no composite index or collection-group query. Revisit pagination/indexes explicitly if collection size warrants it. Use Firestore metadata to distinguish cached/pending state and await write acknowledgement before claiming a cloud save. No second local cache or sync queue. For reference-safe mutations, prefer transactions: offline transactions fail honestly rather than claiming a queued reference check succeeded. Do not imply restart persistence is tested until isolated integration fixtures pass.

## Account deletion implications

The current privacy deletion flow deletes lowercase `farmers/{uid}` and `user_data/{uid}` and Auth, but misses uppercase `Farmers`, recipes and nested documents. Deleting a parent Firestore document does not delete subcollections. Before production erasure can be claimed, a separately reviewed cleanup must remove fertilizer_entries and recipes plus uppercase farmer data. No changes to authentication/deletion infrastructure are authorized implicitly by this proposal.

## Work and verification pending agreement

Independent domain work adds quantity reuse, status transitions and local-week/date-boundary tests. After contract agreement: implement the UID-bound adapter, owner rules and isolated emulator tests; existing Home/crop routes; responsive selector/list/form/detail UI; calculator handoff; lifecycle guards; focused/full Flutter tests; production Edge review. No notification toggles or automatic dose values.

No commit, push, deployment or live data mutation is part of this task.

## Initial independent verification

- Five new domain tests passed, covering calculator quantities, validation, overdue boundaries, terminal transitions and local calendar weeks.
- Full Flutter suite: 207 tests passed after the new files were formatted and analyzer fixes applied.
- Analysis of both new Dart files: no issues found.
- No schedule UI, emulator persistence, unauthorized-access or live Firebase checks have been performed yet. The existing Edge review does not verify a schedule implementation.
