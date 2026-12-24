---
id: ALL-79
title: out/notes/*.md do not yet carry the rubric row
status: Done
assignee: []
created_date: '2026-11-08T18:53:00Z'
updated_date: '2026-12-24T18:32:48Z'
field_updated_at:
  content: '2026-12-24T18:32:47.244Z'
  status: '2026-12-24T18:32:48.033Z'
labels:
  - site
dependencies: []
ordinal: 22900
workflow_history:
  - at: '2026-12-24T18:32:48Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
From root BACKLOG.md, "Stories, not films — the `expression` field, and Hamlet": "Still open, in order: (5)".

`out/notes/*.md` don't yet carry the `rubric` row (regenerating them trips the note_hash refusal by design — not worth churning 30 files for a cosmetic line).
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
DONE — the committed notes now carry the `rubric` row, and they are the ones the loop writes.

What was actually stale: `out/notes/*.md` were films-era Python output — no
`rubric:` row, `chart_path: /movies/<slug>/`, `data_source:` pointing at the
removed `stories/*.json` store, and no `note_hash`, so the ALL-60 guard
refused them ("carries no note_hash — pass --force to regenerate it"). The
Dart writer has emitted `rubric: <id>` since ALL-60; the notes were simply
never regenerated.

Shipped:
- 29 notes regenerated from the store with `alluvial note --out-dir out/notes
  --force` (the guard's documented override for a pre-guard note). Each now
  carries `rubric: romcom-27` beside `rubric_score:`, `chart_path:
  /stories/<slug>/`, `from stories/<slug>.yaml`, and `note_hash` over its
  editable half.
- `out/notes/27-dresses.md` REMOVED, not patched. The story's eleven beats carry
  a hand-tuned `groups` layout, so the note loop refuses it by design (ALL-60:
  edit the store directly); the committed file was also wrong (every beat's
  `on screen` was empty because it predated `groups`), and no generator in the
  repo can reproduce it. `out/notes/` is now exactly what the loop emits:
  29 files, every one carrying the rubric row.
- Drift guard: an `alluvial_cli` test regenerates every note into a scratch dir
  and byte-compares it with `out/notes/`, so a stale note fails the gate instead
  of sitting there.

Left alone: `out/notes` still holds no note for `anna-karenina` or `hamlet`
(ungraded — no rubric row to carry — and both are refused by the loop for
`blurb`/`title_notes`); adding a note surface for those is not this item.

Gate green: `dart run melos run gate` (analyze, store-format, every package's
suite incl. the new notes-drift test) and `dart format --output=none
--set-exit-if-changed .`.
<!-- SECTION:NOTES:END -->
