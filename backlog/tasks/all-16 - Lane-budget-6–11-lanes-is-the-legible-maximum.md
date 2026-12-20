---
id: ALL-16
title: 'Lane budget: 6–11 lanes is the legible maximum'
status: To Do
assignee: []
created_date: '2026-11-08T18:51:00Z'
updated_date: '2026-12-20T03:52:23Z'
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
Architect note (2026-12-20, from the windesk lane's ALL-14 escalation). The 15+cast strategy must be chosen before ALL-14 (focus mode) can be built; the lane correctly refused to pick a branch of an undecided design.

Two constraints measured against the live tree today:
1. No >8-lane story exists to test against. The store's maximum is 8 lanes (you-ve-got-mail, the-wedding-singer, the-big-sick, love-actually, hamlet, bridget-jones-s-diary); the big-cast motivation (Anna Karenina, ~15+) has no story in the store. Any strategy here needs a test corpus first.
2. Host surface. The committed SVG (out/, and the site's charts) is byte-identity-gated against the Python reference, so 'dim the rest' cannot live in the SVG — it is page-layer interactivity. Its home is the story page that inlines the SVG (the staylorx/other site, static/src/stories/story.njk), which already layers .row-hit anchors over the chart.

ALL-14 now depends on this item. If the chosen strategy is not focus mode, ALL-14 is VOID (cancel), not done.
<!-- SECTION:NOTES:END -->
