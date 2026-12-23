import 'package:alluvial_domain/alluvial_domain.dart';

import '../builder/story_chart_builder.dart';
import '../spec/chart_spec.dart';
import 'rubric_prose.dart';

/// Build the self-contained chart page for [story]: one HTML document, the
/// diagram inlined three ways — the full braid, its colour-blind treatment and
/// the pinned mini-map — every beat a real link, and the story's rubric quoted
/// as text when it declares one.
///
/// This is the port of the repo's Python `web/build_page.py`. Inline SVG is the
/// whole trick: because it is inline rather than an `<img>`, every beat row is a
/// real DOM node, so it can be a link, take a hover state, be focusable from the
/// keyboard, and be highlighted by page CSS while you read. There is no build
/// step, no CDN, no framework and no font to fetch.
///
/// Relationship changes are DERIVED from the lane geometry, never authored: each
/// beat's lane gaps are compared with the previous beat's, and what moved is
/// reported.
///
/// A page is built only from a braid. A two-clock story has no braid to draw, so
/// asking for one is a usage error the caller decides — like [renderFilmChart],
/// this is a pure function of a decoded story with no failure channel.
String renderStoryPage(Story story) {
  final full = renderFilmChart(story);
  final cb = renderFilmChart(story, cb: true);
  final mini = renderFilmChart(story, mini: true);

  final spec = full.spec;
  final rows = laneRows(spec);
  final hitsFull = _overlay(
    spec.columns,
    spec.ys,
    full.height,
    spec.beatHitHalf,
  );
  final hitsMini = _overlay(
    mini.spec.columns,
    mini.spec.ys,
    mini.height,
    mini.spec.beatHitHalf,
  );

  final categories = rubricProse[story.rubricId];
  final articles = _articles(story, spec, rows, categories);
  final rubricSheet = categories == null ? '' : _rubricSheet(categories);

  // The kicker promises the rubric line only when the story DECLARES a rubric: an
  // ungraded story carries no rubric text under its beats, so the sentence is
  // dropped rather than asserted (ALL-78).
  final kicker = categories == null
      ? '''      <p class="kicker" style="margin-bottom:1.4rem">each beat below is a link target &mdash;
        the <em>what changes</em> line is computed from the lane geometry.</p>'''
      : '''      <p class="kicker" style="margin-bottom:1.4rem">each beat below is a link target &mdash;
        the <em>what changes</em> line is computed from the lane geometry, and the rubric
        text under it is the rubric's own wording</p>''';

  return '''<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${_esc(story.title)} &mdash; a braid you can click</title>
<style>
  :root { --ink:#22201d; --mut:#7d7568; --faint:#b3aa9d; --rule:#ded7cb;
           --bg:#faf7f2; --accent:#1b57c4; --tag:#8a6a1f; }
  * { box-sizing:border-box; }
  html { scroll-behavior:smooth; }
  body { margin:0; background:var(--bg); color:var(--ink);
          font:15px/1.6 ui-monospace, SFMono-Regular, "SF Mono", Menlo, Consolas, monospace; }
  .wrap { max-width:1180px; margin:0 auto; padding:2.2rem 1.4rem 5rem; }
  header h1 { font-weight:700; font-size:1.5rem; letter-spacing:.02em; margin:0 0 .4rem; }
  header p { color:var(--mut); margin:0 0 1.6rem; max-width:62ch; }
  .chart { display:block; width:100%; height:auto; }
  .cbtoggle { position:absolute; opacity:0; pointer-events:none; }
  .cbtoggle + label { display:inline-block; cursor:pointer; margin:0 0 1rem;
      border:1px solid var(--rule); border-radius:999px; padding:.3rem .8rem;
      color:var(--mut); font-size:.8rem; user-select:none; }
  .cbtoggle:focus-visible + label { outline:2px solid var(--accent); outline-offset:2px; }
  .cbtoggle:checked + label { border-color:var(--accent); color:var(--accent); }
  .cb-on { display:none; }
  .cbtoggle:checked ~ .charts .cb-off { display:none; }
  .cbtoggle:checked ~ .charts .cb-on { display:block; }
  .chartwrap { position:relative; }
  .row-hit { position:absolute; left:0; right:0; display:block; border-radius:6px;
              transition:background .12s ease; }
  .row-hit:hover, .row-hit:focus-visible { background:rgba(27,87,196,.09); outline:none; }
  .row-hit:focus-visible { outline:2px solid var(--accent); outline-offset:-2px; }
  .sr { position:absolute; width:1px; height:1px; overflow:hidden;
         clip-path:inset(50%); white-space:nowrap; }
  .hit { transition:fill .12s ease; }
  .beat-link:hover .hit, .beat-link:focus-visible .hit { fill:rgba(27,87,196,.10); }
  .beat-link:focus { outline:none; }
  .beat-link:focus-visible { outline:2px solid var(--accent); outline-offset:-2px; }
  .rowmark.active { fill:rgba(138,106,31,.13); }
  .reading { position:relative; margin-top:2.5rem; border-top:1px solid var(--rule);
              padding-top:1.5rem; }
  .map { position:sticky; top:0; z-index:5; background:var(--bg); padding:.5rem 0 .4rem;
          border-bottom:1px solid var(--rule); margin:0 0 1rem; }
  .beats { max-width:74ch; }
  .map p { color:var(--faint); font-size:.72rem; letter-spacing:.08em; text-transform:uppercase;
            margin:0 0 .5rem; }
  .map svg { display:block; width:100%; height:auto; }
  article { scroll-margin-top:250px; padding-bottom:2.2rem; margin-bottom:2.2rem;
             border-bottom:1px dotted var(--rule); }
  article:last-child { border-bottom:0; }
  .kicker { color:var(--faint); font-size:.75rem; letter-spacing:.1em; text-transform:uppercase;
             margin:0 0 .3rem; }
  article h2 { font-size:1.05rem; margin:0 0 .5rem; font-weight:700; }
  .struct { color:var(--mut); font-size:.85rem; margin:0 0 .3rem; }
  .tag { color:var(--tag); font-size:.8rem; font-weight:700; margin:0 0 1rem; }
  .rubricline { font-size:.84rem; color:#433f39; margin:.4rem 0 0; max-width:74ch; }
  .rpts { color:var(--tag); font-weight:700; }
  .rubricsheet { margin:3.4rem 0 0; padding-top:1.4rem; border-top:1px solid var(--rule); }
  .rubricsheet h2 { font-size:1.05rem; margin:0 0 .8rem; }
  .rquote { font-style:italic; color:#433f39; margin:0 0 1rem; max-width:74ch; font-size:.88rem; }
  .rframe { color:#433f39; margin:0 0 .8rem; max-width:74ch; font-size:.88rem; }
  .rcats { margin:1rem 0 .8rem; }
  .rcats dt { font-weight:700; font-size:.9rem; margin:.9rem 0 .15rem; }
  .rcats dd { margin:0; color:#433f39; max-width:74ch; font-size:.86rem; }
  .rsrc { color:var(--mut); font-size:.78rem; margin:1.2rem 0 0; max-width:74ch; }
  .back { margin:0; font-size:.78rem; }
  .back a, a { color:var(--accent); }
  /* Phones: fit-to-width renders the chart's captions at ~6px, so give it a
     readable width and let it pan sideways. */
  @media (max-width:820px) {
    .map { display:none; }
    article { scroll-margin-top:12px; }
    .chartwrap { overflow-x:auto; -webkit-overflow-scrolling:touch; }
    .chartwrap svg.chart { width:820px; max-width:none; }
    .chartwrap .row-hit { right:auto; width:820px; }
  }
</style>
</head>
<body>
<div class="wrap">
  <header>
    <h1>${_esc(story.title)} &mdash; the braid, on the web</h1>
    <p>One static page. The diagram is inline SVG, so every beat row is a link: click a
       beat and you jump to it below. Scroll on; the map docks at the top and follows you.
       Nothing here needs a server, a build step, or a CDN.</p>
  </header>

  <input type="checkbox" id="cb" class="cbtoggle" autocomplete="off">
  <label for="cb">colour-blind mode &mdash; symbols + darkness</label>
  <div class="charts">
    <div class="cb-off"><div class="chartwrap">${full.svg}
        $hitsFull</div></div>
    <div class="cb-on"><div class="chartwrap">${cb.svg}</div></div>
  </div>

  <section class="reading">
    <div class="map">
      <p>the map</p>
      <div class="chartwrap">${mini.svg}
        $hitsMini</div>
    </div>
    <div class="beats">
$kicker
$articles
    </div>
$rubricSheet  </section>
</div>

<script>
(function () {
  var cb = document.getElementById('cb');
  try { cb.checked = localStorage.getItem('cb') === '1'; } catch (e) {}
  cb.addEventListener('change', function () {
    try { localStorage.setItem('cb', cb.checked ? '1' : '0'); } catch (e) {}
  });

  // highlight the beat you are reading, on both the full chart and the map
  var marks = document.querySelectorAll('.rowmark');
  function setActive(n) {
    marks.forEach(function (m) { m.classList.remove('active'); });
    document.querySelectorAll('.rowmark[data-beat="' + n + '"]').forEach(function (m) {
      m.classList.add('active');
    });
  }
  window.__chartSetActive = setActive;   // testable hook; also handy for site JS

  var arts = Array.prototype.slice.call(document.querySelectorAll('article'));
  if ('IntersectionObserver' in window) {
    var io = new IntersectionObserver(function (es) {
      es.forEach(function (e) {
        if (e.isIntersecting) setActive(e.target.id.slice(-2));
      });
    }, { rootMargin: '-45% 0px -45% 0px' });
    arts.forEach(function (a) { io.observe(a); });
  }
})();
</script>
</body>
</html>
''';
}

