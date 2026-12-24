# Changelog

All notable changes to this project are recorded here.

The format is [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the
project follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html) where
a version applies — the Dart packages under `dart/packages/` carry `0.1.0`
today, and no git tags exist yet.

Open and pending work lives on the `backlog/` board. Decisions — as opposed to
changes — belong here.

## [Unreleased]

### Added

- **The web page builder** (ALL-61): `alluvial page <key> [--out f] [--stdout]`
  builds the story's self-contained chart page — one HTML file with the braid
  inlined three ways (the full chart with clickable beat rows, the same chart in
  colour-blind mode, and a compact pinned mini-map), every beat a real link and
  an article whose *what changes* line is DERIVED from the lane geometry, and the
  story's rubric quoted as text under each beat that earns a category. It is the
  port of the repo's Python `web/build_page.py`; the chart bytes come from the
  same byte-gated renderers `alluvial chart` uses — `renderStoryPage` lives in
  `alluvial_render`, beside the engines it composes, and the engine already
  exposed the layout `laneX` "for pages" — so the page and the SVG cannot
  disagree. The page builder draws a braid only: a two-clock story has no braid,
  so asking for its page is a usage error (exit 64). A story that declares no
  rubric (`hamlet`, `anna-karenina`) carries no rubric text anywhere, the rule the
  store already keeps; the rubrics' wording is quoted verbatim from the draft
  (`romcom-27` today), never paraphrased on the page. `--out-dir <d>` builds a
  page for every braid story (32 today; the 5 timecharts are skipped). Over the
  store, `27-dresses` reproduces the committed `web/27-dresses.html` structure
  exactly — 3 inlined SVGs, 33 clickable beat rows, 22 hit rows, 11 beat
  articles, the full rubric sheet — the only textual differences being the
  store's own `title_block` / `title_notes`, which the page honours over the
  Python demo module's built-in wording.
- **The note ↔ data loop** (ALL-60): `alluvial note <key>` renders a story's
  stored document as an editable Markdown note and reads an edited one back.
  The document is drawn as a cast table and per-beat bullets (`at`, `on screen`,
  `off page`, `entering`/`exiting`, `rubric`, `caption`, `tag`), and the note
  carries a `note_hash` over its editable half — the MD5 of everything after the
  frontmatter — so regenerating a note that has been hand-edited is REFUSED
  rather than clobbered (`--force` overrides; `--promote` writes the edited note
  back into the store through the canonical writer, so the store-format gate
  holds). This is the port of the repo's Python `scripts/story_note.py` /
  `scripts/note_to_json.py`, retargeted from the removed `stories/*.json` store
  at the `stories/*.yaml` store the CLI owns; the guard's contract (md5 of the
  note body, refusal on mismatch, `--force`) is carried from the recovered
  implementation. Free prose (the notes lines and section 5) is never parsed, so
  note-taking cannot break a story, and a story the note cannot round-trip
  losslessly (a hand-tuned `groups` layout, a `blurb`) is SKIPPED with its
  reason rather than written partly. `alluvial note --check` re-derives every
  story through a note and reports any that moved: over the whole store, 32
  stories, 0 differing, 3 skipped (the fields a note does not show). The MD5 is
  implemented in `alluvial_domain` — no new dependency, the boundary gate stays
  as it is — and pinned by the RFC 1321 vectors.
- **Focus mode on the served story pages** (ALL-14): a cast past the braid's
  legible band (6–11 lanes) is now read one strand at a time. `web/build_eleventy.py`
  emits per-strand focus geometry into the site's `stories.json` for any story with
  `n_lanes >= 12` (today only `anna-karenina`), and the story template in
  `taybiz/com_staylorx_www` carries a chips row that keeps one character's strand
  lit while a veil dims the rest. The chart bytes never move: the renderer still
  draws every ribbon ungrouped, and the veil is a SECOND svg that shares the
  chart's `viewBox` and is masked with the strand's own ribbon `d` paths — the
  spotlight is re-derived from the engine (`lane_rows` + `vribbon`) and matches
  the committed SVG path-for-path. Focus is additive page data, so the default,
  mini and Ito embeds and all existing stories' bytes are untouched.
