# Alluvial

Story structure as data you can read and a chart you can check.

One YAML file per story in a folder **is** the repository. Every story is three
entities and nothing else:

- **Character** — a person, a **place**, or a **thing**. A strand.
- **Beat** — an act, a scene, or a beat inside one. A column.
- **Appearance** — one character's place in one beat. *The relation*: where it
  sits in that beat's sequence, and who it stands with while it is there.

Everything the chart draws is derived from those three. Absence is not a state —
a character with no appearance in a beat is simply *off page*, and the store
works that out.

The picture is an **alluvial diagram**: the time-ordered Sankey, named after
alluvial fans, strands persisting and merging and splitting down a time axis.
R's `ggalluvial` draws the same form to answer the same kind of question. Read it
top to bottom and you are reading the story in the order it is told; a dashed
strand is off page.

## What is here

- **`stories/`** — the story store: one YAML file per story. Start with
  [`STORY-SCHEMA.md`](STORY-SCHEMA.md).
- **`dart/` — the Dart workspace.** It owns the whole pipeline: the store, a
  validator, an agent-facing CLI, **both renderers** (the braid chart and the
  two-clock chart), the page builder, the site publisher and the renderer
  goldens. Start at [`dart/README.md`](dart/README.md).
- **`out/` and `web/`** — committed artifacts: the approved SVGs, the note
  renders, the standalone demo page and its screenshots.
- [`backlog/`](backlog/) — the one board: what is proven, what is deliberately
  absent, and the open questions.

The repo is Dart-only. The original Python pipeline that produced every approved
chart is retired (ALL-81): its output was frozen first, so the Dart renderers
still reproduce it **byte for byte** — all 133 reference artifacts: 32 braids in
each treatment the engine offers (default, colour-blind, the opt-in Okabe–Ito
colour-blind, mini) plus all five two-clock charts, with the drawn layout
matching field for field, pinned against their spec JSON and CPython's own
number formatting. That corpus is committed as goldens (with a manifest that
counts and hashes every file) under
`dart/packages/alluvial_render/test/goldens/`, so the gate can neither go stale
nor pass vacuously and needs no interpreter. `dart run melos run gate` (from
`dart/`) runs that suite and every other, behind a clean analyze.

## Quick start

```bash
# --- the Dart workspace (the store, the CLI, the renderers)
cd dart
dart pub get
cd packages/alluvial_cli

dart run bin/alluvial.dart list     --store ../../../stories      # every story
dart run bin/alluvial.dart validate --store ../../../stories      # what is wrong
dart run bin/alluvial.dart new my-story --store /tmp/store        # scaffold from the store's own shape
dart run bin/alluvial.dart format   --store ../../../stories      # is the store canonical?
dart run bin/alluvial.dart chart when-harry-met-sally \
      --store ../../../stories --out /tmp/when-harry-met-sally.svg
dart run bin/alluvial.dart chart --out-dir /tmp/charts --store ../../../stories
```

JSON is the default on stdout (`--output text` for prose) because the primary
caller is an agent. Exit codes: `0` fine, `1` the operation failed, `64` the
arguments were unusable. Nothing is written without `--out`/`--out-dir`, `new`,
or `format --apply` — and `format` without `--apply` is a question, not a write.

```bash
# --- the page builder and the site publisher
cd dart/packages/alluvial_cli
dart run bin/alluvial.dart page when-harry-met-sally --store ../../../stories --out /tmp/whms.html
dart run bin/alluvial.dart note when-harry-met-sally --store ../../../stories --out /tmp/whms.md
dart run tool/build_site.dart /path/to/site-clone   # charts + stories.json for staylorx.com

# --- the renderer goldens (a deliberate refresh, never a test side effect)
cd dart/packages/alluvial_render
dart run tool/render_goldens.dart                   # rewrites test/goldens + manifest
dart run tool/parity_report.dart ../../../stories test/goldens
```

Everything is Dart: there is no Python in this repo, and the gate needs no
interpreter on `PATH`.

## The store

`stories/<slug>.yaml`, one file per story, with the schema in `schema/` beside it
and the editing rules in each file's own header comment. The **key** is the
filename and is the handle every verb takes; the **slug** is the story's own
identity, and two files can share one — a two-clock chart is filed as
`<slug>-timechart.yaml` while still naming the film it belongs to. A folder of
these files is the whole collection.

37 stories so far: 32 braids, 5 two-clock charts. The pages built from them are
live at [staylorx.com/movies](https://staylorx.com/stories/27-dresses/).

## Where to read next

- [`backlog/`](backlog/) — the one board for both halves: what the port has
  proven, what it has deliberately not ported, the two real data defects it
  found, and the Python pipeline's own record.
- [`STORY-SCHEMA.md`](STORY-SCHEMA.md) and
  [`STORY-SCHEMA-TIMECHART.md`](STORY-SCHEMA-TIMECHART.md) — the two chart shapes,
  written out for an author.

## Licence

None yet.
