/// Regenerate the frozen reference goldens from the Dart renderers.
///
/// The goldens in `test/goldens/` are the bytes the retired Python engine
/// produced from the store, frozen as the gate the Dart renderers must
/// reproduce byte for byte (ALL-81). Refreshing one is a DELIBERATE act: a
/// chart change is approved, this tool rewrites the golden SVGs, their spec
/// JSON and `manifest.json` from the Dart renderers, and the diff of the
/// golden files is the review.
///
/// `numbers.tsv` is never written here: it records CPython's own formatting
/// (round half to even, `repr`, fixed decimals), which Dart cannot produce
/// from Dart — it is a frozen fixture, not an output of this tool.
///
/// Usage:
///   dart run tool/render_goldens.dart [out-dir] [slug]
///
/// With no argument it rewrites `test/goldens/` beside this package; with a
/// slug it rewrites only that story (the manifest is left alone — a partial
/// refresh is for diagnosis, commit only a full one).
library;

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:alluvial_domain/alluvial_domain.dart';
import 'package:alluvial_render/alluvial_render.dart';
import 'package:alluvial_store_yaml/alluvial_store_yaml.dart';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

/// The package root (`dart/packages/alluvial_render`), resolved through the
/// package URI so the default paths do not depend on the process's cwd.
String _packageRoot() {
  try {
    final uri = Isolate.resolvePackageUriSync(
      Uri.parse('package:alluvial_render/alluvial_render.dart'),
    );
    if (uri != null && uri.scheme == 'file') {
      return p.normalize(p.join(p.dirname(uri.toFilePath()), '..'));
    }
  } on Object {
    // Fall through to the working directory.
  }
  return Directory.current.path;
}