- `chart --variant colour-blind-ito` (ALL-18): the opt-in **Okabe–Ito**
  colour-blind treatment — a SECOND colour-blind mode beside the existing
  `cb_safe`. It is the same treatment (one symbol per strand, a darkness ramp by
  ribbon width) with each strand's fill swapped from its authored colour to an
  Okabe–Ito hue at its rank, so a colour-vision-safe hue carries identity
  *alongside* the symbol, never alone. Implemented first in the Python reference
  (`scripts/alluvial_vlib.py` gains `OKABE_ITO` and a `palette=` seam on
  `cb_style`; `scripts/story_chart.py` gains `ito=`), then ported to Dart
  (`alluvial_render` gains `okabeIto` and `ChartSpec.cbPalette`), and the
  byte-identity reference corpus grew by one `.cb-ito` artifact per braid. The
  gate now holds **133 of 133** reference artifacts byte-identical; the default,
  `colour-blind` and `mini` bytes are untouched, `cb_safe` is unchanged and still
  the default, and Ito is opt-in only.
- The Ito treatment is **wired to the served story pages** (ALL-18, part 2):
  `web/build_eleventy.py` now emits a `<slug>-cb-ito.svg` embed per story and a
  `chart_ito` key the pages consume, and every story page in
  `taybiz/com_staylorx_www` carries a **“colour-blind mode — Okabe–Ito”** toggle
  that redraws the same braid in the palette (both charts share one geometry, so
  the toggle does not shift the layout). The default and mini embeds and their
  bytes are untouched by the toggle. Landing it needed the site to be in sync
  first, so the same drop also republished `50-first-dates` and `about-time`
  (the ALL-40 fixes) and published `anna-karenina` — closing ALL-77.
- `stories/anna-karenina.yaml` (ALL-83): the store's first big-cast braid — 15
  lanes, 11 beats, `expression: novel`, anchored to the novel's eight parts. It
  is the corpus the big-cast strategy needs: ALL-16 decided that a 15+ cast is
  read with **focus mode** (a page-layer treatment), and until a story held 15+
  lanes there was nothing to build or verify that strategy against. No rubric is
  declared, so no beat carries a category.
- `alluvial new <slug> --store <dir>` (ALL-66): scaffolds a story file from the
  store's OWN shape rather than from a pasted template. The body comes from the
  codec and the writer and the header from the store's own authoring block, so a
  scaffold cannot become a second shape in a store whose whole gate is that
  there is only one. The starter story is the smallest the validator accepts —
  two lanes, six beats, one separation — so `new` never writes a file the store
  would refuse, and the store-format gate stays green behind it. It refuses a
  key that already exists: `new` starts a story, it never replaces one.
- `CHANGELOG.md` (this file). The repository had `BACKLOG.md` but no change log.
- The Windows-lane build and standards audit: `BACKLOG.md` gains an
  "Audit — Windows lane build & bible comparison (2026-09-24)" section holding
  every build/analysis finding and every divergence from
  `staylorx/dart-flutter-bible`. Nothing in it was fixed here — the findings are
  recorded so the owner can decide.
- The **melos script contract** in the root manifest (§2.1, §11): `analyze`,
  `test`, `format` and `gate`, so `melos run <task>` is the one entry point CI,
  agents and humans call. The workspace root is not a package, so `dart test`
  there exits 65; `melos run test` is what covers the workspace. A hand-rolled
  `tool/gate.dart` stood in for it for a few hours earlier the same day; it is
  deleted, so there is one entry point again.
- `AGENTS.md` — the bible-first pointer plus this repo's numbered deviations
  register. Re-reading the `dart-flutter-bible` sweep against the doctrine there
  closed two items (no `AGENTS.md`, undeclared error style), turned two into
  recorded exceptions (the non-sembast store, the multi-class files), corrected
  one (the `UnitOfWork` seam sits on the operation, not on the repository
  contract), and surfaced one the audit had missed (no melos script contract).
