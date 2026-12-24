---
id: doc-16
title: What is proven
created_date: '2026-11-08T18:54:00Z'
updated_date: '2026-12-24T22:24:02Z'
type: other
---
## What is proven

Measured against the real store. The figures below were taken when it held 30
braid works + 5 two-clock charts (35 files); the store is 36 works today, so the
counts have moved by one — see ALL-34 for the stale assertions.

- **Reads** — all 35 decode, none silently dropped; a file that is not a story is
  reported in the listing rather than skipped.
- **Round trip** — 35/35 stories are a fixed point (decode → encode → decode is
  the same story).
- **Writer** — 34/35 files are reproduced **byte-for-byte**, header block
  included. The one difference is `the-tao-of-steve`'s explicit `score: null`,
  which the writer omits: an explicit null and an absent field mean the same
  thing. Do not chase it with a null-preserving flag.
- **Write cycle** — `format --apply` over a copy of the whole store writes 33
  stories, refuses 2, creates no file, loses none, and leaves 34/35 files
  byte-identical to the originals.
- **Byte-identity gate** — the reference corpus the retired Python pipeline
  rendered is committed as goldens at
  `dart/packages/alluvial_render/test/goldens/` with a manifest that counts and
  hashes every file: 133 SVG artifacts at today's 37 stories (each braid × the
  four treatments the pages embed, plus every two-clock chart), the spec JSON
  beside each default, and CPython's own `numbers.tsv`. Dart reproduces them
  byte for byte; the gate needs no interpreter and cannot skip. RETIRED
  2026-12-24 (ALL-81): the Python generator `dart/tool/render_reference.py` is
  gone — a deliberate refresh is `dart run tool/render_goldens.dart`, which
  reproduces the frozen bytes exactly.
- **Gate status** — `dart pub get` resolves (3 packages currently have newer
  versions outside constraints); `dart analyze --fatal-infos --fatal-warnings` is
  clean (zero diagnostics); `dart build cli` builds
  `build/cli/<os>/bundle/bin/alluvial` and the binary runs (`version`, `list`,
  `validate` over `stories/`).
- **Analyzer / tests** — `dart analyze --fatal-infos --fatal-warnings` reports
  nothing; 137 tests pass across the workspace (domain 43, render 24, usecases
  13, folder store 27, memory store 10, CLI 20). `dart format` still reports two
  files it would change (ALL-38).
- **The artifact** — `dart build cli` produces a bundle; a full listing takes
  ~70 ms, against ~2 s for `dart run`. Build the bundle an agent actually uses.
- **Known divergence — resolved 2026-11-27.** `hamlet` used to be the one real
  content divergence (`hamlet.svg`, `hamlet.cb.svg` differed in one `<text`
  span) because the Dart builder hardcoded the film subtitle for every form; it
  now follows the story's `expression` like the reference does. All reference
  artifacts are byte-identical.
