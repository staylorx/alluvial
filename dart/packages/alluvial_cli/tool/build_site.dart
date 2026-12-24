/// Emit the staylorx.com assets for every story chart page.
///
/// Writes into an Eleventy repo:
///   `src/_includes/charts/<slug>.svg`         the full chart (inline, beat links)
///   `src/_includes/charts/<slug>-mini.svg`    the compact map for the sticky strip
///   `src/_includes/charts/<slug>-cb-ito.svg`  the opt-in Okabe–Ito colour-blind chart
///   `src/_includes/charts/<slug>-timechart.svg`   a two-clock film's second chart
///   `src/_data/stories.json`                  the array the paginated template pages over
///
/// This is the port of the retired Python `web/build_eleventy.py` (ALL-81): one
/// story = one file in `stories/`, and adding a story needs no new template —
/// the page generates itself from `stories.json`. The output is byte-identical
/// to what the Python publisher wrote for the same store, so a regeneration is
/// a no-op unless the store or the renderers changed.
///
/// Usage: `dart run tool/build_site.dart <site-repo> [store-dir]`
library;

import 'dart:io';
import 'dart:isolate';

import 'package:alluvial_domain/alluvial_domain.dart';
import 'package:alluvial_render/alluvial_render.dart';
import 'package:alluvial_store_yaml/alluvial_store_yaml.dart';

/// ALL-16: the braid's own legible band is 6–11 lanes. Above it a cast is read
/// with FOCUS MODE on the page (ALL-14) — click a character, dim the rest — so
/// only a cast that runs past the band gets the per-strand page data.
const int focusMinLanes = 12;

/// The prefix a rubric tag carries in the chart, stripped on the page's tag line.
const String tagPrefix = '\u25b8 ';

String _packageRoot() {
  try {
    final uri = Isolate.resolvePackageUriSync(
      Uri.parse('package:alluvial_cli/alluvial_cli.dart'),
    );
    if (uri != null && uri.scheme == 'file') {
      // .../dart/packages/alluvial_cli/lib/alluvial_cli.dart -> package root
      return _normalize('${_dirname(uri.toFilePath())}/..');
    }
  } on Object {
    // Fall through to the working directory.
  }
  return Directory.current.path;
}

String _dirname(String path) {
  final slashed = path.replaceAll('\\', '/');
  final index = slashed.lastIndexOf('/');
  return index < 0 ? slashed : slashed.substring(0, index);
}