/// Re-derive the lane x per beat from the spec, so the page can compute what
/// changed between beats.
///
/// Mirrors the engine's own stacking ([ChartSpec] painters): a group's members
/// are laid side by side around the group's centre, and a mirrored spec reverses
/// the order so a pair that ran top-to-bottom runs right-to-left.
List<Map<String, double>> laneRows(ChartSpec spec) {
  final characters = spec.characters;
  final scale = spec.scale;
  final origin = spec.origin;
  final spineOld = spec.spineOld;
  final mirror = spec.mirror;
  double fx(double y) => mirror
      ? origin + (spineOld - y) * scale
      : origin + (y - spineOld) * scale;
  final gap = 5 * scale;
  final rows = <Map<String, double>>[];
  for (final column in spec.columns) {
    final row = <String, double>{};
    for (final group in column.groups) {
      final ids = mirror
          ? group.ids.reversed.toList()
          : List<String>.of(group.ids);
      var total = 0.0;
      for (final id in ids) {
        total += characters[id]!.width * scale;
      }
      total += gap * (ids.length - 1);
      var x = fx(group.centre) - total / 2;
      for (final id in ids) {
        final width = characters[id]!.width * scale;
        row[id] = x + width / 2;
        x += width + gap;
      }
    }
    rows.add(row);
  }
  return rows;
}

