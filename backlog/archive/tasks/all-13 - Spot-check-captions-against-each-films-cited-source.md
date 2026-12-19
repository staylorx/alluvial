---
id: ALL-13
title: Spot-check captions against each film's cited source
status: Done
assignee: []
created_date: '2026-11-08T18:51:00Z'
updated_date: '2026-12-19T19:34:41Z'
labels:
  - feature
dependencies: []
ordinal: 13000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Batch-verify every film's chart (lane overlaps + caption collisions) before
      publishing, and spot-check captions against each film's cited source.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
NARROWED 2026-12-18: the first half of this card — batch-verify every film chart for lane overlaps and caption collisions before publishing — SHIPPED as `scripts/verify_stories.py` (schema hard limits, lane overlaps, approximate text collisions, out-of-canvas text; non-zero exit gates a publish). Ran it: 36/36 pass. What remains is the second half only: the manual caption-vs-cited-source spot-check. Retitled to that.

CLOSED 2026-12-19 as VOID (Steve's decision): the premise does not exist. The "cited source" is the `caption_source` story field, and it is set on only 2 of the 36 films (`hamlet`, `love-actually`); it was never populated store-wide in any revision (`git grep caption_source` over the retired JSON/YAML eras returns 0), and nothing on the served pages cites one. There is therefore nothing to spot-check the remaining 34 captions against. Not re-scoped — recording a source for all 36 films is a separate, not-yet-asked-for piece of work. Closed rather than left open so the board does not carry an item that cannot be done.
<!-- SECTION:NOTES:END -->