- A README per package, declaring its error style near the top (§4.9).
- `dart/test/architecture_test.dart` — the `dart_arch_test` boundary gate
  (§2.9): what each package may reach, `lib/src/` reachable only through the
  barrel, and workspace-wide cycle-freedom. It runs inside `melos run test`,
  because the root is a package via `melos: useRootAsPackage`. Verified to fire:
  a deliberately injected cross-package `lib/src/` import fails the suite.

### Changed

- **The Python pipeline is retired; the reference corpus is committed as
  goldens** (ALL-81). The renderer gate compared against a corpus GENERATED at
  test time by the Python engine (`dart/tool/render_reference.py` +
  `number_corpus.py` → `%TEMP%/alluvial-reference`), so deleting Python would
  have evaporated the byte-identity gate. It was frozen first:
  `dart/packages/alluvial_render/test/goldens/` now commits all 133 SVG
  artifacts (32 braids × default, colour-blind, mini, Okabe–Ito + 5 two-clock
  charts), the 32 spec JSONs and `numbers.tsv` (CPython's own rounding, 548
  rows), with a `manifest.json` listing every file, its SHA-256 and the counts.
  `corpus_paths.dart` points the suite at the committed fixture by default (the
  `ALLUVIAL_REFERENCE`, `ALLUVIAL_STORE` and `ALLUVIAL_NUMBERS` overrides are
  kept), a missing or tampered golden FAILS rather than skips, and the manifest
  test checks every store story is covered and none is stale. Refreshing a
  golden is a deliberate `dart run tool/render_goldens.dart` — verified to
  reproduce the frozen Python bytes exactly (SVGs, spec JSON and manifest).
  `scripts/` and `dart/tool/*.py` are gone, and the store schema gate
  (`alluvial validate`) joined `melos run gate`. Every retired script has a
  disposition: `story_chart.py`, `alluvial_vlib.py`, `reorder_chart.py`,
  `rubric27.py` → `alluvial_render` (renderers, builder, rubric prose);
  `stories_yaml.py` → store + validator; `story_note.py`, `note_to_json.py` →
  `alluvial note` (ALL-60); `web/build_page.py` → `alluvial page` (ALL-61);
  `web/build_eleventy.py` → `alluvial_cli/tool/build_site.dart` (verified
  byte-identical against the committed site: 100 charts + `stories.json`);
  `dart/tool/render_reference.py` → `alluvial_render/tool/render_goldens.dart`;
  `dart/tool/number_corpus.py` retired with its output frozen as the fixture;
  `verify_stories.py`'s schema checks live in the Dart validator, and its
  text-collision sweep is out of scope because a chart's bytes are golden-gated;
  the legacy authored demos (`alluvial_np2.py`, `alluvial_vertical.py`,
  `dresses27_vertical.py`, `fellowship_alluvial.py`, `fellowship_vertical.py`,
  `normal_people_alluvial.py`) are out of scope — their outputs sit in `out/`
  and the store owns the charts now. The docs and all 37 story headers name the
  Dart commands only.

- **`out/notes/*.md` are the notes the loop writes** (ALL-79): the committed
  notes were films-era artifacts — no `rubric:` row, `chart_path: /movies/…`,
  `data_source:` pointing at the removed `stories/*.json` store, and no
  `note_hash` (so the guard refused to touch them). All 29 notes the loop can
  carry are REGENERATED from `stories/*.yaml` through `alluvial note --out-dir
  out/notes --force` (the guard's documented override for a pre-guard note):
  every one now carries `rubric: romcom-27` beside its score, the `/stories/`
  path, and its `note_hash` over the body. `out/notes/27-dresses.md` is REMOVED,
  not patched: the story's eleven beats carry a hand-tuned `groups` layout, so
  the note loop refuses it by design (ALL-60 — edit the store directly), and the
  committed note was in any case wrong (it showed an empty `on screen` for every
  beat because it predated `groups`), so its directory now holds exactly what
  the loop emits. An `alluvial_cli` test regenerates every note into a scratch
  dir and byte-compares it with `out/notes/`, so a stale note fails the gate
  instead of sitting there.
- The braid **lane ceiling is 16**, raised from 8 (ALL-83). The chart's own
  legible band is 6–11 lanes; above it a cast is read with **focus mode** on the
  page, so the store now HOLDS the whole cast rather than folding the remainder
  into a shared lane. It is one constant per side — `schema/story.schema.json`
  (`chars.maxItems`), `scripts/verify_stories.py` (`MAX_LANES`) and the Dart
  `maxBraidLanes` — and the store's largest cast is the new `anna-karenina` (15
  lanes). The renderers needed no change: 15–16 lanes draw with no lane overlap
  and no off-canvas text, so only the ceiling moved.
