---
id: ALL-81
title: >-
  Freeze the reference corpus as committed goldens, then retire the Python
  pipeline
status: Done
assignee: []
created_date: '2026-12-18T17:38:45Z'
updated_date: '2026-12-24T22:25:41Z'
field_updated_at:
  content: '2026-12-24T22:25:39.050Z'
  status: '2026-12-24T22:25:41.563Z'
labels:
  - refactor
dependencies: []
ordinal: 80000
workflow_history:
  - at: '2026-12-24T22:25:39Z'
    checked: {ac: [1, 2, 3, 4, 5]}
  - at: '2026-12-24T22:25:41Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Freeze the reference corpus as committed goldens, then retire the Python pipeline.

**Why this is a precondition, not a cleanup.** The Dart port is gated on BYTE-IDENTITY with the Python engine, and that gate reads a corpus GENERATED AT TEST TIME by the Python pipeline itself — `dart/tool/render_reference.py` + `number_corpus.py` write to `%TEMP%/alluvial-reference`, and `alluvial_render/test/corpus_paths.dart` points there. Nothing is committed. So Python is load-bearing for `melos run gate`: delete it today and the byte-identity gate evaporates, letting future edits silently redraw already-approved charts.

**Sequence (order matters — freeze before you cut):**

1. Commit the reference corpus as fixtures: the SVGs + the spec JSON (the spec is what makes a mismatch diagnosable — builder vs engine) + `numbers.tsv`, with a documented regeneration command and a manifest the suite can count so it cannot go stale or pass vacuously.
2. Point `corpus_paths.dart` at the committed fixture by DEFAULT (keep the env override), so the gate runs with no Python on PATH.
3. Give every remaining Python script a disposition — port it, or record it out of scope. The store gate (`scripts/stories_yaml.py validate`) and the note↔data loop are already tracked as ALL-60/61/65/66/72; the web builder (`web/build_page.py`, `build_eleventy.py`) and the per-film corpus generators need a decision.
4. Remove `scripts/` and `dart/tool/*.py`; drop every Python invocation from README/AGENTS/docs. This also makes ALL-35 moot — there is no interpreter left to spell wrong.

**End state under test:** `melos run gate` green with no Python interpreter on PATH.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The reference corpus is a committed fixture (SVGs + spec JSON + numbers.tsv) with a documented regeneration command, not generated at test time
- [x] #2 alluvial_render's parity and py_num suites read the committed fixture by default and still fail on a deliberately introduced render change
- [x] #3 Every remaining Python script has a disposition: ported to Dart, or recorded out of scope
- [x] #4 scripts/ and dart/tool/*.py are gone and no doc invokes Python
- [x] #5 melos run gate is green with no Python interpreter on PATH
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
DONE — the reference corpus is committed as goldens and the Python pipeline is gone; `melos run gate` is green with no interpreter on PATH.

Shipped (commit 7e73034):
- The corpus is FROZEN at `dart/packages/alluvial_render/test/goldens/`:
  133 SVG artifacts (32 braids x default, colour-blind, mini, Okabe-Ito, plus the
  5 two-clock charts), 32 spec JSONs, `numbers.tsv` (548 rows of CPython's own
  rounding), and `manifest.json` listing every file with its SHA-256 plus the
  counts. Generated from the Python engine at the store of 1aa4daf before it was
  removed.
- `corpus_paths.dart` defaults to the committed fixture (resolved from the
  package URI, not the cwd; `ALLUVIAL_REFERENCE` / `ALLUVIAL_STORE` /
  `ALLUVIAL_NUMBERS` overrides kept). The suites no longer SKIP on a missing
  corpus: a missing or tampered golden FAILS (manifest SHA-256 check), the
  manifest test pins counts, coverage of every store story and no stale
  goldens, and the parity test requires every golden artifact to have been
  redrawn and compared. Proven to bite: a one-constant render change
  (`#faf7f2` -> `#faf7f3`) fails parity on every chart; a one-byte golden tamper
  fails the manifest test.
