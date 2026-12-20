---
id: ALL-82
title: >-
  Port the repo's Python tooling to Dart (a Dart shop, always) — delete the
  Python
status: To Do
assignee: []
created_date: '2026-12-19T02:09:09Z'
updated_date: '2026-12-20T15:40:00Z'
labels: []
dependencies: []
type: chore
ordinal: 81000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Steve 2026-12-19: *"we're a dart shop always."* — now doctrine (bible §2.3, merged `f46254f`): a Dart repo's own tooling is written in Dart; **Python is never a tool in a Dart repo**, for any job.

**Today.** This repo carries Python tooling:

- `dart/tool/number_corpus.py`
- `dart/tool/render_reference.py`
- `scripts/alluvial_np2.py`
- `scripts/alluvial_vertical.py`
- `scripts/alluvial_vlib.py`
- `scripts/dresses27_vertical.py`
- `scripts/fellowship_alluvial.py`
- `scripts/fellowship_vertical.py`
- `scripts/normal_people_alluvial.py`
- `scripts/note_to_json.py`
- `scripts/reorder_chart.py`
- `scripts/rubric27.py`
- `scripts/stories_yaml.py`
- `scripts/story_chart.py`
- `scripts/story_note.py`
- `scripts/verify_stories.py`
- `web/build_eleventy.py`
- `web/build_page.py`

**The ask.** Port each to a **Dart** `dart run` tool (or delete it if it is obsolete), then remove the Python. Do not wrap, shell out to, or vendor Python — rewrite the behaviour.

**Note the volume** (18 files, including the alluvial-diagram generators under `scripts/` and `web/`). Some may depend on libraries with no Dart equivalent — where that is genuinely so, record it as a **named `DEVIATIONS.md` deviation** (bible §1.3), never a silent keep.

Acceptance criteria:
- `git ls-files '*.py'` in this repo is empty
- each tool's behaviour is preserved by a Dart tool run with `dart run`
- where a Python library has no Dart equivalent, that is a NAMED deviation in this repo's own `DEVIATIONS.md` (bible §1.3) — never a silent keep, and never `AGENTS.md`
- the repo's gate is green
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [ ] #1 git ls-files '*.py' in this repo is empty
- [ ] #2 each tool's behaviour is preserved by a Dart tool run with dart run
- [ ] #3 where a Python library has no Dart equivalent, that is a NAMED deviation in this repo's own DEVIATIONS.md (bible §1.3) — never a silent keep, and never AGENTS.md
- [ ] #4 the repo's gate is green
<!-- AC:END -->

## Comments

<!-- COMMENTS:BEGIN -->
author: hermes
created: 2026-12-20T15:39:49Z

---

AC #3 corrected — it was doctrinally stale. A deliberate divergence (the bible vague or wrong, and this repo must live with it) is an entry in this repo's own `DEVIATIONS.md`; AGENTS.md keeps a one-line pointer and local wiring, nothing more, so a fact never lives in two files (bible §1.3). It was stale when the card was written: the estate moved to the `DEVIATIONS.md` model on 2026-12-19/20, and this repo already carries its own `DEVIATIONS.md`.

`DEVIATIONS.md` is **not** a protected instruction file — whoever does the port writes it directly, with no change card and no paste, and it is created with the first entry (never an empty stub). The working rule is unchanged: a Python library with no Dart equivalent is named, never silently kept.

---
<!-- COMMENTS:END -->
