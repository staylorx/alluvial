---
id: ALL-14
title: 'Focus mode for big casts (Anna Karenina): click a character, dim the rest'
status: To Do
assignee: []
created_date: '2026-11-08T18:51:00Z'
updated_date: '2026-12-20T03:52:24Z'
labels:
  - feature
dependencies:
  - ALL-16
ordinal: 14000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Focus mode for big casts (Anna Karenina): click a character, dim the rest.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
BLOCKED 2026-12-19 (card t_65f209b9): kind=needs_input — not a build, an open product decision. Three facts, all from the repo's own record:

1. **The strategy is undecided.** ALL-16 ("Lane budget: 6–11 lanes is the legible maximum") names THIS item as one of three *candidate* strategies for a 15+ cast — "focus mode, 'others' lane, or per-part lane sets". Focus mode is a branch of that choice, not a settled choice.
2. **The host surface is unnamed.** "Click a character, dim the rest" is page behaviour, not chart bytes. The served pages live in `taybiz/com_staylorx_www` (doc-6, push = deploy), while this repo's artifact is the byte-identity-gated SVG — and the renderer emits no per-character grouping to target (`alluvial_render/lib/src/engine/vertical_renderer.dart` wraps only `beat-rows`; ribbons are emitted ungrouped). A focus layer therefore needs either a change to those bytes (which breaks the parity gate) or the page repo, which this card does not name.
3. **The motivating case cannot be tested.** No `anna-karenina` story exists in the store, and the largest current cast is 8 lanes (`hamlet`, `love-actually`, `bridget-jones-s-diary`, `the-big-sick`, `the-wedding-singer`, `you-ve-got-mail`). "Big casts" is unrepresentable today.

**Recommended lean (if told to build):** adopt focus mode as the strategy — it preserves the braid's relational reading, which an "others" lane destroys and per-part lane sets fragment — and implement it in the PAGE layer (host JS/CSS dims the non-focused strands) so the SVG bytes and the parity gate stay untouched. That requires naming `com_staylorx_www`'s story template as in-scope.
<!-- SECTION:NOTES:END -->
