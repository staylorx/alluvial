---
id: ALL-16
title: 'Lane budget: 6–11 lanes is the legible maximum'
status: To Do
assignee: []
created_date: '2026-11-08T18:51:00Z'
updated_date: '2026-12-20T03:52:40Z'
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
<!-- SECTION:NOTES:END -->