String _normalize(String path) {
  final parts = <String>[];
  for (final part in path.replaceAll('\\', '/').split('/')) {
    if (part.isEmpty || part == '.') continue;
    if (part == '..') {
      if (parts.isNotEmpty) parts.removeLast();
    } else {
      parts.add(part);
    }
  }
  return parts.join('/');
}

Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    stderr.writeln(
      'usage: dart run tool/build_site.dart <site-repo> [store-dir]',
    );
    exitCode = 64;
    return;
  }
  final site = args[0];
  final store = args.length > 1
      ? args[1]
      : _normalize('${_packageRoot()}/../../../stories');
  final chartsDir = '$site/src/_includes/charts';
  final dataDir = '$site/src/_data';
  Directory(chartsDir).createSync(recursive: true);
  Directory(dataDir).createSync(recursive: true);

  final repository = FolderStoryRepository(
    datasource: YamlFolderDatasource(directory: store),
  );
  final allKeys =
      Directory(store)
          .listSync()
          .whereType<File>()
          .map((file) => file.path.replaceAll('\\', '/').split('/').last)
          .where((name) => name.endsWith('.yaml'))
          .map((name) => name.substring(0, name.length - '.yaml'.length))
          .toList()
        ..sort();
  final known = allKeys.toSet();

  final entries = <Map<String, Object?>>[];
  for (final slug in allKeys) {
    final story = (await repository.load(slug)).getRight().toNullable();
    if (story == null || story.shape == StoryShape.twoClock) continue;

    final full = renderFilmChart(story);
    final mini = renderFilmChart(story, mini: true);
    final ito = renderFilmChart(story, ito: true);
    File('$chartsDir/$slug.svg').writeAsStringSync(full.svg);
    File('$chartsDir/$slug-mini.svg').writeAsStringSync(mini.svg);
    File('$chartsDir/$slug-cb-ito.svg').writeAsStringSync(ito.svg);

    final spec = full.spec;
    final nLanes = spec.order.length;
    final rubric = rubricProse[story.rubricId];
    final beats = _beatsData(story, spec, rubric);
    final entry = <String, Object?>{
      'slug': slug,
      'title': story.title,
      'expression': story.expression == Expression.film
          ? null
          : story.expression.yaml,
      'year': story.year,
      'url': '/stories/$slug/',
      'score': story.score,
      'score_note': (story.extra['score_note'] as String?) ?? '',
      'runtime': story.runtimeMinutes == null
          ? ''
          : '${story.runtimeMinutes} minutes',
      'n_beats': beats.length,
      'n_lanes': nLanes,
      'blurb': _blurb(story, beats.length, nLanes, rubric),
      'chart': 'src/_includes/charts/$slug.svg',
      'mini': 'src/_includes/charts/$slug-mini.svg',
      'chart_ito': 'src/_includes/charts/$slug-cb-ito.svg',
      'hits': _hits(spec, full.height, spec.beatHitHalf),
      'minihits': _hits(mini.spec, mini.height, mini.spec.beatHitHalf),
      'beats': beats,
      // The rubric travels with the story that declares one; a story that
      // declares none gets null so the page layer has nothing to print (ALL-78).
      'rubric': rubric == null ? null : _rubricJson(rubric),
    };
    if (nLanes >= focusMinLanes) {
      entry['focus'] = _focusLanes(spec, full.height);
    }
    entries.add(entry);

    // A film with two clocks gets the second chart underneath the braid.
    final timechartKey = '$slug-timechart';
    if (known.contains(timechartKey)) {
      final loaded = (await repository.load(
        timechartKey,
      )).getRight().toNullable();
      if (loaded != null) {
        File(
          '$chartsDir/$slug-timechart.svg',
        ).writeAsStringSync(renderTwoClock(loaded));
        final notes = loaded.extra['notes'];
        entry['timechart'] = 'src/_includes/charts/$slug-timechart.svg';
        entry['timechart_scenes'] = loaded.beats.length;
        entry['timechart_notes'] = notes is List ? notes : const <Object?>[];
      }
    }
    stdout.writeln(
      '  ${slug.padRight(34)} ${beats.length.toString().padLeft(2)} beats  '
      '$nLanes lanes  ${(full.svg.length / 1024).toStringAsFixed(1).padLeft(5)} KB'
      '  H=${full.height}',
    );
  }

  // The compendium's own order: by score, unscored last.
  entries.sort((a, b) {
    double keyOf(Map<String, Object?> entry) {
      final score = entry['score'] as int?;
      return -(score != null && score != 0 ? score : -1).toDouble();
    }

    final byScore = keyOf(a).compareTo(keyOf(b));
    if (byScore != 0) return byScore;
    return (a['title']! as String).compareTo(b['title']! as String);
  });

  final jsonFile = File('$dataDir/stories.json');
  jsonFile.writeAsStringSync('${pyJson(entries, sortKeys: false)}\n');
  stdout.writeln(
    '\n${entries.length} ${entries.length == 1 ? 'story' : 'stories'} -> '
    '$dataDir/stories.json (${(jsonFile.lengthSync() / 1024).toStringAsFixed(1)} KB)',
  );
}

String _blurb(Story story, int nBeats, int nLanes, RubricProse? rubric) {
  final own = story.extra['blurb'];
  if (own is String && own.isNotEmpty) return own;
  final text = StringBuffer(
    '$nBeats beats, $nLanes lanes. Who is with whom, and the moment it '
    'changes. ',
  );
  if (rubric != null) {
    text.write(
      'Each beat names the rubric category its shape belongs to, and the '
      "notes under it are computed from the diagram's own geometry, not "
      'written by hand.',
    );
  } else {
    text.write(
      "The notes under each beat are computed from the diagram's own "
      'geometry, not written by hand.',
    );
  }
  return text.toString();
}

Map<String, Object?> _rubricJson(RubricProse rubric) => {
  'title': rubric.title,
  'kaling': rubric.kaling,
  'frame': rubric.frame,
  'cats': [
    for (final category in rubric.categories)
      {
        'id': category.id,
        'name': category.name,
        'pts': category.points,
        'text': category.text,
      },
  ],
  'genre_points': rubric.genrePoints,
};

