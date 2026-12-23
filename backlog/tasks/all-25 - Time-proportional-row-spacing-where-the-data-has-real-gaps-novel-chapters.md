---
id: ALL-25
title: Time-proportional row spacing where the data has real gaps (novel chapters,
status: To Do
assignee: []
created_date: '2026-11-08T18:51:00Z'
updated_date: '2026-12-23T20:41:34Z'
field_updated_at:
  content: '2026-12-23T20:41:34.222Z'
labels:
  - feature
dependencies: []
ordinal: 25000
deferred_until: '2027-03-01'
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Time-proportional row spacing where the data has real gaps (novel chapters,
film runtime marks). The clamp on near-instant gaps is itself a finding.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
BLOCKED — needs_input (2026-12-22, card t_6796c3c5). This item names no design and cannot be
built without one. Nothing was implemented; no code, schema, tests or artifacts changed — this
note is the record.

THE OPEN DECISION (one line): the **time source for a beat is unspecified and the store models
none** — the content model carries only `loc` as free prose (`≈ 35–50 min`, `the coda`,
`March 2014`), with no numeric per-beat time, so "row spacing proportional to elapsed time" has no
chosen input; nor is the surface chosen (the byte-identity-gated braid rows in both engines, Python
+ Dart, vs the page layer vs the legacy scripts), nor the clamp value/behaviour for near-instant
gaps. Do not pick a branch.

Evidence from the repo's own record:

- The item body is two sentences — an observation ("The clamp on near-instant gaps is itself a
  finding"), not a spec. It carries no Implementation Notes of its own (this section did not exist),
  no acceptance criteria and no recorded decision — unlike its shipped siblings ALL-14 (focus mode)
  and ALL-16 (the lane-budget decision), each preceded by an explicit product call and build notes.
- The content model has no per-beat time. `backlog/docs/root/the-data-model/doc-4` defines a beat as
  `beat / loc / cap / hard / tag / groups / stubs / terminal / enter`; `schema/story.schema.json`
  pins `beats[].loc` to a free string ("Approximate position, e.g. '≈ 35-50 min' or 'the coda'"),
  and `beats` is `additionalProperties: false`. The Dart `Beat` carries only `at` (String?) plus
  `happenedAt`/`minutes`, which belong to the two-clock timechart (`schema/timechart.schema.json`
  `scenes[].mins`), not to the braid. No `stories/*.yaml` carries a numeric per-beat time, and the
  braid's row pitch is a fixed constant (`scripts/story_chart.py` ROW_STEP = 165.0, plus a
  CODA_EXTRA = 70 before the last row) — so a proportional-rows feature needs a NEW schema field
  decided first (which units — minutes? chapter index? a date?).
- The mechanism the item calls a finding already exists — but for COLUMNS, not rows, and outside the
  store: `scripts/alluvial_np2.py` `x_positions(months, base=168, per_month=20, tight=52,
  instant=0.5)` spaces the horizontal Normal People novel's columns by elapsed months, with exactly
  the clamp ("gaps under `instant` months … clamp to `tight` so the two chapters still read as
  separate columns"). That shipped as ALL-4 ("novel with time-proportional spacing"). The item asks
  to move that idea to the vertical braid's ROWS, but the braid reads the STORE, whose beats carry no
  time — the inputs are not the same.
- The board's convention is that a one-sentence feature with no recorded design is a decision, not a
  build: the sibling decision ALL-16 says, in its own notes, that ALL-15 and ALL-17 "remain open,
  independent items", and both were BLOCKED needs_input on that basis (their own Implementation-Notes
  sections). ALL-25 is the same class.
- The "real gaps" the item names live in different data than the store holds: the novel's dated
  chapters and the film's runtime marks are in the LEGACY scripts (`alluvial_np2.py` months;
  `fellowship_vertical.py`, "time from the film's runtime marks", doc-2), not in the store the ported
  renderers draw from. Whether the feature is wanted on the legacy engine (frozen by ALL-81/82) or on
  the store braid is itself undecided.
- Sequencing: ALL-81 (freeze the reference corpus as committed goldens, retire the Python pipeline)
  and ALL-82 (port the Python tooling to Dart, delete Python) are open. A change to the
  byte-identity-gated braid rows now ripples through the reference corpus for all 37 stories and
  risks being re-ported or discarded by that migration.

STEP 0 (read first): STORY-SCHEMA.md, schema/story.schema.json, doc-4 (the data model),
`scripts/story_chart.py` (`ys`, ROW_STEP, CODA_EXTRA), and `scripts/alluvial_np2.py` `x_positions`.

RECOMMENDATION (the lean if the decision comes back to build it): add an OPTIONAL numeric per-beat
time to the story store (e.g. `at_min` minutes for a film, a chapter/date index for a prose work),
ABSENT by default so every existing story keeps the current uniform pitch and the reference corpus
stays byte-identical; when present, the braid interpolates each row's `y` between a min and a max
pitch by cumulative elapsed time, with the near-instant clamp a named constant (mirroring
`x_positions`' `tight`/`instant`). Both engines change together and the corpus is regenerated only
for stories that opt in. That the time unit, the clamp value and the surface are the decision is the
whole point of the block.

RULED 2026-12-23 (owner, Steve — "all leans"). **Parked, not built and not retired:** the feature waits until a work whose data actually HAS real time gaps exists. Nothing in the store does — `loc` is free prose and the dated chapters / film runtime marks live in the legacy scripts the port retires — so the item's own RECOMMENDATION (an OPTIONAL numeric per-beat time, ABSENT by default so existing stories stay byte-identical; time unit, clamp value and surface all decided then) has no corpus to be worth building against. The frontmatter now carries `deferred_until: 2027-03-01`, so the feeder skips it; unpark it EARLY if a gap-bearing story lands before then, and do not build it from this note — the time unit, the clamp and the surface are still undecided. No code changed; nothing implemented here.
<!-- SECTION:NOTES:END -->
