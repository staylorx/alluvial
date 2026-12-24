/// The renderers: a story in, an SVG out — and the page builder that wraps the
/// SVG in a standalone HTML document.
///
/// Two engines live here — the braid chart (time down the page, one lane per
/// strand) and the two-clock chart (as screened beside as it happened) — plus
/// the builder that turns a decoded [Story] into the layout the engine draws.
/// [renderStoryPage] composes the braid (and its colour-blind and mini-map
/// treatments) into one self-contained page, the port of the repo's Python
/// `web/build_page.py`.
///
/// The output is deliberately byte-identical to the Python engine that produced
/// every approved chart: the layout is hand-tuned across a hundred artifacts,
/// so "equivalent output" is not good enough. Every number is printed through
/// [PyNum], which reproduces CPython's rounding.
///
/// **This package presents plain values**: [renderFilmChart] answers a
/// rendered chart, [renderTwoClock] and [renderStoryPage] a string. There is no
/// failure channel — a pure function of a decoded story; asking for the wrong
/// shape is a usage error, decided by the caller.
library;

export 'src/builder/story_chart_builder.dart';
export 'src/engine/palette.dart';
export 'src/engine/ribbon.dart';
export 'src/engine/vertical_renderer.dart';
export 'src/page/rubric_prose.dart';
export 'src/page/story_page.dart';
export 'src/py_json.dart';
export 'src/py_num.dart';
export 'src/spec/chart_spec.dart';
export 'src/twoclock/two_clock_renderer.dart';