- The Dart SDK floor is now `>=3.12.0 <4.0.0` in every `pubspec.yaml` (root and
  all seven members), raised from `>=3.10.0`. `dart_arch_test` — the boundary gate
  §2.9 mandates — requires `sdk: ^3.11.0`, so the old floor could not resolve the
  gate the doctrine itself names. The bible settled that in our favour: the SDK
  constraint is a **floor, not a pin** (§2, `dart-flutter-bible@4f5ab2e`), the
  baseline is 3.12 today, a member may declare a higher one, and a **raised floor
  is not a deviation**. The `DEVIATIONS.md` entry for the old floor is therefore
  retired — by a doctrine change, not a fix.

- `alluvial format` now COMPARES before it writes (ALL-47, part 1). The dry run
  used to report `would-write` for every story that merely validated, which
  cannot answer "is this store canonical?", and the store is hand-authored, so
  nothing else stopped a hand-edit from drifting it into a second shape. It now
  puts the intended bytes in hand and compares them with the stored bytes:
  `canonical` when nothing would change, `would-write` and a non-zero exit when
  a story has drifted. The two byte-level questions live on `StoryDatasource` —
  `canonicalText` (what a write would put there) and `storedText` (what is there
  now) — because only the store can see bytes; the repository contract is
  unchanged. Both adapters are held to it by a new shared datasource contract
  suite. A `store-format` melos task joins `analyze` and `test` under
  `melos run gate`, verified to fail on an injected drift rather than pass
  vacuously.
- A bulk `format --apply` is now ONE UNIT OF WORK (ALL-47, part 2). The writes
  were a loop of single saves, so a failure partway — disk full, permissions —
  left the store **half-formatted**, and the store is the product. They are now
  buffered with their intended bytes in hand and committed together through a
  `UnitOfWork`, a required constructor dependency on the operation (§5.5) with
  the repository contract left plain. The folder store cannot roll back, so it
  is wired with `bufferingUnitOfWork`, which captures each key's previous text
  and puts it back if a write fails (§5.6); the composition root is where that
  choice is stated, and `noOpUnitOfWork` is the honest alternative for a store
  that cannot do better. The tests assert both: that a batch failing on its
  second write leaves the store **exactly as it was**, and that the no-op unit
  leaves the half-write precisely so the contrast is not a claim but a fact.
- `stories/the-tao-of-steve.yaml` dropped an explicit `score: null`. The new
  compare found it: it is the one file in 36 the canonical writer would have
  written differently. A null score is already absent to the model and
  `score_note` carries the author's meaning, so nothing moved — but it is
  exactly the hand-edit drift the store had no gate against.
- The backlog board was triaged 2026-11-27. It had been seeded by pouring both
  retired `BACKLOG.md` files into tasks, so most entries were captured state,
  rules or proofs rather than work: 38 tasks were archived (12 already true in
  the tree, 26 were notes), the proof and defect content was restored to
  `backlog/docs/dart/what-is-proven` (doc-16) and `…/real-defects-…` (doc-17), a
  new `…/design-rules` doc (doc-18) holds the rules that had no other home, and
  the duplicate tickets were folded (the Windows render gate → ALL-32, the two
  data defects → ALL-40). The open queue is now 33 items, labelled `defect` /
  `data` / `deviation` / `feature` / `refactor` / `site`.
- The Dart tree is `dart format`-clean (two files reformatted), and both READMEs
  point at `melos run gate` instead of a root `dart test` that cannot work.
- `dart test` at the workspace root now works: the boundary gate gives the root
  a `test/` directory of its own, so the two stale Known-issues entries about it
  exiting 65 and about `dart format` are gone.
