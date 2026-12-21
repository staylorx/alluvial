---
id: ALL-72
title: Store adapters share one orchestration
status: Done
assignee: []
created_date: '2026-11-08T18:52:00Z'
updated_date: '2026-12-18T17:41:42Z'
labels:
  - refactor
dependencies: []
ordinal: 72000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
From dart/BACKLOG.md: **Store adapters share one orchestration.** The folder adapter and the memory
adapter differ only in where documents live, so the sequence (read, decode,
map failures, refuse to write an invalid story) lives once, in the domain, and
the contract suite proves both adapters behave the same.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 One orchestration lives in the domain (DocumentStoryRepository): read, decode, map failures, refuse to write an invalid story
- [x] #2 The folder and memory adapters each extend it and add only their datasource
- [x] #3 The shared contract suite (alluvial_testing) runs over both adapters
<!-- AC:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Already implemented — verified against the tree, not assumed. dart/packages/alluvial_domain/lib/src/repository/document_story_repository.dart holds the ONE orchestration (read, decode, map failures, refuse to write an invalid story); FolderStoryRepository and MemoryStoryRepository both `extends DocumentStoryRepository`, each supplying only its datasource, and both tests import the shared contract suite from alluvial_testing (story_repository_contract.dart). Evidence: melos run gate green on 2026-12-18 (analyze clean + every package suite). This was a dart/BACKLOG.md carry-over the port had already satisfied.
<!-- SECTION:FINAL_SUMMARY:END -->
