# alluvial (Dart)

The story store and its CLI, as a Dart pub workspace. One file per story in a
folder is the repository; the CLI reads it, checks it, and writes it back.

**Read the board first** (`../backlog/`) — it holds what is built, what is proven, what is
deliberately absent, and the open questions.

## Layout

| Path | What |
|---|---|
| `packages/alluvial_domain/` | The three entities (characters, beats, appearances), the failures, the contracts, the codec, the validator, the shared repository orchestration. |
| `packages/alluvial_usecases/` | The application layer: list, load, save, validate, timeline, round-trip. |
| `packages/alluvial_store_yaml/` | The folder-of-YAML store: the datasource, the writer, and the emission tool. |
| `packages/alluvial_store_memory/` | The in-memory store, for tests and dry runs. |
| `packages/alluvial_testing/` | The repository contract suite every store adapter must pass. |
| `packages/alluvial_render/` | The SVG engines: the braid chart, the two-clock chart, and the builder that lays a story out — plus the page builder that wraps the braid in one self-contained HTML page. |
| `packages/alluvial_cli/` | The command line and the `alluvial` binary. |

## Running

```bash
dart pub get                                  # from this directory (the workspace root)

# THE gate: analyze clean, then every package's suite, in one command. The
# workspace root is not a package with a test/ of its own, so `dart test` here
# exits 65 — `melos run gate` is what runs the whole workspace (§2.1: melos is
# the script contract, one entry point for CI, agents and humans).
melos run gate
melos run analyze          # analyze alone; must report nothing
melos run format           # the tree stays formatted

# against a store (the store lives at the repo root; this is packages/alluvial_cli)
cd packages/alluvial_cli
dart run bin/alluvial.dart list --store ../../../stories
dart run bin/alluvial.dart timeline when-harry-met-sally --store ../../../stories --output text
dart run bin/alluvial.dart chart when-harry-met-sally --store ../../../stories --out /tmp/whms.svg
dart run bin/alluvial.dart note when-harry-met-sally --store ../../../stories --out /tmp/whms.md
dart run bin/alluvial.dart page when-harry-met-sally --store ../../../stories --out /tmp/whms.html
dart run bin/alluvial.dart chart --out-dir /tmp/charts --store ../../../stories

# the artifact an agent drives (tens of ms a call, not a compile each time)
cd ../.. && dart build cli -t packages/alluvial_cli/bin/alluvial.dart -o build/cli
```

## Measure the writer

```bash
cd packages/alluvial_store_yaml
dart run tool/emission_report.dart <store-dir>        # byte-identity + content stability
dart run tool/emission_report.dart <store-dir> <key>  # one story's emitted text, to diff
```

## Prove the renderer

Both renderers are byte-identical to the retired Python engine that produced
every approved chart, and the gate is that output FROZEN as committed goldens
(ALL-81) — `test/goldens/`, read by the suite with no interpreter and no
generation step:

```bash
cd packages/alluvial_render
dart test                                           # runs both gates on the goldens
dart run tool/render_goldens.dart                   # deliberate refresh: rewrites test/goldens + manifest
dart run tool/parity_report.dart <store-dir> <goldens-dir>
```

Set `ALLUVIAL_REFERENCE`, `ALLUVIAL_STORE` and `ALLUVIAL_NUMBERS` to point the
suites at another corpus, store, or number fixture. With none set, the corpus is
`test/goldens/` beside the suite and the store is the repo's `stories/` three
levels up. No path is a `/tmp/...` literal — §6's pitfall, and the reason a
Windows run used to find nothing. The fixture is committed, so a missing file or
a tampered golden FAILS the gate (the manifest hashes every file) rather than
skipping it.

`numbers.tsv` records CPython's own formatting (round half to even, `repr`,
fixed decimals) for every value the layout formats; it is frozen and never
regenerated. `render_goldens.dart` rewrites the SVGs, spec JSON and manifest
from the Dart renderers — today it reproduces the frozen Python bytes exactly —
and its diff is the review when a chart change is approved.

The corpus holds each braid story four ways (default, colour-blind, mini, and
the opt-in Okabe–Ito colour-blind — what the site embeds) plus every two-clock
chart, and the spec JSON beside each default so a mismatch is traceable to the
builder (layout) or the engine (markup).

The site publisher is the sibling tool: `dart run tool/build_site.dart
<site-clone>` from `packages/alluvial_cli` writes the staylorx.com charts and
`stories.json` (the port of the retired Python `web/build_eleventy.py`).

The doctrine (clean architecture, fpdart, testing) lives in
`~/hermes/projects/dart-flutter-bible` — this package follows it and does not
restate it.