- The render gates carry no `/tmp/...` literals (§6). The corpus paths live in
  one place — `alluvial_render/test/corpus_paths.dart` — built from
  `Directory.systemTemp` plus `package:path`, and both Python generators write to
  the same default, so `python3 dart/tool/render_reference.py` with no argument
  plus `dart test` is the whole gate on any platform. Verified running, not
  skipping.
- Every package barrel now declares what a caller receives: **FP-style tuples**
  by default, plain values for the renderer (an SVG string) and the CLI (an exit
  code — it is the ring).

### Fixed

- The story page honors a null rubric (ALL-78). The SERVED page already did:
  on the live site `hamlet` (a play) reads "A play · 13 beats · 8 lanes" with no
  score, carries no rubric sheet, and renders its acts-and-scenes anchors — the
  rubricsheet, the score and the per-beat lines are guarded by the site
  template's `{% if story.rubric %}` / `{% if story.score %}`, landed with the
  `/stories/` rename as the item anticipated. Two writers in THIS repo still
  minted the romcom rubric for a story that declares none: `web/build_eleventy.py`'s
  default blurb ("Each beat names the rubric category its shape belongs to…"),
  which the site page prints for any ungraded story without its own `blurb`, and
  the standalone page's kicker, which promised "the rubric text under it is the
  rubric's own wording" with no rubric under the beats. Both now follow the
  story's DECLARED rubric (`rubric_for` / `rubricId`). The guard is latent — every
  ungraded story carries its own `blurb`, and the standalone page is not the
  served template — so nothing served moves: regenerating `stories.json` and all
  64 chart embeds is byte-identical to the committed site, and the page builder's
  `27-dresses` output is unchanged (the graded kicker text is byte-for-byte the
  same).
