---
id: ALL-83
title: 'Big-cast test corpus: author a 15+ character braid story (Anna Karenina)'
status: To Do
assignee: []
created_date: '2026-12-20T05:45:37Z'
labels:
  - feature
dependencies: []
ordinal: 83000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Author one braid story with a 15+ character cast (Anna Karenina is the motivating case) into stories/, so the big-cast strategy (ALL-16, decided: FOCUS MODE) has a corpus to build and verify against. Today the store's largest cast is 8 lanes and no story is >=12, so 'big casts' is unrepresentable. Prerequisite for ALL-14 (focus mode) and the siblings ALL-15 (chunked mode) / ALL-17 (density mode).
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
STEP 0 (read first): STORY-SCHEMA.md + schema/story.schema.json, and an existing story (e.g. stories/hamlet.yaml) as the shape. The store is the authored source; adding a story needs no new template (web/build_eleventy.py emits the page).

DO:
1. Author stories/anna-karenina.yaml per the schema (slug/title/expression/year/runtime_min/blurb/order/chars/beats + caption lines; the schema's own editing notes carry the cap/clusters/stubs/cats/order conventions).
2. Cast MUST be 15+ characters — that is the whole point of the item. Beats anchored to the novel's real structure; captions factual and short (~<=47 chars, wrapped at render time).
3. Verify with the repo's own gates: python scripts/stories_yaml.py validate, then python web/build_eleventy.py <tmpdir> (or the repo's melos/verify equivalent) — must build deterministically.
4. Commit on main in THIS repo. This is a store job; no site repo needed.

NOT in scope: any focus/chunked/density RENDERING work — that lands in ALL-14/15/17 once this corpus exists.
<!-- SECTION:NOTES:END -->
