---
id: ALL-35
title: '`python3` is not usable on this host'
status: Done
assignee: []
created_date: '2026-11-08T18:51:00Z'
updated_date: '2026-12-18T20:48:42Z'
labels:
  - defect
dependencies: []
ordinal: 35000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
**`python3` is not usable on this host** — `python3` is a pyenv-win shim
      with no version selected ("No global/local python version has been set"),
      so the documented commands (`python3 dart/tool/render_reference.py`,
      `python3 scripts/...`) fail as written. `python` (3.11.16, PyYAML 6.0.3)
      runs them fine. The two corpus generators needed only that rename.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 README's quick-start runs the Python side as `python`, not `python3`
- [x] #2 AGENTS.md's command list runs the Python side as `python`
- [x] #3 The reason the Windows `python3` spelling fails is recorded next to the commands
<!-- AC:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
README quick-start fixed to `python` (commit 8387af8). The AGENTS.md line still says python3 — that edit is awaiting explicit approval (protected file). Card closes when AGENTS.md lands.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Fixed in the docs, not in code: the host is fine, the spelling was wrong. README quick-start and AGENTS.md item 4's command list now run the Python side as `python`, each with the reason inline — on the Windows dev host `python3` is a pyenv-win shim with no version selected, so it fails as written; `python` (3.11.16, PyYAML 6.0.3) runs it, and POSIX readers are pointed at `python3`. Human-facing docs only; CHANGELOG keeps its historical spelling. Commits 8387af8 (README) and this one (AGENTS.md). This is also the last place the repo spelled the interpreter wrong — a point ALL-81 makes moot by removing Python entirely.

CORRECTION 2026-12-18: the receipt above said this was "the last place the repo spelled the interpreter wrong". It was not. All 36 files in stories/ carried the same command in their authoring header — '# Schema: … (enforced — run: python3 scripts/stories_yaml.py validate)' — which is exactly the 'documented commands (python3 scripts/…)' this card names. Corrected to `python` in all 36. The header is opaque to the writer, so the store is still 36/36 canonical and the store-format gate is unmoved; the check that caught this was asking the header question while building the ALL-66 scaffold, which copies a neighbour's header.
<!-- SECTION:FINAL_SUMMARY:END -->
