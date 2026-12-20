# AGENTS.md — instructions for agents working in this repo

The alluvial story store — a folder of authored YAML, the Python pipeline that
draws it, and the Dart port that reads, checks, writes and redraws it.

## Reading order

1. The bible compact blob: `~/hermes/projects/dart-flutter-bible/docs/00-compact.md`
   (and the section files beside it). It is the doctrine — this file never
   restates a rule, it points at one.
2. This file — this repo's local wiring; deliberate deviations live in [`DEVIATIONS.md`](DEVIATIONS.md).
3. The board: [`backlog/`](backlog/) — what is built, what is proven, what is
   deliberately absent, and the open questions.

If this file contradicts the bible, the bible wins until changed by proposal.

## What this repo is

Two halves of one thing:

- **`scripts/` + `stories/` + `out/` + `web/`** — the original Python pipeline
  that produced every approved chart, the story store itself, the committed
  SVGs, and the Eleventy publisher. `stories/<key>.yaml` is the source of truth;
  read [`STORY-SCHEMA.md`](STORY-SCHEMA.md) before touching one.
- **`dart/`** — a Dart pub workspace (Topology B) that ports the store, the
  validator, an agent-facing CLI and **both renderers**. Both are byte-identical
  to the Python engine, and byte-identity is the gate. Start at
  [`dart/README.md`](dart/README.md).

## Local wiring

- `cd dart && melos run gate` — the workspace gate: analyze clean, then every
  package's suite. The workspace root is not a package, so `dart test` there
  exits 65; `melos run <task>` is the one entry point (§2.1, §11).
- `python dart/tool/render_reference.py <dir>` + `number_corpus.py <dir>` —
  generate the reference corpus the renderer gate compares against. The Dart
  side SKIPS when it is absent; it never invents a reference. (Spelled `python`,
  not `python3`: the Windows dev host's `python3` is a pyenv-win shim with no
  version selected, so it fails as written; use `python3` on POSIX.)
- `python scripts/stories_yaml.py validate` — the Python-side store gate.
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
