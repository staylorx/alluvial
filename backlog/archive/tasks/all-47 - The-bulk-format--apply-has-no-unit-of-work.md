---
id: ALL-47
title: The bulk `format --apply` has no unit of work
status: Done
assignee: []
created_date: '2026-11-08T18:51:00Z'
updated_date: '2026-12-18T20:42:13Z'
labels:
  - deviation
dependencies: []
ordinal: 47000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**The bulk `format --apply` rewrites N documents with no unit of work.**

§5.5 puts the transaction seam on the OPERATION — as a required constructor
dependency (a `UnitOfWork` function type) — and keeps the repository contract
plain. A store that cannot roll back is stated once at the composition root by
wiring `noOpUnitOfWork`, and a non-transactional store emulates by buffering and
committing whole (§5.6).

`alluvial format --apply` loops over every story in the store and calls
`SaveStory` one at a time
(`alluvial_cli/lib/src/commands/format_command.dart`), so a failure partway —
disk full, permissions — leaves the store HALF-formatted. The store is the
product, so that is the operation the seam is for.

A single `save()` is NOT the problem: it is a pure validator check followed by
one write, with no store read feeding the decision, so §5.5's race argument does
not apply to it.

Rewritten 2026-11-27 by reading the command. The original ticket read this as
"repository methods want an optional `IUnitOfWork? uow`" — that is wrong; the
contract is correct as it stands. Recorded in AGENTS.md item 6.

**Evidence found while fixing ALL-40 (2026-11-27)** — stronger than the ticket
assumed:

- Dry-run mode is not a dry run. `format` without `--apply` reports
  `would-write` for every story that merely **validates**, without ever
  comparing bytes (`format_command.dart:63-78`), so its output cannot tell you
  whether anything would actually change.
- `--apply` calls `SaveStory` on **all 36 stories unconditionally**
  (`format_command.dart:80`). Verified on a scratch copy of an unchanged store:
  it rewrote every file while changing not one byte. Every run rewrites the whole
  store even when the result is identical, so the half-write window is always
  36 files wide, not just the changed ones.
- The fix is therefore two parts: compare before writing, and make the batch
  all-or-nothing (buffer and commit whole, §5.6).

**Sequencing and value (2026-11-27)** — the two parts are NOT equal in value, so
this should not be taken as one lump:

- **Part 1, compare before writing: the real win.** Today `format` cannot answer
  any question, because it never compares. With a compare, dry-run answers "is
  the store canonical?", and that answer can become a GATE —
  `store-format: alluvial format --store stories` failing when the store is not
  canonical, joining analyze + test under `melos run gate`. The store is
  HAND-AUTHORED, since human-editable YAML is the point of the format, and nothing
  else stops a hand-edit from drifting into a second shape — which would leave the
  byte-identity parity gate comparing against a moving target.
- **Part 2, the all-or-nothing batch: insurance, and LOW severity here.** The
  store is git-tracked (36 files) and formatting is cosmetic (byte-identical on a
  canonical store), so a half-write costs one `git checkout` and the next run
  finishes the job. It earns its keep as the shop window for a bulk SEMANTIC write
  (a re-key, a migration, an import) where half-applied is genuinely bad, and by
  making "this store cannot roll back" a stated fact at the composition root
  instead of an accident of the code.
- Do both in one pass — the buffer is what makes the compare honest, because the
  intended output must be in hand before deciding to write, so splitting them
  means writing the same code twice. Part 1 alone is defensible if only the gate
  is wanted.
- Cost: about half a day with tests, no new dependencies, no user-visible change.
  It is infrastructure, not a feature.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 A dry run compares the intended bytes with the stored bytes, reporting canonical when nothing would change
- [x] #2 A drifted story makes the dry run report would-write and exit non-zero
- [x] #3 Both store adapters answer the two byte-level questions under one shared contract suite
- [x] #4 melos run gate includes a store-format check that fails on a drifted store
- [x] #5 A bulk format --apply is one unit of work: a failure partway leaves the store exactly as it was
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
PART 1 SHIPPED 2026-12-18 (commit fb15812). The compare is in, and it earned its keep on the first run: it found stories/the-tao-of-steve.yaml carrying a hand-added `score: null` that the canonical writer would not produce — the drift the card predicted, now fixed and gated.

What landed: `alluvial format` (dry run) puts the intended bytes in hand and compares them with the stored bytes, reporting `canonical` / `would-write` and exiting non-zero on drift; the two byte-level questions sit on StoryDatasource (`canonicalText`, `storedText`), the repository contract unchanged; a new shared datasource contract suite holds both adapters to it; and a `store-format` melos task joins analyze + test under `melos run gate`, verified to fail on an injected drift rather than pass vacuously.

What remains (part 2, this card's headline): a bulk `format --apply` is still a loop of single writes, so a failure partway leaves the store half-formatted. Per the card's own sequencing that is the low-severity half — the store is git-tracked and the write is cosmetic — but it is the unit of work the title names, so the card stays open until the seam is on the operation.

Note for whoever picks up part 2: the two parts were said to share the compare code. They now share MORE than that — the write path already goes through `canonicalText`, so a buffering unit of work has the intended bytes for every story before it writes the first one. The remaining work is the commit/rollback: the folder store writes each file by temp-and-rename, so all-or-nothing means capturing each file's prior text and restoring it if a later write fails (a `rawText` / `writeRaw` pair on StoryDatasource, plus the buffering UnitOfWork wired at the composition root).
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Both halves are done, and the seam is now named for what it was missing.

PART 1 — the compare. `alluvial format` (dry run) puts the intended bytes in hand and compares them with the stored bytes: `canonical` / `would-write`, non-zero exit on drift. The two byte-level questions live on StoryDatasource (`canonicalText`, `storedText`) with the repository contract left plain, a new shared contract suite holds both adapters to it, and a `store-format` melos task joins analyze + test under `melos run gate` — verified to FAIL on an injected drift, not pass vacuously. It found real drift on its first run: the-tao-of-steve.yaml carried a hand-added `score: null` the canonical writer would not produce. Dropped; a null score is already absent to the model and score_note carries the meaning.

PART 2 — the unit of work. A bulk `--apply` is no longer a loop of single saves. Writes are buffered with their intended bytes in hand and committed together through a `UnitOfWork`: a required constructor dependency on the OPERATION (§5.5), with the repository contract plain. The composition root is where the choice is stated — the folder store cannot roll back, so it is wired with `bufferingUnitOfWork`, which captures each key's previous text before touching it and puts it back if a write fails partway (§5.6). `noOpUnitOfWork` is the honest alternative for a store that cannot do better.

The tests assert the contrast rather than claim it: a batch whose SECOND write fails leaves all three files byte-for-byte as they were, a key that did not exist is absent again after a rollback, and the no-op unit does leave the half-write — which is exactly the state the buffered unit exists to prevent.

Gate: analyze clean, store 36/36 canonical, every suite passing.
<!-- SECTION:FINAL_SUMMARY:END -->