/// The edge-to-edge horizontal gap between two lanes in one beat.
double _laneGap(
  Map<String, double> row,
  String a,
  String b,
  Map<String, ChartCharacter> characters,
  double scale,
) {
  return (row[a]! - row[b]!).abs() -
      (characters[a]!.width * scale + characters[b]!.width * scale) / 2;
}

/// How a pair reads at one beat: standing together, near, or apart.
String _pairClass(
  Map<String, double> row,
  String a,
  String b,
  Map<String, ChartCharacter> characters,
  double scale,
) {
  final gap = _laneGap(row, a, b, characters, scale);
  if (gap <= 8) return 'together';
  if (gap <= 70) return 'near';
  return 'apart';
}

/// What changes at beat [i], derived from the lane geometry.
List<String> _eventsFor(
  int i,
  Map<String, ChartCharacter> characters,
  double scale,
  List<Map<String, double>> rows,
) {
  final previous = rows[i - 1];
  final row = rows[i];
  String label(String c) => characters[c]!.label;
  final out = <String>[];
  for (final cid in row.keys) {
    if (!previous.containsKey(cid)) out.add('${label(cid)} enters');
  }
  for (final cid in previous.keys) {
    if (!row.containsKey(cid)) out.add('${label(cid)} leaves');
  }
  final both = [
    for (final cid in row.keys)
      if (previous.containsKey(cid)) cid,
  ];
  for (var x = 0; x < both.length; x++) {
    for (var y = x + 1; y < both.length; y++) {
      final a = both[x];
      final b = both[y];
      final before = _pairClass(previous, a, b, characters, scale);
      final after = _pairClass(row, a, b, characters, scale);
      if (before != after) {
        out.add('${label(a)} &amp; ${label(b)}: $before &rarr; $after');
      }
    }
  }
  return out;
}