- The `alluvial timeline` view now exposes a two-clock story's second clock
  (ALL-65). Every scene already carries `happened` — its position in the order
  things really happened — beside its told position, and `show` served it, but
  the `timeline` verb dropped it, so the crossings that ARE the point of a
  two-clock chart (the film's cuts between its two lives) were invisible. The
  `TimelineBeat` model now carries `happenedAt`; the JSON face adds `happened`
  on any beat that has one (the same key `show` uses) and the text face prints
  `  (happened N)` beside the told position. A braid story is unchanged — its
  beats have no second clock, so both the key and the suffix are absent.
- The Dart builder printed the rubric note — "Each beat names the rubric category
  its shape belongs to." — for any story without `title_notes`, where the Python
  reference prints it only for a story that **declares a rubric**. Every braid in
  the store declared one, so the byte-identity gate never saw the divergence;
  `anna-karenina` (ungraded) is the first story with no rubric and no
  `title_notes`, and it exposed one extra title line and 26px of height. The
  builder now mirrors the reference's `rubric_for` guard, and the gate is green
  again — 101 of 101 reference artifacts.
- Line endings are pinned to LF (`* text=auto eol=lf`). The store's byte-identity
  gate compares the writer's LF output with the stored bytes, so a CRLF checkout
  (this host's `core.autocrlf=true`) made `format` report `would-write` for every
  story and the `store-format` gate fail for a reason that had nothing to do with
  the content. The committed blobs were already LF; the attribute keeps the
  working tree LF too.
- All 36 story headers spelled the store's own validate command `python3`, which
  does not run on the Windows dev host. ALL-35 fixed the README and AGENTS.md but
  read them as the only places the interpreter was spelled — the header of every
  story file carried the same command, and it is the same documented-command
  defect. Corrected to `python` in all 36 (and in the template `new` copies, so a
  scaffold matches its neighbours). The header is opaque to the writer, so the
  store's bytes are otherwise unmoved and the store-format gate stayed green.
- The `alluvial_render` byte-identity gate now runs and passes. Three harness
  defects had made it unreliable: the parity test rebuilt file keys with a
  POSIX-only `split('/')` (so on Windows it compared nothing and failed only on
  a hardcoded count), the number-corpus test hard-failed when its generated
  fixture was absent instead of skipping, and the count assertion was stale at
  `95`. The keys now use the URI's last path segment, both tests skip when the
  corpus is absent, and the expectation is counted against the corpus — so the
  gate can neither go stale nor pass vacuously. **98 of 98 reference artifacts
  are byte-identical**, and `dart test` is green across the workspace.
- `hamlet` reproduces the Python engine. The Dart builder hardcoded the film
  subtitle ("Time runs down the page") for every form; it now follows the
  story's `expression` exactly as the reference does, so a play is anchored to
  its acts and scenes, not minutes. The last two divergent artifacts are gone.
- The reference-corpus generators (`dart/tool/render_reference.py`,
  `dart/tool/number_corpus.py`) open their outputs with `newline=""`, so a
  corpus is LF-clean on any platform.
- Two content defects the validator had been reporting are fixed, and
  **`validate` is now clean: 0 of 36 invalid.** They were two different
  authoring errors, both the same confusion — using `enter` / `stubs`, which
  mean *first* and *last* appearance, to express a mid-story departure:
  - `50-first-dates` marked henry `stubs` when Lucy lets him go and `enter` when
    he comes back on the boat. Henry never leaves the story — he stands in every
    beat — so both marks were false. Removed. The chart loses a phantom
    "new lanes ▸ Henry" banner and a spurious exit stub, and is 24 px shorter.
  - `about-time` marked dad `stubs` on "THE THIRD CHILD", a beat he does not
    stand in (he is dead by then). Moved to "THE LAST TRIP", his last present
    beat, so his exit stub is now actually drawn at the scene that is his
    goodbye — the Python engine had been silently dropping it.
  - Both edits change the rendered SVG, and the Python and Dart engines still
    agree byte for byte: 98 of 98.
  - Not expressible, so not "fixed": a character who leaves and returns mid-story
    has no schema support. The prose (`cap` / `tag`) carries it. Recorded here
    rather than invented in the data.
- `format --apply` no longer refuses those two stories, so all 36 write.

### Known issues

- `dart_arch_test` (the tool §2.9 names for the boundary gate) pins
  `analyzer: ">=9.0.0 <12.0.0"`, so the workspace's **dev** analyzer moves from
  14.3.0 to 11.0.0 and `test` from 1.32.0 to 1.31.1. Dev-only — `dart analyze`
  is the SDK's own analyzer and is unaffected. The tool also requires
  `sdk: ^3.11.0`: the floor was raised to `>=3.12.0` for it, and the deviation
  entry retired, because bible §2 now makes the SDK constraint a floor rather
  than a pin (§2, `dart-flutter-bible@4f5ab2e`).
- `alluvial format` in dry-run mode is not a dry run of anything: it reports
  `would-write` for every story that merely *validates*, without ever comparing
  bytes, and `--apply` calls `SaveStory` on all 36 unconditionally — so it
  rewrites the whole store (all 36 files, only the two above differing) even when
  nothing would change. Same code and same fix as ALL-47.

## [0.1.0] — 2026-09-11

The state of the repository as its own records describe it. The date is the last
change recorded in `BACKLOG.md` / the git log; the version is what the Dart
packages declare.

### Added

- The Dart story store and CLI as a pub workspace (`dart/`): domain entities,
  use cases, two repository adapters (folder-of-YAML and in-memory) behind one
  contract suite, a validator, an agent-facing `alluvial` CLI, and both
  renderers — the braid chart and the two-clock chart.
- The `expression` field on a story (`film` by default, else `play`, `novel`,
  `series`, `short story`, `essay`, `poem`, `song`, `musical`), with `rubric` as
  a first-class field beside it. A story that declares no rubric is never
  assumed to be graded.
- `stories/hamlet.yaml` — the first non-film in the store: 13 beats, 8 lanes,
  every beat anchored to an act and scene.

### Fixed

- `web/build_eleventy.py` discovered stories by globbing `stories/*.json` after
  the superseded JSON store was removed, so it published **0 films** and
  reported success; discovery now goes through the store's own API.
- `scripts/verify_stories.py`'s batch sweep globbed the same pattern and exited
  0 over an empty set; it now sweeps the store's own slug list (36 braids +
  5 timecharts).
- Grading was store-wide rather than per-story: 27 Dresses' beat map was the
  fallback for every beat that omitted its categories, so an ungraded story
  silently acquired romcom commentary. The rubric is now declared per story.
