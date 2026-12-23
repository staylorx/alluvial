---
id: ALL-65
title: The two-clock shape reads but does not yet expose its second clock in
status: Done
assignee: []
created_date: '2026-11-08T18:52:00Z'
updated_date: '2026-12-23T16:39:13Z'
field_updated_at:
  status: '2026-12-23T16:39:13.610Z'
  content: '2026-12-23T16:39:13.610Z'
labels:
  - defect
dependencies: []
ordinal: 65000
workflow_history:
  - at: '2026-12-23T16:39:13Z'
    from: To Do
    status: Done
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
From dart/BACKLOG.md: The two-clock shape reads but does not yet expose its second clock in
      `timeline` (the crossings are the point of that chart).
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
The `timeline` verb now carries a two-clock story's second clock. The model
already held it — `Beat.happenedAt` is the `happened` field of a scene — and
`show` served it as `happened`, but the `timeline` view dropped the field
because `TimelineBeat` never had it, so the crossings that ARE the point of a
two-clock chart were invisible. Fix: `TimelineBeat.happenedAt` added and
populated in `StoryTimeline`; the JSON face adds `happened` on any beat that has
one (the same key `show` uses) and the text face prints `  (happened N)` beside
the told position. A braid beat has no second clock, so both are absent.
`sliding-doors-timechart` now reads told 5 / happened 6, told 6 / happened 5,
told 9 / happened 10, told 10 / happened 9 — the crossings.

Gate: `cd dart && dart run melos run gate` green (analyze --fatal-infos +
store-format + every package's suite, incl. the boundary test) and
`dart format --output=none --set-exit-if-changed .` clean. A `twoClockStory()`
fixture was added to `alluvial_testing`; the usecase test and the CLI verb test
each cover the second clock (and that a braid beat's `happened` is absent).
Shipped per the standing rule: this repo's artifact is source — a pure-Dart pub
workspace (`publish_to: none`, no app/store channel) — so the read-back is
`origin/main`.
<!-- SECTION:NOTES:END -->
