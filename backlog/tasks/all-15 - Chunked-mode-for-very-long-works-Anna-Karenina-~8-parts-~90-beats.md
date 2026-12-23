---
id: ALL-15
title: 'Chunked mode for very long works (Anna Karenina: ~8 parts, ~90 beats)'
status: To Do
assignee: []
created_date: '2026-11-08T18:51:00Z'
updated_date: '2026-12-23T20:41:34Z'
field_updated_at:
  content: '2026-12-23T20:41:34.542Z'
labels:
  - feature
dependencies:
  - ALL-83
  - ALL-82
ordinal: 15000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Chunked mode for very long works (Anna Karenina: ~8 parts, ~90 beats).
      Long scroll is the goal; per-part SVG panels keep each file small.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
BLOCKED — needs_input (2026-12-22, card t_0a8ad50e). This item names no design and cannot
be built without one. Nothing was implemented; no code, schema, tests or artifacts changed —
this note is the record.

THE OPEN DECISION (one line): the **chunked-mode contract is unspecified** — the data model
for "parts" (a nested `parts: [{name, beats}]` on the story document vs per-part story files
assembled page-side), whether a character keeps ONE continuous lane band across every panel or
each part re-lays-out its own lanes, and where the panels are rendered (the byte-identity-gated
SVG renderers, Python + Dart, or the page layer) are all unchosen. Do not pick a branch.

Evidence from the repo's own record:
- The item body is two sentences and carries no Implementation Notes of its own (this section
  did not exist) and no recorded decision — unlike its shipped siblings ALL-14 (focus mode) and
  ALL-16 (the lane-budget decision), each of which was preceded by an explicit product call and
  then detailed build notes.
- The sibling decision item ALL-16 says, in its own notes, that ALL-15 and ALL-17 "are the other
  long-work strategies and also await the big-cast corpus, but they are NOT chosen ... they
  remain open, independent items." ALL-16 chose FOCUS MODE as *the* 15+ cast strategy; chunked
  mode is one of the ALTERNATIVES that decision did not take, so whether it is still wanted
  beside focus mode — and how it relates to ALL-17 (density mode) — is a product question.
- Sequencing: ALL-81 (freeze the reference corpus) and ALL-82 (port the Python tooling to Dart
  and delete Python) are open. A new rendering feature landed in the Python engine now risks
  being re-ported or discarded by that migration.
- No corpus to exercise it: the store's hard cap is 13 beats (`schema/story.schema.json`
  `beats.maxItems`, `scripts/verify_stories.py` MAX_BEATS, Dart `maxBraidBeats`), and nothing in
  the store exceeds it. `stories/anna-karenina.yaml` today is 11 beats, not ~90. A ~90-beat work
  is both a schema/engine change and a large content-authoring task, and its relationship to that
  existing 11-beat story is undecided (replace it vs a second file).

RECOMMENDATION (the lean if the decision comes back to build it): add a `parts:` array to the
story document — each part `{name, loc, beats:[...]}` with its own <=13 beats, sharing the
story's single `order`/`chars` so a strand keeps ONE lane band across all panels (a continuous
braid sliced, not per-part lane sets); assemble the panels page-side (one SVG per part stacked
in a long scroll), emitted through `web/build_eleventy.py` — the same page-layer home ALL-14
used — so the byte-identity-gated whole-story SVG and its reference corpus are not disturbed.

RULED 2026-12-23 (owner, Steve — "all leans"). **Keep chunked mode; not retired, and NOT built now — it is sequenced after ALL-82** (port the repo's Python tooling to Dart and delete Python), and the dependency list now says so. Reason: a rendering feature landed in the Python engine ahead of that port would be written twice and then re-ported. When ALL-82 is Done the idle feeder may pick this item; the build contract is this note's RECOMMENDATION above — a `parts:` array on the story document (each part its own <=13 beats, sharing the story's single `order`/`chars` so a strand keeps ONE lane band across every panel), panels assembled page-side as one SVG per part in a long scroll through `web/build_eleventy.py` — which leaves the byte-identity-gated whole-story SVG and the reference corpus untouched. No code changed; nothing implemented here.
<!-- SECTION:NOTES:END -->
