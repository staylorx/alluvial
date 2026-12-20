---
id: ALL-83
title: 'Big-cast test corpus: author a 15+ character braid story (Anna Karenina)'
status: Done
assignee: []
created_date: '2026-12-20T05:45:37Z'
updated_date: '2026-12-20T06:09:28Z'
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
DONE 2026-12-20 (card t_c17f48c2): `stories/anna-karenina.yaml` — 15 lanes, 11
beats, `expression: novel`, anchored to the novel's eight parts, no rubric. The
store's largest cast is now 15; `validate` is 0 of 37 invalid, the Eleventy build
emits the page, and the Dart renderer reproduces both the default and
colour-blind SVGs byte-for-byte (101 of 101 reference artifacts).

Two things this item exposed, both fixed here because the item could not pass its
own gate without them:

1. **The lane ceiling had to move.** The item mandates a 15+ cast, but the store
   refused more than 8 lanes (`schema/story.schema.json` `chars.maxItems`,
   `scripts/verify_stories.py` `MAX_LANES`, and the Dart `maxBraidLanes`). ALL-16
   already decided the 15+ strategy (focus mode, a page-layer read), so the
   ceiling was raised to **16** — the corpus floor plus headroom — as the
   mechanical consequence of that decision, not a new one. The renderer needed no
   change: 15–16 lanes draw with no lane overlap or off-canvas text.
2. **A latent Dart-port divergence.** The Dart builder printed the rubric note
   for any story without `title_notes`; the reference prints it only for a story
   that DECLARES a rubric. Every existing braid declared one, so the parity gate
   never saw it — this ungraded story is the first, and it cost one title line and
   26px. The builder now mirrors the reference's `rubric_for` guard.

Also pinned line endings to LF (`.gitattributes`: `* text=auto eol=lf`). The
byte-identity gate compares the writer's LF output with the stored bytes, so this
host's `core.autocrlf=true` checkout made `format` report `would-write` for every
story and the `store-format` gate fail for a reason unrelated to content; the
committed blobs were already LF.

Corpus is ready for ALL-14 (focus mode); this item does NOT build any focus /
chunked / density rendering.

STEP 0 (read first): STORY-SCHEMA.md + schema/story.schema.json, and an existing story (e.g. stories/hamlet.yaml) as the shape. The store is the authored source; adding a story needs no new template (web/build_eleventy.py emits the page).

DO:
1. Author stories/anna-karenina.yaml per the schema (slug/title/expression/year/runtime_min/blurb/order/chars/beats + caption lines; the schema's own editing notes carry the cap/clusters/stubs/cats/order conventions).
2. Cast MUST be 15+ characters — that is the whole point of the item. Beats anchored to the novel's real structure; captions factual and short (~<=47 chars, wrapped at render time).
3. Verify with the repo's own gates: python scripts/stories_yaml.py validate, then python web/build_eleventy.py <tmpdir> (or the repo's melos/verify equivalent) — must build deterministically.
4. Commit on main in THIS repo. This is a store job; no site repo needed.

NOT in scope: any focus/chunked/density RENDERING work — that lands in ALL-14/15/17 once this corpus exists.
<!-- SECTION:NOTES:END -->
