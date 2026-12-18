---
id: ALL-66
title: A `new` verb to scaffold a story file from a template
status: Done
assignee: []
created_date: '2026-11-08T18:52:00Z'
updated_date: '2026-12-18T20:51:53Z'
labels:
  - feature
dependencies: []
ordinal: 66000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
From dart/BACKLOG.md: A `new` verb to scaffold a story file from a template.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 alluvial new writes a story file that passes the validator and is immediately canonical
- [x] #2 The scaffold uses the store's own header and the writer's own body, not a pasted template
- [x] #3 new refuses a key the store already holds and writes nothing
- [x] #4 The store-format gate stays green after a scaffold is written
<!-- AC:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
`alluvial new <slug> --store <dir>` scaffolds a story from the store's OWN shape, not from a pasted template.

The body comes from the codec and the yaml writer; the header is the store's own authoring block, held once in `alluvial_store_yaml` (`filmBraidHeader`). That is the point of the verb: a hand-copied template drifts from the writer and becomes a second shape, in a store whose entire gate is that there is only one. Writing it through `writeRaw` is what made this possible at all — a write no longer has to be derived from a document.

The starter is the smallest story the validator ACCEPTS, built from the same limits the validator enforces: two lanes and six beats are a braid's floor, every beat carries the required `loc` and exactly two caption lines, and the last beat separates the leads so the file does not trip the rule that a romance whose leads share a lane in every beat has lost its split. A scaffold the store would refuse is no scaffold, so `new` never writes one — and `format` reports the result `canonical` immediately, which the CLI test asserts alongside `validate`.

It refuses a key that already exists (checked at the byte level, so a corrupt file is not clobbered either): `new` starts a story, it never replaces one. No slug is a usage error (64). `--title` defaults to the slug title-cased.

Gate: analyze clean, store 36/36 canonical, every suite green.
<!-- SECTION:FINAL_SUMMARY:END -->