Future<void> main(List<String> args) async {
  final root = _packageRoot();
  final out = args.isNotEmpty
      ? p.absolute(args[0])
      : p.join(root, 'test', 'goldens');
  final only = args.length > 1 ? args[1] : null;
  final store = p.normalize(p.join(root, '..', '..', '..', 'stories'));

  final repository = FolderStoryRepository(
    datasource: YamlFolderDatasource(directory: store),
  );
  final keys =
      Directory(store)
          .listSync()
          .whereType<File>()
          .map((f) => p.basename(f.path))
          .where((name) => name.endsWith('.yaml'))
          .map((name) => name.substring(0, name.length - '.yaml'.length))
          .where((key) => only == null || key == only)
          .toList()
        ..sort();

  Directory(p.join(out, 'twoclock')).createSync(recursive: true);

  var braidCount = 0;
  var twoClockCount = 0;
  for (final key in keys) {
    final story = (await repository.load(key)).getRight().toNullable();
    if (story == null) {
      stderr.writeln('skipped $key: unreadable');
      continue;
    }
    if (story.shape == StoryShape.twoClock) {
      final svg = renderTwoClock(story);
      File(p.join(out, 'twoclock', '$key.svg')).writeAsStringSync(svg);
      twoClockCount += 1;
      continue;
    }
    final full = renderFilmChart(story);
    _write(p.join(out, '$key.svg'), full.svg);
    _write(p.join(out, '$key.cb.svg'), renderFilmChart(story, cb: true).svg);
    _write(
      p.join(out, '$key.mini.svg'),
      renderFilmChart(story, mini: true).svg,
    );
    _write(
      p.join(out, '$key.cb-ito.svg'),
      renderFilmChart(story, ito: true).svg,
    );
    _write(
      p.join(out, '$key.spec.json'),
      pyJson({
        'spec': _specJson(full),
        'H': full.height,
        'legend_rows': full.checks.legendRows,
        'lane_overlaps': [
          for (final overlap in full.checks.laneOverlaps)
            {
              'column': overlap.column,
              'left': overlap.left,
              'right': overlap.right,
              'gap': overlap.gap,
            },
        ],
      }),
    );
    braidCount += 1;
  }

  stdout.writeln(
    'braid goldens:      $braidCount  (default + colour-blind + mini + '
    'Okabe-Ito + spec json each)',
  );
  stdout.writeln('two-clock goldens:  $twoClockCount');
  stdout.writeln('written to:         $out');

  if (only != null) {
    stdout.writeln(
      'manifest not rewritten: a partial refresh is for diagnosis',
    );
    return;
  }

  final manifest =
      jsonDecode(File(p.join(out, 'manifest.json')).readAsStringSync())
          as Map<String, Object?>;
  manifest['braids'] = [
    for (final key in keys)
      if (File(p.join(out, '$key.spec.json')).existsSync()) key,
  ];
  manifest['two_clock'] = [
    for (final key in keys)
      if (File(p.join(out, 'twoclock', '$key.svg')).existsSync()) key,
  ];
  final files =
      Directory(out)
          .listSync(recursive: true)
          .whereType<File>()
          .map((file) => p.relative(file.path, from: out).replaceAll(r'\', '/'))
          .where((rel) => rel != 'manifest.json')
          .toList()
        ..sort();
  final numbersFile = File(p.join(out, 'numbers.tsv'));
  manifest['counts'] = {
    'svg': files.where((rel) => rel.endsWith('.svg')).length,
    'spec': files.where((rel) => rel.endsWith('.spec.json')).length,
    'numbers_rows': numbersFile.existsSync()
        ? numbersFile.readAsLinesSync().length
        : 0,
  };
  manifest['sha256'] = {
    for (final rel in files)
      rel: sha256.convert(File(p.join(out, rel)).readAsBytesSync()).toString(),
  };
  _write(
    p.join(out, 'manifest.json'),
    '${pyJson(manifest, sortKeys: false)}\n',
  );
  stdout.writeln('manifest rewritten: ${files.length} golden files hashed');
}

void _write(String path, String text) {
  File(path).writeAsStringSync(text, flush: true);
}

Map<String, Object?> _specJson(RenderedChart chart) {
  final spec = chart.spec;
  final fonts = spec.fonts;
  return {
    'char': {
      for (final id in spec.characters.keys)
        id: [
          spec.characters[id]!.label,
          _intIfWhole(spec.characters[id]!.width),
          spec.characters[id]!.colour,
        ],
    },
    'order': spec.order,
    'cols': [for (final column in spec.columns) _columnJson(column)],
    'ys': spec.ys,
    'dashed': spec.dashed,
    'cb_safe': spec.cbSafe,
    'scale': spec.scale,
    'origin': spec.origin,
    'spine_old': spec.spineOld,
    'mirror': spec.mirror,
    'W': spec.width,
    'CAPX': spec.capX,
    'LANE_HI': spec.laneHi,
    'label_font': spec.labelFont,
    'legend_font': spec.legendFont,
    'tiers': spec.tiers,
    'line_cap': spec.lineCap,
    'extra_gap': spec.extraGap,
    'fonts': {
      'beat': fonts.beat,
      'loc': fonts.loc,
      'cap': fonts.caption,
      'hard': fonts.hard,
      'band': fonts.band,
      'legend_title': fonts.legendTitle,
      'title': fonts.title,
      'sub': fonts.sub,
      'sub2': fonts.sub2,
    },
    'bands': const <Object?>[],
    'legend_title': spec.legendTitle,
    'legend_note': spec.legendNote,
    'title': [
      for (final line in spec.title) [line.text, line.style],
    ],
    'pattern_prefix': spec.patternPrefix,
    'rowmark_prefix': spec.rowMarkPrefix,
  };
}

Map<String, Object?> _columnJson(ChartColumn column) {
  final extra = column.captionExtra;
  return {
    'beat': column.beat,
    'loc': column.loc,
    'cap': column.caption,
    'groups': [
      for (final group in column.groups) [group.centre, group.ids],
    ],
    'enter': column.enter,
    'stubs': [
      for (final stub in column.stubs) [stub.id, stub.kind.stored, stub.y],
    ],
    if (extra != null)
      'cap_extra': [
        extra.lines.length > 1 ? extra.lines : extra.lines.first,
        extra.colour,
      ],
    if (column.hard != null) 'hard': column.hard,
  };
}

Object _intIfWhole(double value) =>
    value == value.truncateToDouble() ? value.toInt() : value;
