---
id: ALL-16
title: 'Lane budget: 6–11 lanes is the legible maximum'
status: Done
assignee: []
created_date: '2026-11-08T18:51:00Z'
updated_date: '2026-12-20T06:05:00Z'
labels:
  - feature
dependencies: []
ordinal: 16000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Lane budget: 6–11 lanes is the legible maximum. Needs a strategy for
      15+ character casts (focus mode, "others" lane, or per-part lane sets).
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Architect note (2026-12-20, recorded when the windesk lane escalated ALL-14).

This item is the DECISION: the 15+cast strategy (focus mode | "others" lane | per-part lane sets) must be chosen before ALL-14 (focus mode) can be built. The lane correctly refused to pick a branch of an undecided design (see the ALL-14 notes for its full investigation). Constraints measured against the live tree:

1. No >8-lane story exists to test against. The store's maximum is 8 lanes (you-ve-got-mail, the-wedding-singer, the-big-sick, love-actually, hamlet, bridget-jones-s-diary); the big-cast motivation (Anna Karenina, ~15+) has no story in the store. Any strategy here needs a test corpus first.
2. Host surface. The committed SVG (out/, and the site's charts) is byte-identity-gated against the Python reference, and the renderer emits ribbons UNGROUPED (vertical_renderer.dart wraps only beat-rows), so "dim the rest" is page-layer interactivity, not chart bytes. Its home is the story page in taybiz/com_staylorx_www (doc-6, push = deploy), which already layers .row-hit beat anchors over the inline SVG. A per-character target would need either new grouping in the SVG (breaks the parity gate) or page-repo JS/CSS.

ALL-14 depends on this item. If the chosen strategy is not focus mode, ALL-14 is VOID (cancel), not done.

---

DECIDED 2026-12-20 (Steve): the 15+ cast strategy is **FOCUS MODE** — click a character,
dim the rest. It keeps the braid readable as relationships, which an "others" lane hides
and per-part lane sets fragment. This item (the decision) is therefore closed.

Consequences, recorded so the build items are unambiguous:
- The build lands in the PAGE layer of the served story pages — repo `taybiz/com_staylorx_www`
  (the Eleventy site; the story template `static/src/stories/story.njk` already layers
  clickable `.row-hit` anchors over the inline SVG). The site repo is IN SCOPE for this work.
- The chart BYTES and the byte-parity gate stay untouched: the renderer emits ribbons
  ungrouped, so a per-character target must be produced page-side (JS/CSS selecting the
  strands), NOT by regrouping the SVG.
- Prerequisite: a 15+ cast story must exist to test against (see ALL-83). Today the store's
  largest cast is 8 lanes and none is >=12.

ALL-14 (focus mode) carries the build. ALL-15 (chunked) and ALL-17 (density) are the other
long-work strategies and also await the big-cast corpus, but they are NOT chosen by this
decision — they remain open, independent items.
<!-- SECTION:NOTES:END -->
