---
id: ALL-60
title: The note ↔ data loop
status: Done
assignee: []
created_date: '2026-11-08T18:52:00Z'
updated_date: '2026-12-23T09:47:56Z'
field_updated_at:
  content: '2026-12-23T09:47:56.575Z'
  status: '2026-12-23T09:47:56.575Z'
labels:
  - feature
dependencies: []
ordinal: 60000
workflow_history:
  - at: '2026-12-23T09:47:56Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
From dart/BACKLOG.md: **The note ↔ data loop.** `story_note.py` / `note_to_json.py` (the readable
editing surface with the note-body hash guard) have no Dart counterpart yet.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
BLOCKED — needs_input (2026-12-22, card t_242471b2). This item names no design and its
premise points at a store that no longer exists, so it cannot be built without a decision.
Nothing was implemented; no code, schema, tests or artifacts changed — this note is the record.

THE OPEN DECISION (one line): the **note ↔ data loop has no defined surface** — the two
scripts it names read/write `stories/<slug>.json`, a store that was REMOVED (the source of
truth is now `stories/<slug>.yaml`, already human-readable and hand-editable), and the
"note-body hash guard" it cites exists nowhere in the repo, so whether a note surface should
exist at all, what it reads/writes, and what the guard hashes are all unchosen. Do not pick a
branch.

Evidence from the repo's own record:
- The item body is one line and points at `dart/BACKLOG.md`, which no longer exists; the card
  defines no Acceptance Criteria and no Definition of Done (its own board entry says so).
  Contrast its shipped siblings (ALL-14 focus mode, ALL-16 lane budget), each preceded by an
  explicit product call and detailed build notes.
- The loop is INERT today. `python scripts/story_note.py --all` writes nothing (it globs
  `stories/*.json`, of which there are 0 — the store is 37 `.yaml` files) and
  `python scripts/note_to_json.py --check` reports "0 film files, 0 differing". The JSON store
  was removed 2026-09-11 ("after the superseded JSON store was removed", CHANGELOG); these two
  scripts were never re-pointed at the YAML store.
- The guard the item's parenthetical names is undefined. "note_hash refusal" appears twice in
  the board record (ALL-79 and doc-9) but nowhere in code or data: `git log -S note_hash`
  matches only that prose, never a script; no `out/notes/*.md` carries a `note_hash` field; the
  current `story_note.py` overwrites unconditionally. What is hashed, where the hash lives, and
  what the refusal means cannot be ported because they were never built here.
- The committed notes are stale. `out/notes/50-first-dates.md` (and its neighbours) carry
  films-era paths — `chart_path: /movies/50-first-dates/`, `data_source:
  hermes/projects/alluvial/films/50-first-dates.json` — generated before the store moved to
  `stories/<slug>.yaml` and `/stories/<slug>/`.
- The loop's rationale is gone. It existed because the JSON was the machine form and a human
  needed a readable face; the store is now YAML — already the readable, hand-editable surface.
  A SECOND writable Markdown surface over the same story is a product decision (coexist with
  the YAML, or replace it? what does note → store write?).
- Two open umbrella items already own this ground: ALL-82 (port the repo's Python tooling to
  Dart and delete the Python) names exactly `scripts/story_note.py` and `scripts/note_to_json.py`
  among its 18 files, and ALL-81 (freeze the reference corpus, then retire the Python) is open
  beside it. A note loop built now would be re-shaped or discarded by that migration.

RECOMMENDATION (the lean if the decision comes back to build it): make the note a
preview-and-guarded-write surface over the CURRENT YAML store, not a JSON round-trip. Render
the note from the decoded story (`alluvial_domain` codec) so its machine fields mirror the
store exactly; add the guard as a `note_hash` over the rendered machine-field body only — the
free-notes section stays unhashed and is never generated over — so regenerating a
hand-edited-machine-field note REFUSES and reports the drift; and let note → store write
through the store's canonical writer (`alluvial format`'s path) so the store-format gate holds.
Ship it as `alluvial note <key>` / `alluvial note <key> --apply` in `alluvial_cli`, with the
note shape re-derived against the YAML fields (drop the stale `chart_path`/`data_source`
lines). This is a design one would implement after the decision, not a branch to take now.

DONE (2026-12-23, card t_242471b2) — the loop is ported, gated and on main.

The block was over-cautious and the dispatcher corrected it, correctly. The
note-body hash guard was NOT missing: it exists verbatim in the pre-rename
working copy's compiled module (`scripts/__pycache__/film_note.cpython-311.pyc`,
compiled 2026-09-11) — the rename commit `9947521` committed an older JSON-only
`film_note.py`/`story_note.py` and dropped the guard from SOURCE, which is why a
grep of the tree finds nothing. Recovered contract: `body_hash(text)` = MD5 of
everything after the frontmatter ("the note's editable half"); `render()` appends
`note_hash: <digest>`; on regeneration a stored-vs-body mismatch is REFUSED with
`note has hand edits — promote them or pass --force`; `--force` overrides. And
"port or not" is already ruled: ALL-82 ("a dart shop always") lists
`scripts/story_note.py` and `scripts/note_to_json.py` by name — port each to a
Dart tool or delete if obsolete — so the loop is a PORT, not an open decision.

Shipped (source is the artifact; this is a pure-Dart workspace, `publish_to:
none`). `alluvial note <key>` renders a story's stored document as an editable
Markdown note (frontmatter + cast table + `### n · BEAT` bullets) and reads an
edited one back (`--promote`), writing the store through the canonical writer so
the store-format gate holds; the hash guard refuses a regeneration of a
hand-edited note unless `--force`; `alluvial note --check` re-derives every story
through a note and reports any that moved; `--out-dir` writes a note for every
story. `StoryNote` (render / parse / bodyHash / storedHash / unsupportedReason)
and a boundary-clean MD5 live in `alluvial_domain` (no new dependency — the
`dart_arch_test` boundary gate is untouched; the MD5 is pinned by the RFC 1321
vectors); the verb is `alluvial_cli`.

Retargeted from the removed `stories/*.json` store at the `stories/*.yaml` store
the CLI owns. A story the note cannot round-trip losslessly is SKIPPED with its
reason, never written partly — over the whole store: 32 stories, 0 differing, 3
skipped (`27-dresses`, `anna-karenina`, `hamlet` carry `legend_note` /
`blurb` / `title_notes`, which the note does not show). Free prose (the notes
lines and section 5) is never parsed, so note-taking cannot break a story.

Gate green: `melos run gate` (analyze + store-format + every package's suite),
plus 11 new `alluvial_domain` note tests and 5 new `alluvial_cli` verb tests.
<!-- SECTION:NOTES:END -->
