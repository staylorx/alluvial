---
id: ALL-14
title: 'Focus mode for big casts (Anna Karenina): click a character, dim the rest'
status: Done
assignee: []
created_date: '2026-11-08T18:51:00Z'
updated_date: '2026-12-21T00:34:00Z'
labels:
  - feature
dependencies:
  - ALL-83
ordinal: 14000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Focus mode for big casts (Anna Karenina): click a character, dim the rest.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
UNBLOCKED 2026-12-20 (Steve): ALL-16 decided — the 15+ cast strategy is FOCUS MODE. This
item is now a BUILD, with its scope settled as follows.

**What to build.** Click a character's lane → that strand stays lit and every other strand
dims; click again (or a clear control) → back to the full braid.

**Where it lives — the SITE repo, `taybiz/com_staylorx_www` (IN SCOPE).** The served story
pages live there (`static/src/stories/story.njk`), and that template already layers clickable
`.row-hit` anchors over the inline SVG. Focus mode is page-layer JS/CSS. Local clone:
`~/hermes/projects/staylorx/static`. This is a static-site (Eleventy) change, so it follows
that repo's edit → `npm run export` → commit `src`/`dist`/`DIST_HASH` → push `main` loop.

**Hard constraint — do NOT change the chart bytes.** The SVG is byte-identity-gated against
the Python reference, and the renderer emits ribbons UNGROUPED (`alluvial_render/lib/src/engine/vertical_renderer.dart`
wraps only beat-rows). So a per-character target must be produced page-side (select the
strands by their lane colour / legend), never by regrouping the SVG or touching the parity
gate. If per-character targeting genuinely cannot be done page-side, STOP and report it —
that is a decision, not a change to take unilaterally.

**STEP 0 — the corpus.** This item depends on ALL-83 (a 15+ cast story, Anna Karenina).
Until that story is in the store AND rendered to a page, there is nothing to test focus
mode against (today's largest cast is 8 lanes). Build/verify focus mode on the big-cast
page ALL-83 produces. If ALL-83 is not yet done, reply BLOCKED and stop.

**Done means:** the big-cast story page (from ALL-83) serves a working focus mode — click a
character dims the others — proved by a rendered-page check (headless browser: assert the
non-focused strands' opacity/visibility changes and the layout does not shift), the site's
own export gate green (`_site` == committed `dist`, `DIST_HASH` matches), pushed to `main`
and the served page read back.

**Supersedes:** the earlier card `t_65f209b9` blocked this as an undecided design; that
question is now answered (ALL-16), so this note replaces the old "blocked" framing.

**LANE NOTE (important):** this is NOT a windesk app-lane job. The site repo
`taybiz/com_staylorx_www` is not on the feeder allow-list, and the work is an Eleventy
build done locally (hermes1) by this repo's owner workflow — do NOT mint it to the windesk
lane. The item sits gated on ALL-83 so the idle feeder will not pick it up prematurely.

**SEQUENCING (Steve, 2026-12-20):** build this AFTER ALL-83 lands — against the real 15+
cast page, NOT a shortcut on an existing 8-lane story. The corpus is the point; proving
focus mode on hamlet and calling it done would skip the case the strategy exists for.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
created: 2026-12-21T00:34:00Z

---

SHIPPED 2026-12-20 (card t_f9afe8c6). Focus mode is live on the served big-cast page. web/build_eleventy.py now emits per-strand focus geometry into stories.json for any cast past the legible band (n_lanes >= 12; today only anna-karenina), and the site story page (taybiz/com_staylorx_www) carries a chips row that keeps one strand lit and dims the rest. The chart bytes are untouched and ungrouped: the veil is a SECOND svg sharing the chart viewBox, masked with the strand's own ribbon paths, verified against the committed SVG (13/13 and 29/29 paths byte-identical). Proved in a headless browser: clicking a character dims the others, clicking again or Escape clears, the layout does not shift, and both chart faces (default and Okabe-Ito) align pixel-exact. The site was exported and published (dist + DIST_HASH; the pre-push hook is the release) and the served page read back.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Shipped - focus mode (click a character, dim the rest) is live on the served big-cast story pages; the chart bytes are untouched.
<!-- SECTION:FINAL_SUMMARY:END -->