- Regeneration command: `cd dart/packages/alluvial_render && dart run
  tool/render_goldens.dart` rewrites the SVGs, spec JSON and manifest from the
  Dart renderers. Verified against the frozen corpus: byte-identical for all
  166 files including the manifest, so the Dart side really does reproduce the
  Python output. `numbers.tsv` is frozen and never regenerated.
- Dispositions for every removed script:
  - ported to Dart: `story_chart.py`, `alluvial_vlib.py`, `reorder_chart.py`,
    `rubric27.py` -> `alluvial_render` (renderers, builder, rubric prose);
    `stories_yaml.py` -> store + validator; `story_note.py`, `note_to_json.py`
    -> `alluvial note` (ALL-60); `web/build_page.py` -> `alluvial page` (ALL-61);
    `web/build_eleventy.py` -> `alluvial_cli/tool/build_site.dart` (verified
    byte-identical against the committed site: all 100 charts + `stories.json`);
    `dart/tool/render_reference.py` -> `alluvial_render/tool/render_goldens.dart`.
  - retired with output frozen: `dart/tool/number_corpus.py` (its output is the
    `numbers.tsv` fixture; CPython's rounding cannot be produced from Dart).
  - out of scope: `verify_stories.py`'s text-collision sweep (its schema checks
    live in the Dart validator; a chart's bytes are golden-gated), and the
    legacy authored demos (`alluvial_np2.py`, `alluvial_vertical.py`,
    `dresses27_vertical.py`, `fellowship_alluvial.py`, `fellowship_vertical.py`,
    `normal_people_alluvial.py`) whose outputs sit in `out/` and whose charts
    the store now owns.
- `scripts/` and `dart/tool/*.py` are removed (`git ls-files '*.py'` is empty);
  `.gitignore` no longer carries Python entries. The store schema gate
  (`alluvial validate`) joined `melos run gate` so deleting
  `stories_yaml.py validate` loses nothing. All 37 story headers, the scaffold
  header, README, AGENTS.md, dart/README.md, STORY-SCHEMA*.md and board docs
  doc-5/doc-16 name the Dart commands only.

Gate green under a PATH where `python`, `python3` and `py` are shimmed to fail:
`dart run melos run gate` = analyze clean, store-format 37/37 canonical,
validate 37 valid / 0 invalid, every package's suite passed (alluvial_render
now 31 tests incl. the manifest + goldens guards); `dart format
--output=none --set-exit-if-changed .` clean.

`stories/` only changed in the header comment line (the command named); the
bodies are untouched and canonical. ALL-82 is subsumed by this card and closed
as Done alongside.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
created: 2026-12-20T00:45:36Z

---

DECIDED 2026-12-20 (Steve: *"I don't know what that means as far as removing python. But you know how to do it if that's the case if we need dart and do so"*) — so there is **no product decision left in this card**, and the order it already carries is the ruling.

What the card asks is unambiguous once the premise is read properly: the Dart port is gated on BYTE-IDENTITY with the Python engine, and that gate reads a corpus GENERATED AT TEST TIME by the Python pipeline itself (`dart/tool/render_reference.py` + `number_corpus.py` write to `%TEMP%/alluvial-reference`; `alluvial_render/test/corpus_paths.dart` points there). Nothing is committed. So Python is load-bearing for `melos run gate` — delete it first and the gate evaporates, letting future edits silently redraw already-approved charts. Hence: **freeze the corpus as committed goldens first**, then give each remaining script a disposition, then delete. The steps are the card's own 1-4 and they stand as written.

Nothing here needs a human — it is work, and `alluvial` is on the idle-feeder's allow-list, so the lane will reach it in rotation. Recorded here so the next reader knows the 'needs a decision' in the description is satisfied by doctrine (§2.3: a Dart repo's tooling is Dart).

---
<!-- COMMENTS:END -->