List<Map<String, Object?>> _beatsData(
  Story story,
  ChartSpec spec,
  RubricProse? rubric,
) {
  final rows = laneRows(spec);
  final out = <Map<String, Object?>>[];
  for (var i = 0; i < spec.columns.length; i++) {
    final column = spec.columns[i];
    final changes = i == 0
        ? [
            for (final id in spec.order)
              if (rows[0].containsKey(id))
                '${spec.characters[id]!.label} enters',
          ]
        : _eventsFor(i, spec, rows);
    final earned = <Map<String, Object?>>[];
    if (rubric != null) {
      final categories = i < story.beats.length
          ? story.beats[i].categories
          : const <String>[];
      for (final id in categories) {
        final category = rubric.category(id);
        if (category == null) continue;
        earned.add({
          'id': category.id,
          'name': category.name,
          'pts': category.points,
          'text': category.text,
        });
      }
    }
    final extra = column.captionExtra;
    final tag = extra == null
        ? ''
        : (extra.lines.length > 1 ? extra.lines.join(' ') : extra.lines.first)
              .replaceAll(tagPrefix, '');
    out.add({
      'n': i + 1,
      'id': 'beat-${(i + 1).toString().padLeft(2, '0')}',
      'name': column.beat,
      'loc': column.loc,
      'line': column.caption.isEmpty ? '' : column.caption.first,
      'changes': changes,
      'tag': tag,
      'rubric': earned,
    });
  }
  return out;
}

List<Map<String, Object?>> _hits(ChartSpec spec, int height, num half) => [
  for (var i = 0; i < spec.columns.length; i++)
    {
      'n': i + 1,
      'href': '#beat-${(i + 1).toString().padLeft(2, '0')}',
      'name': spec.columns[i].beat,
      'top': PyNum.roundTo((spec.ys[i] - half) / height * 100, 3),
      'height': PyNum.roundTo((2 * half) / height * 100, 3),
    },
];

double _laneGap(
  Map<String, double> row,
  String a,
  String b,
  Map<String, ChartCharacter> characters,
  double scale,
) =>
    (row[a]! - row[b]!).abs() -
    (characters[a]!.width * scale + characters[b]!.width * scale) / 2;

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

List<String> _eventsFor(int i, ChartSpec spec, List<Map<String, double>> rows) {
  final previous = rows[i - 1];
  final row = rows[i];
  String label(String cid) => spec.characters[cid]!.label;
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
      final before = _pairClass(previous, a, b, spec.characters, spec.scale);
      final after = _pairClass(row, a, b, spec.characters, spec.scale);
      if (before != after) {
        out.add('${label(a)} &amp; ${label(b)}: $before &rarr; $after');
      }
    }
  }
  return out;
}

/// Per-strand spotlight geometry for the page's focus mode (ALL-14).
///
/// The renderer draws every ribbon ungrouped and the SVG is byte-identity
/// gated, so the page cannot pick a character's strands out of the DOM. What
/// the page can be handed is the exact set of ribbons to keep lit: this
/// re-derives the layout the engine used (`laneRows` + `vRibbon`) and returns
/// one entry per strand carrying the `d` of every ribbon, stub and terminal it
/// owns. Chart bytes never move.
Map<String, Object?> _focusLanes(ChartSpec spec, int height) {
  final rows = laneRows(spec);
  final origin = spec.origin;
  final scale = spec.scale;
  final lanes = <Map<String, Object?>>[];
  for (final cid in spec.order) {
    final character = spec.characters[cid]!;
    final w = character.width * scale;
    final paths = <String>[];
    for (var i = 0; i < spec.columns.length - 1; i++) {
      if (rows[i].containsKey(cid) && rows[i + 1].containsKey(cid)) {
        paths.add(
          vRibbon(
            rows[i][cid]!,
            spec.ys[i],
            rows[i + 1][cid]!,
            spec.ys[i + 1],
            w,
          ),
        );
      }
    }
    for (var i = 0; i < spec.columns.length; i++) {
      for (final stub in spec.columns[i].stubs) {
        if (stub.id != cid) continue;
        final x = rows[i][cid];
        if (x == null) continue;
        final y = spec.ys[i];
        switch (stub.kind) {
          case StubKind.entering:
            paths.add(vRibbon(x, y - 58, x, y, 2, w));
          case StubKind.leaving:
            paths.add(vRibbon(x, y, x, y + 58, w, 2));
          case StubKind.breaking:
            paths.add(vRibbon(x, y, x, y + 46, w, 2));
          case StubKind.fading:
            final drift = x > origin ? 20.0 : -20.0;
            paths.add(vRibbon(x, y, x + drift, y + 135, w, 2));
        }
      }
    }
    for (var i = 0; i < spec.columns.length; i++) {
      if (spec.columns[i].terminalId != cid) continue;
      final x = rows[i - 1][cid]!;
      final y0 = spec.ys[i - 1];
      final y1 = y0 + (spec.ys[i] - y0) * 0.60;
      paths.add(vRibbon(x, y0, x, y1, w, 2));
    }
    if (paths.isNotEmpty) {
      lanes.add({
        'id': cid,
        'name': character.label,
        'colour': character.colour,
        'paths': paths,
      });
    }
  }
  return {'w': spec.width, 'h': height, 'lanes': lanes};
}
