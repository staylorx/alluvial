---
id: ALL-78
title: The site story page must honor a null rubric
status: Done
assignee: []
created_date: '2026-11-08T18:53:00Z'
updated_date: '2026-12-23T20:26:06Z'
field_updated_at:
  status: '2026-12-23T20:26:06.652Z'
  content: '2026-12-23T20:26:06.652Z'
labels:
  - site
dependencies: []
ordinal: 22800
workflow_history:
  - at: '2026-12-23T20:26:06Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
From root BACKLOG.md, "Stories, not films — the `expression` field, and Hamlet": "Still open, in order: (4)".

The site's story page must honor a null `rubric` (guard the rubricsheet and the score) and render a non-film's anchors, which lands with (1) or (3).
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
VERIFIED DONE 2026-12-23 — the site story page already honors a null rubric; this repo's own story-page writers are now guarded too.

**The served page is correct at every layer that could leak a rubric.** On the live site `hamlet` (a play, ungraded) reads "A play · 13 beats · 8 lanes" with no score, carries no rubric sheet, and renders its non-film anchors ("THE WATCH · ACT I, SC. 1"); `anna-karenina` (a novel, ungraded) is the same. The guards are the site template's — `taybiz/com_staylorx_www` `src/stories/story.njk`: `{% if story.rubric %}` wraps the rubricsheet, `{% if story.score %}` guards the facts line, `{% if b.rubric %}` guards the per-beat lines, and the else-branch prints "every beat below is an anchor". Those landed with the `/stories/` rename (site commit 2ad7b0b, 2026-09-11) — so item (4) landed WITH item (1), exactly as the item predicted ("lands with (1) or (3)"). The alluvial side has emitted `rubric: null` since 0e4e5e0/1cdbfe8, and the chart's non-film anchor line ("the anchors are acts and scenes, not minutes") renders from the same store.

**Two writers in THIS repo still minted the romcom rubric for a story that declares none** — the residual of the same defect, both now fixed:
- `web/build_eleventy.py`'s default blurb ("Each beat names the rubric category its shape belongs to…"), which the site page prints for any ungraded story that has no `blurb` of its own;
- the standalone page's kicker (`alluvial page`, ALL-61), which promised "the rubric text under it is the rubric's own wording" with no rubric under the beats.

Both now follow the story's DECLARED rubric (`rubric_for(film)` / `story.rubricId`), and `alluvial_render`'s `story_page_test` pins both faces (ungraded → no rubric sentence; graded → the sentence stays).

**Why nothing served moves.** The guard is latent today: every ungraded story (hamlet, anna-karenina) carries its own `blurb`, and the standalone page is not the served template. Regenerating `stories.json` and all 64 chart embeds with `web/build_eleventy.py` against the committed site is byte-identical, and the page builder's `27-dresses` output is unchanged (the graded kicker text is byte-for-byte the same).

**Gates:** `melos run gate` green (analyze clean; store-format canonical 37/37; every package's suite, incl. alluvial_render's byte-identity parity); `python scripts/stories_yaml.py validate` 37 valid / 0 invalid; `python scripts/verify_stories.py` 37/37 pass; `dart format --set-exit-if-changed` clean.

**Provenance:** doc-9 items (1) rename, (2) `expression`/`rubric` first-class in the Dart store, and (3) republish (ALL-77) are all Done; item (4) was satisfied by (1) and the two residual writers are now closed. Item (5) remains as ALL-79.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Done — the site story page already honored a null rubric (verified live); this repo's two story-page writers that still assumed it now guard on the story's declared rubric. Nothing served moves (regeneration byte-identical); gate green.
<!-- SECTION:FINAL_SUMMARY:END -->
