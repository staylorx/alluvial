import 'dart:convert';
import 'dart:io';

import 'package:alluvial_domain/alluvial_domain.dart';
import 'package:alluvial_render/alluvial_render.dart';
import 'package:alluvial_usecases/alluvial_usecases.dart';

import '../output_format.dart';
import '../store_command.dart';
import '../views.dart';

/// `alluvial page <key>` — build the standalone chart page for a story.
///
/// The page is ONE HTML file with the braid inlined three ways: the full chart
/// (clickable beat rows), the same chart in colour-blind mode (CSS-toggled) and
/// a compact pinned "map". This is the port of the repo's Python
/// `web/build_page.py`; the chart bytes come from the same byte-gated renderers
/// `alluvial chart` uses, so the page and the SVG cannot disagree.
///
/// Nothing is written without `--out`/`--out-dir`, and no path outside the one
/// the caller names is ever touched. A two-clock story has no braid to draw, so
/// asking for its page is a usage error (exit 64).
final class PageCommand extends StoreCommand {
  /// Creates the verb over a store factory.
  PageCommand(super.repository) {
    argParser
      ..addOption('out', help: 'Write the page to this file.')
      ..addOption(
        'out-dir',
        help: 'Build a page for every braid story into this directory.',
      )
      ..addFlag(
        'stdout',
        help: 'Print the page instead of writing it.',
        negatable: false,
      );
  }

  @override
  String get name => 'page';

  @override
  String get description =>
      'Build the self-contained chart page for a story: the braid inlined '
      '(with its colour-blind treatment and the pinned mini-map), every beat a '
      'link, and the rubric quoted as text.';

  @override
  Future<int> execute() async {
    final outDir = argResults!['out-dir'] as String?;
    if (outDir != null) return _renderAll(outDir);

    final key = argResults!.rest.isEmpty ? null : argResults!.rest.first;
    if (key == null) {
      stderr.writeln(
        'page needs a story key, or --out-dir <dir> for every story:\n'
        '  alluvial page 27-dresses --store stories --out 27-dresses.html',
      );
      return 64;
    }
    final loaded = await LoadStory(open()).call(slug: key);
    final failure = loaded.getLeft().toNullable();
    if (failure != null) {
      stdout.writeln(jsonEncode(failureJson(failure)));
      return 1;
    }
    final story = loaded.getRight().toNullable()!;
    if (story.shape != StoryShape.braid) {
      stderr.writeln(
        '"$key" is two-clock: its scenes carry no clusters, so it has no braid '
        'and no page. The page builder draws a braid only.',
      );
      return 64;
    }
    return _write(key, story);
  }

  Future<int> _write(String key, Story story) async {
    final html = renderStoryPage(story);
    if (argResults!['stdout'] as bool) {
      stdout.write(html);
      return 0;
    }
    final out = argResults!['out'] as String?;
    String? written;
    if (out != null) {
      File(out).writeAsStringSync(html);
      written = out;
    }
    stdout.writeln(
      format == OutputFormat.json
          ? jsonEncode({
              'key': key,
              'title': story.title,
              'beats': story.beats.length,
              'lanes': story.characters.length,
              'page_bytes': html.length,
              'beat_links': _count(html, 'class="beat-link"'),
              'svg_tags': _count(html, '<svg '),
              'written_to': ?written,
            })
          : '${story.title}: ${(html.length / 1024).round()} KB, '
                '${_count(html, 'class="beat-link"')} clickable beat rows, '
                '3 inline SVGs${written == null ? '' : '\n  written to $written'}',
    );
    return 0;
  }

  Future<int> _renderAll(String directory) async {
    final listed = await ListStories(open()).call();
    final summaries = listed.getRight().toNullable();
    if (summaries == null) {
      stdout.writeln(jsonEncode(failureJson(listed.getLeft().toNullable()!)));
      return 1;
    }
    final target = Directory(directory)..createSync(recursive: true);
    final written = <Map<String, Object?>>[];
    var skipped = 0;
    var failed = 0;
    for (final summary in summaries) {
      final loaded = await LoadStory(open()).call(slug: summary.key);
      final story = loaded.getRight().toNullable();
      if (story == null) {
        failed += 1;
        continue;
      }
      if (story.shape != StoryShape.braid) {
        skipped += 1;
        continue;
      }
      final html = renderStoryPage(story);
      final path = '${target.path}/${summary.key}.html';
      File(path).writeAsStringSync(html);
      written.add({
        'key': summary.key,
        'page_bytes': html.length,
        'beat_links': _count(html, 'class="beat-link"'),
        'path': path,
      });
    }
    stdout.writeln(
      format == OutputFormat.json
          ? jsonEncode({
              'directory': target.path,
              'count': written.length,
              'skipped': skipped,
              'unreadable': failed,
              'pages': written,
            })
          : 'built ${written.length} page(s) into ${target.path}'
                '${skipped == 0 ? '' : ', $skipped two-clock'}'
                '${failed == 0 ? '' : ', $failed unreadable'}',
    );
    return failed == 0 ? 0 : 1;
  }

  static int _count(String haystack, String needle) {
    var count = 0;
    var index = haystack.indexOf(needle);
    while (index != -1) {
      count += 1;
      index = haystack.indexOf(needle, index + needle.length);
    }
    return count;
  }
}
