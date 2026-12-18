---
id: ALL-13
title: Spot-check captions against each film's cited source
status: To Do
assignee: []
created_date: '2026-11-08T18:51:00Z'
updated_date: '2026-12-18T17:41:42Z'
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
<!-- SECTION:NOTES:END -->
