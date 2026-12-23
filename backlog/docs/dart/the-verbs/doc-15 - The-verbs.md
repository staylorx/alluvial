---
id: doc-15
title: The verbs
created_date: '2026-11-08T18:54:00Z'
updated_date: '2026-12-23T16:38:50Z'
type: other
---
## The verbs

`alluvial <verb> --store <dir> [--output json|text]`, JSON on stdout by default
because the primary caller is an agent.

| Verb | Does |
|---|---|
| `list` | every story, summarised, with its key, shape, counts, and any decode problem |
| `show <key>` | one story: `chars`, `beats`, `appearances` as separate collections |
| `validate [key...]` | the schema and authored limits; exit 1 if any story has an error |
| `timeline <key>` | beat by beat: parties in sequence, who is off page, and — for a two-clock story — each beat's second clock (`happened`) beside its told position |
| `roundtrip [key...]` | read → encode → decode and report what moved, per story |
| `format [key...] [--apply]` | write the canonical form; dry run unless `--apply`; refuses a story with errors |
| `chart <key> [--out f] [--svg]` | draw the story as an SVG, or `--out-dir <d>` for every story in the store |
| `note <key> [--out f] [--stdout] [--promote] [--force]` | render the story as an editable Markdown note carrying a `note_hash` guard; `--promote` writes an edited note back into the store |
| `note --check` / `note --out-dir <d>` | re-derive every story through a note and report what moved, or write a note for every story |
| `page <key> [--out f] [--stdout]` | build the self-contained chart page: the braid inlined with its colour-blind face and the mini-map, every beat a link, the rubric quoted as text; `--out-dir <d>` for every braid story |
| `version` | what is running, as JSON |

`chart` takes `--variant braid\|colour-blind\|colour-blind-ito\|mini\|two-clock`. The
renderer picks itself from the story's shape: a two-clock story has no braid to
draw and a braid story has no second clock, so asking for the wrong one is a usage
error (exit 64) rather than a silently empty chart. `colour-blind-ito` is the
opt-in Okabe–Ito treatment: the same symbols and darkness ramp as `colour-blind`,
with each strand's fill swapped to a colour-vision-safe hue at its rank.
Nothing is written without `--out`/`--out-dir`.

Exit codes: `0` fine, `1` the operation failed but the arguments were fine, `64`
the arguments were not usable (including an unknown verb or a missing `--store`).