/// Real HTML anchors laid over the chart.
///
/// An SVG `<a>` does not implement `.click()` and is not uniformly reliable; an
/// HTML overlay is keyboard focusable, screen-reader named, and clicks like any
/// other link.
String _overlay(
  List<ChartColumn> columns,
  List<double> ys,
  int height,
  num half,
) {
  final out = <String>[];
  for (var i = 0; i < columns.length; i++) {
    final top = (ys[i] - half) / height * 100;
    final h = (2 * half) / height * 100;
    final n = (i + 1).toString().padLeft(2, '0');
    out.add(
      '<a class="row-hit" href="#beat-$n" '
      'style="top:${top.toStringAsFixed(3)}%;'
      'height:${h.toStringAsFixed(3)}%">'
      '<span class="sr">${_esc(columns[i].beat)}</span></a>',
    );
  }
  return out.join('\n        ');
}

String _articles(
  Story story,
  ChartSpec spec,
  List<Map<String, double>> rows,
  RubricProse? categories,
) {
  final out = <String>[];
  for (var i = 0; i < spec.columns.length; i++) {
    final column = spec.columns[i];
    final events = i == 0
        ? [
            for (final id in spec.order)
              if (rows[0].containsKey(id))
                '${spec.characters[id]!.label} enters',
          ]
        : _eventsFor(i, spec.characters, spec.scale, rows);
    final extra = column.captionExtra;
    final tag = extra == null || extra.lines.isEmpty
        ? ''
        : extra.lines.first.replaceFirst('\u25b8 ', '');

    final rubric = StringBuffer();
    final beatCategories = i < story.beats.length
        ? story.beats[i].categories
        : const <String>[];
    for (final id in beatCategories) {
      final category = categories?.category(id);
      if (category == null) continue;
      rubric.write(
        '\n        <p class="rubricline">'
        '<span class="rname">${_esc(category.name)}</span> &mdash; '
        '${_esc(category.text)}</p>',
      );
    }

    final n = (i + 1).toString().padLeft(2, '0');
    out.add('''      <article id="beat-$n">
        <p class="kicker">${_esc(column.beat)} &middot; ${_esc(column.loc ?? '')}</p>
        <h2>${_esc(column.caption.isEmpty ? '' : column.caption.first)}</h2>
        <p class="struct">${events.isEmpty ? 'no lane changes this beat' : events.join('; ')}</p>
        <p class="tag">${_esc(tag)}</p>$rubric
        <p class="back"><a href="#chart-$n">&uarr; back to the map</a></p>
      </article>''');
  }
  return out.join('\n');
}

String _rubricSheet(RubricProse categories) {
  final frame = categories.frame
      .map((paragraph) => '      <p class="rframe">${_esc(paragraph)}</p>')
      .join('\n');
  final catList = categories.categories
      .map(
        (category) =>
            '        <dt>${_esc(category.name)} '
            '<span class="rpts">${category.points}</span></dt>\n'
            '        <dd>${_esc(category.text)}</dd>',
      )
      .join('\n');
  return '''    <section class="rubricsheet" id="rubric">
      <h2>The rubric</h2>
      <p class="rquote">${_esc(categories.kaling)}</p>
$frame
      <dl class="rcats">
$catList
      </dl>
      <p class="rsrc">${categories.genrePoints} genre points
        across five categories, plus the three the genre can't buy. From
        &ldquo;${_esc(categories.title)}&rdquo; &mdash; a draft. The chart marks which beat earns which
        category.</p>
    </section>
''';
}

/// Escape the text a page inlines as HTML.
///
/// The Python page interpolates the store's text raw; this escapes it, so a
/// caption or a name carrying `&`, `<` or `"` cannot break the document. The
/// derivation strings ([_eventsFor]) carry their own entities and are NOT passed
/// through here.
String _esc(String text) => text
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');
