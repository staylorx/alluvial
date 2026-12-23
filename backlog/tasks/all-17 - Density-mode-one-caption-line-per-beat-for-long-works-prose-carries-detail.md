---
id: ALL-17
title: 'Density mode: one caption line per beat for long works, prose carries detail'
status: To Do
assignee: []
created_date: '2026-11-08T18:51:00Z'
updated_date: '2026-12-23T20:41:34Z'
field_updated_at:
  content: '2026-12-23T20:41:34.863Z'
labels:
  - feature
dependencies:
  - ALL-83
  - ALL-82
ordinal: 17000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Density mode: one caption line per beat for long works, prose carries detail.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
BLOCKED — needs_input (2026-12-22, card t_e15ef2ac). This item names no design and cannot be built
without one. Nothing was implemented; no code, schema, tests or artifacts changed — this note is the record.

THE OPEN DECISION (one line): the **density-mode contract is unspecified** — what "one caption line per
beat" changes (author a single line in the store vs. a render-time or page-layer mode), WHERE it renders
(the byte-identity-gated chart SVG, Python + Dart, or the page layer), what makes a work "long" (a
beat-count threshold — the store's ceiling is 13), and where "prose carries detail" lives (the store has
NO prose field; `cap`/`tag` are the only per-beat text and `cap` is contractually exactly two lines) are
all unchosen. Do not pick a branch.

Evidence from the repo's own record:

- The item body is one sentence and carries no Implementation Notes of its own (this section did not exist)
  and no recorded decision — unlike its shipped sibling ALL-14 (focus mode), which was preceded by an
  explicit product call (ALL-16) and then detailed build notes. Its sibling ALL-15 (chunked mode) is BLOCKED
  on the same class of question.
- The decision item ALL-16 says, in its own notes, that ALL-15 and ALL-17 "are the other long-work strategies
  and also await the big-cast corpus, but they are NOT chosen by this decision — they remain open,
  independent items." ALL-16 chose FOCUS MODE as *the* 15+ cast strategy; density mode is an ALTERNATIVE that
  decision did not take, so whether it is wanted beside focus mode — and how it relates to ALL-15 (chunked
  mode) — is a product question.
- The caption is chart BYTES, not page text. `schema/story.schema.json` pins `beats[].cap` to exactly two
  lines (`minItems`/`maxItems`: 2); the Dart validator enforces it (`story_validator.dart`: "N caption lines
  — a beat carries exactly 2") and `scripts/verify_stories.py` too (`CAP_LINES = 2`). Both renderers draw the
  caption INTO the byte-identity-gated SVG (`alluvial_render/lib/src/builder/story_chart_builder.dart`
  reserves the caption block; `backlog/docs/root/.../doc-10` records the fixed `46 + 2 caption lines (23px
  each) + 8 …` geometry and the 165px row pitch). "One caption line per beat" is therefore a store-contract
  AND renderer change that ripples through the reference corpus for all 37 stories — NOT a page-layer
  treatment like ALL-14's focus mode, which left the chart bytes untouched.
- "Prose carries detail" names no surface: the store has no prose field; `cap` and `tag` are the only
  per-beat text and both are short by contract (`STORY-SCHEMA.md`: "Don't write prose, reviews, or opinion
  into `cap`"). The wording asks for a text surface the data model does not have.
- No long work exists to exercise it: the beat ceiling is 13 (`schema/story.schema.json` `beats.maxItems`,
  `scripts/verify_stories.py` `MAX_BEATS`, Dart `maxBraidBeats`), and nothing in the store exceeds it —
  `stories/anna-karenina.yaml` (the ALL-83 corpus) is 11 beats, not the ~90 a "long work" implies (see
  ALL-15's note).
- Sequencing: ALL-81 (freeze the reference corpus as committed goldens, retire the Python pipeline) and
  ALL-82 (port the Python tooling to Dart, delete Python) are open. A new caption/rendering feature landed in
  the Python engine now risks being re-ported or discarded by that migration.

STEP 0 (read first): STORY-SCHEMA.md + schema/story.schema.json, ALL-16 (the decision) and ALL-15 (the
sibling block), and the caption geometry in
`dart/packages/alluvial_render/lib/src/builder/story_chart_builder.dart`.

RECOMMENDATION (the lean if the decision comes back to build it): make density mode a PAGE-layer reading of
the existing whole-story SVG — the same home ALL-14 used — so the byte-identity-gated chart bytes and the
reference corpus are not disturbed. For a story past a chosen beat-count the page collapses each beat's chart
caption to its first line (the veil-of-the-same-viewBox trick ALL-14 already proved), with the full `cap`
+ `tag` pair shown as prose beside it. That keeps ONE authored shape (two lines) in the store, leaves the
engine and its gate alone, and puts "one line + prose" in the site repo `taybiz/com_staylorx_www`. Whether
that is the wanted shape — and what the beat-count threshold is — is the decision.

RULED 2026-12-23 (owner, Steve — "all leans"). **Keep density mode; not retired, and NOT built now — sequenced after ALL-82** (the Python-to-Dart port), as the dependency list now records. When it is built, density mode is a PAGE-layer reading of the existing whole-story SVG (the home ALL-14 used): for a work past a chosen beat-count the page collapses each beat's chart caption to its first line and shows the full `cap` + `tag` pair as prose beside it — ONE authored shape stays in the store (two lines), the byte-identity-gated chart bytes and the reference corpus are not disturbed. The beat-count threshold is decided at build time, not here. No code changed; nothing implemented here.
<!-- SECTION:NOTES:END -->
