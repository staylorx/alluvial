---
id: ALL-61
title: The web page builder
status: Done
assignee: []
created_date: '2026-11-08T18:52:00Z'
updated_date: '2026-12-23T13:09:23Z'
field_updated_at:
  status: '2026-12-23T13:09:23.385Z'
  content: '2026-12-23T13:09:23.385Z'
labels:
  - feature
dependencies: []
ordinal: 61000
workflow_history:
  - at: '2026-12-23T13:09:23Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
From dart/BACKLOG.md: **The web page builder.**
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
DONE (2026-12-23, card t_e7cd7eab) — the page builder is ported, gated and on main.

`alluvial page <key> [--out f] [--stdout]` builds the story's self-contained
chart page: ONE HTML file with the braid inlined three ways (the full chart with
clickable beat rows, the same chart in colour-blind mode, and a compact pinned
mini-map), every beat a real link AND an article whose "what changes" line is
DERIVED from the lane geometry, and the story's rubric quoted as text under each
beat that earns a category. It is the port of the repo's Python
`web/build_page.py` (the item's whole body was "The web page builder.").

Where it lives: `renderStoryPage` and the rubric prose (`romcom-27`) sit in
`alluvial_render`, beside the engines it composes. That is not a stretch: the
renderer already exposes the layout `laneX` "for tests and pages", and already
emits the page's own `chart` class, its `chart`/`cbchart`/`mini` row-mark prefix
and its `#beat-NN` links — so the page and the byte-gated SVG cannot disagree.
The verb is `alluvial_cli`. Nothing in the engines changed, so the reference
corpus is untouched.

Contract: braid only (a two-clock story has no braid, so asking for its page is a
usage error, exit 64); no rubric text for a story that declares none (`hamlet`,
`anna-karenina` carry none — the store's own rule); nothing written without
`--out`/`--out-dir`.

Proved: over the store, `27-dresses` reproduces the committed
`web/27-dresses.html` structure exactly — 3 inlined SVGs, 33 clickable beat rows,
22 hit rows, 11 beat articles, the full rubric sheet. The only textual
differences are the store's own `title_block`/`title_notes`, which the page
HONOURS over the Python demo module's built-in wording: the port renders the
STORE, not the Python film module. `--out-dir` builds 32 braid pages and skips
the 5 timecharts. Gate green: `melos run gate` (analyze clean x8, store canonical
37/37, every suite), plus 4 new `alluvial_render` page tests and 3 new
`alluvial_cli` verb tests.

Scope: the Python `web/build_page.py` is left in place — retiring the repo's
Python is ALL-82's, not this card's. The sibling `web/build_eleventy.py` (the
served-site asset publisher, coupled to `taybiz/com_staylorx_www`) is NOT this
card: the old dart/BACKLOG.md lists "the eleventy publisher" under "The
renderers", and "The web page builder" is the standalone page builder ported
here. Source is the artifact (this is a pure-Dart workspace, `publish_to: none`)
— shipped to `origin/main`.
<!-- SECTION:NOTES:END -->
