---
id: ALL-18
title: 'Optional: Okabe–Ito palette swap as a second colour-blind mode'
status: Done
assignee: []
created_date: '2026-11-08T18:51:00Z'
updated_date: '2026-12-20T10:11:00Z'
labels:
  - feature
dependencies: []
ordinal: 18000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
Optional: Okabe–Ito palette swap as a second colour-blind mode.
<!-- SECTION:DESCRIPTION:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
DONE 2026-12-20 (card t_f9fe975f): shipped the opt-in Okabe-Ito colour-blind mode as a THIRD chart treatment.

Design (accepted option A, peer ruling): the new mode is the existing `cb_safe` treatment (one sparse symbol per strand + a darkness ramp by ribbon width) with each strand's fill swapped from its authored colour to an Okabe-Ito hue at its rank, so a colour-vision-safe hue carries identity ALONGSIDE the symbol, never alone. `cb_safe` is unchanged and remains the default; Ito is opt-in only. This keeps the byte-identity gate intact and does not contradict the recorded rule that darkness derives from ribbon width (doc-18) - the hue is layered UNDER it. It also sidesteps the 8-palette-vs-15-lane collision (`stories/anna-karenina.yaml`) because the symbol still disambiguates lanes past the palette length of eight.

Landed, both engines:
- Python reference: `scripts/alluvial_vlib.py` gains `OKABE_ITO` and a `palette=` seam on `cb_style`; `scripts/story_chart.py` gains `ito=` on `spec_for` / `render` (rowmark prefix `itochart`, pattern prefix `-ito`).
- Dart port: `alluvial_render` gains `okabeIto` (palette.dart), `ColourBlindStyle.fillColour`, `ChartSpec.cbPalette`, and `ito=` on `buildChartSpec` / `renderFilmChart`; the CLI chart verb gains `--variant colour-blind-ito`.
- Reference corpus: `dart/tool/render_reference.py` emits `<slug>.cb-ito.svg`; `parity_test.dart` compares it.

Evidence:
- `melos run gate`: green (analyze clean, store-format clean, every suite passes).
- `dart format --output=none --set-exit-if-changed .`: clean (0 changed).
- Byte-identity gate: 133 of 133 reference artifacts identical (was 101; +32 `.cb-ito`), counted against the corpus. Regenerated corpus vs pre-change corpus: 0 differences outside the new files, so default / colour-blind / mini bytes are untouched.
- `python scripts/stories_yaml.py validate`: 37 valid, 0 invalid.
- End-to-end: `alluvial chart 27-dresses --variant colour-blind-ito` is byte-identical to the Python corpus artifact.

Out of reach here (named follow-up, no page release cut): the served story PAGES live in the separate site repo `taybiz/com_staylorx_www`, not cloned on this box, and those pages embed no colour-blind SVG at all today (`web/build_eleventy.py` writes only the default and mini embeds). An Ito toggle on the served pages is therefore a new served-page feature, not a wiring change to an existing toggle.
<!-- SECTION:NOTES:END -->

## Comments

<!-- COMMENTS:BEGIN -->
created: 2026-12-20T10:11:00Z

---

PART 2 SHIPPED 2026-12-20 (card t_f9fe975f): the Ito mode is now wired to the served story pages.

---
<!-- COMMENTS:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Shipped - the opt-in Okabe-Ito colour-blind mode (third treatment) is live in both engines; byte-identity gate 133/133.
<!-- SECTION:FINAL_SUMMARY:END -->
