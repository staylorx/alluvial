# AGENTS.md — instructions for agents working in this repo

The alluvial story store — a folder of authored YAML, and the Dart workspace
that reads, checks, writes and redraws it.

## Reading order

1. The bible compact blob: `~/hermes/projects/dart-flutter-bible/docs/00-compact.md`
   (and the section files beside it). It is the doctrine — this file never
   restates a rule, it points at one.
2. This file — this repo's local wiring; deliberate deviations live in [`DEVIATIONS.md`](DEVIATIONS.md).
3. The board: [`backlog/`](backlog/) — what is built, what is proven, what is
   deliberately absent, and the open questions.

If this file contradicts the bible, the bible wins until changed by proposal.

## What this repo is

- **`stories/` + `out/` + `web/`** — the story store itself and its committed
  artifacts. `stories/<key>.yaml` is the source of truth; read
  [`STORY-SCHEMA.md`](STORY-SCHEMA.md) before touching one.
- **`dart/`** — a Dart pub workspace (Topology B) that owns the whole pipeline:
  the store, the validator, an agent-facing CLI, **both renderers**, the page
  builder, the site publisher and the renderer goldens. There is no Python in
  this repo (ALL-81); the original Python pipeline is retired, and its approved
  output is frozen as the committed goldens the renderers must reproduce byte
  for byte. Start at [`dart/README.md`](dart/README.md).

## Local wiring

- `cd dart && dart run melos run gate` — the workspace gate: analyze clean, the
  store canonical (`store-format`), the store schema-valid (`validate`), then
  every package's suite. `melos` is not on `PATH`; call it through `dart run`.
  The workspace root is not a package, so `dart test` there exits 65;
  `melos run <task>` is the one entry point (§2.1, §11).
- The reference goldens are COMMITTED at
  `dart/packages/alluvial_render/test/goldens/` (SVGs + spec JSON +
  `numbers.tsv` + `manifest.json`), and the suites read them by default — no
  interpreter, no generation step, no skip when a file is missing (a broken
  checkout fails). `numbers.tsv` records CPython's own formatting and is frozen;
  it is never regenerated. Refreshing a golden is a deliberate act:
  `cd dart/packages/alluvial_render && dart run tool/render_goldens.dart`
  rewrites the SVGs, spec JSON and manifest from the Dart renderers and the diff
  of the goldens is the review. `ALLUVIAL_REFERENCE`, `ALLUVIAL_STORE` and
  `ALLUVIAL_NUMBERS` still point the suites at another corpus, store or fixture.
- `cd dart/packages/alluvial_cli && dart run tool/build_site.dart <site-clone>`
  — emit the staylorx.com charts and `stories.json` (the port of the retired
  `web/build_eleventy.py`; byte-identical for the same store).
- Never `git add -A` here: a parallel session can leave unrelated edits in the
  tree. Stage by path.

## Error style

Every package declares it in its barrel doc comment and its README (§4.9). The
default in this repo is **FP-style tuples**, and the deviations from it are:

- `alluvial_domain` — presents **FP-style tuples**: repository calls answer
  `Future<Either<DomainFailure, T>>`; the datasource seam answers the unrun
  `TaskEither<DatasourceFailure, T>`. No exceptions on the seam.
- `alluvial_usecases` — **FP-style tuples**: `Future<Either<DomainFailure, T>>`.
- `alluvial_store_yaml`, `alluvial_store_memory` — **FP-style tuples**, through
  the shared orchestration: `Future<Either<DomainFailure, T>>`.
- `alluvial_render` — **plain values**: an SVG string (or a rendered-chart
  record). It is a pure function of a decoded story and has no failure channel;
  a caller that asks for the wrong shape is a usage error.
- `alluvial_cli` — **plain values**: `Future<int>`, an exit code. It is the
  composition root and therefore the ring — the one place arguments exceptions
  are caught (§4.8).
- `alluvial_testing` — not a seam; it carries the contract suite every store
  adapter must pass.

## Deviations

Deliberate doctrine deviations from the Dart/Flutter Bible live in this repo's own
[`DEVIATIONS.md`](DEVIATIONS.md) — that file is the record, and this one only points at it
(bible §1.3 D.R.Y.). The file is optional: an entry is a *stated and accepted* exception,
and a divergence we can fix is a queue item, never an entry there.
