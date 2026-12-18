---
id: ALL-81
title: >-
  Freeze the reference corpus as committed goldens, then retire the Python
  pipeline
status: To Do
assignee: []
created_date: '2026-12-18T17:38:45Z'
labels:
  - refactor
dependencies: []
ordinal: 80000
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
- [ ] #1 The reference corpus is a committed fixture (SVGs + spec JSON + numbers.tsv) with a documented regeneration command, not generated at test time
- [ ] #2 alluvial_render's parity and py_num suites read the committed fixture by default and still fail on a deliberately introduced render change
- [ ] #3 Every remaining Python script has a disposition: ported to Dart, or recorded out of scope
- [ ] #4 scripts/ and dart/tool/*.py are gone and no doc invokes Python
- [ ] #5 melos run gate is green with no Python interpreter on PATH
<!-- AC:END -->
