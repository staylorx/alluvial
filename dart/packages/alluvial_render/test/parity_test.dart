import 'dart:convert';
import 'dart:io';

import 'package:alluvial_domain/alluvial_domain.dart';
import 'package:alluvial_render/alluvial_render.dart';
import 'package:alluvial_store_yaml/alluvial_store_yaml.dart';
import 'package:shouldly/shouldly.dart';
import 'package:test/test.dart';

import 'corpus_paths.dart';
import 'goldens_manifest.dart';

/// The port's real gate: byte-identity with the frozen goldens the Python
/// engine produced before it was retired (ALL-81).
///
/// The corpus is COMMITTED at `test/goldens/` — for each braid story the page's
/// own embed (default, colour-blind, mini, and the opt-in Okabe–Ito) plus the
/// spec JSON, and every two-clock chart. The suite reads the fixture by default
/// and needs no interpreter and no generation step; refreshing a golden is the
/// deliberate `dart run tool/render_goldens.dart`.
///
/// The manifest is the contract: every store story must have its golden files
/// present and every golden artifact must have been redrawn and compared, so
/// the gate can neither skip missing files nor pass vacuously.
///
/// The paths come from `corpus_paths.dart`: no `/tmp/foo` literals (§6), and
/// both the corpus and the store are overridable by environment variable.
final _store = storeDirectory;
final _reference = referenceDirectory;

Future<void> main() async {
  group('byte-identity with the frozen goldens', () {
    test(
      'Given the committed goldens, when every chart is redrawn, then the bytes match',
      () async {
        final manifest = GoldensManifest.load();
        manifest.format.should.be(GoldensManifest.expectedFormat);
        Directory(_reference).existsSync().should.be(true);
        Directory(_store).existsSync().should.be(true);

        final repository = FolderStoryRepository(
          datasource: YamlFolderDatasource(directory: _store),
        );
        final keys =
            Directory(_store)
                .listSync()
                .whereType<File>()
                .map((f) => f.uri.pathSegments.last)
                .where((name) => name.endsWith('.yaml'))
                .map((name) => name.replaceAll(RegExp(r'\.yaml$'), ''))
                .toList()
              ..sort();

        var identical = 0;
        var expected = 0;
        final failures = <String>[];
        for (final key in keys) {
          final story = (await repository.load(key)).getRight().toNullable();
          if (story == null) {
            failures.add('$key (unreadable)');
            continue;
          }
          if (story.shape == StoryShape.twoClock) {
            final file = File('$_reference/twoclock/$key.svg');
            if (!file.existsSync()) {
              failures.add('$key (two-clock): no golden');
              continue;
            }
            expected += 1;
            if (renderTwoClock(story) == file.readAsStringSync()) {
              identical += 1;
            } else {
              failures.add('$key (two-clock)');
            }
            continue;
          }
          for (final (suffix, cb, ito, mini) in const [
            ('', false, false, false),
            ('.cb', true, false, false),
            ('.mini', false, false, true),
            ('.cb-ito', false, true, false),
          ]) {
            final file = File('$_reference/$key$suffix.svg');
            if (!file.existsSync()) {
              failures.add('$key$suffix: no golden');
              continue;
            }
            expected += 1;
            final drawn = renderFilmChart(
              story,
              cb: cb,
              ito: ito,
              mini: mini,
            ).svg;
            if (drawn == file.readAsStringSync()) {
              identical += 1;
            } else {
              failures.add('$key$suffix');
            }
          }
        }

        failures.take(8).join(', ').should.be('');
        failures.length.should.be(0);
        // Counted against the manifest AND the files on disk, so the gate
        // cannot pass vacuously: every golden artifact was looked at.
        final svgOnDisk =
            Directory(_reference)
                .listSync()
                .whereType<File>()
                .where((f) => f.path.endsWith('.svg'))
                .length +
            Directory('$_reference/twoclock')
                .listSync()
                .whereType<File>()
                .where((f) => f.path.endsWith('.svg'))
                .length;
        svgOnDisk.should.be(manifest.counts['svg']!);
        expected.should.be(manifest.counts['svg']!);
        identical.should.be(expected);
      },
    );

    test(
      'Given the drawn layout, when compared with the frozen spec, then it matches field for field',
      () async {
        final manifest = GoldensManifest.load();
        final repository = FolderStoryRepository(
          datasource: YamlFolderDatasource(directory: _store),
        );
        final differences = <String>[];
        for (final entity in Directory(_store).listSync().whereType<File>()) {
          final name = entity.uri.pathSegments.last;
          if (!name.endsWith('.yaml')) continue;
          final key = name.replaceAll(RegExp(r'\.yaml$'), '');
          if (!manifest.braids.contains(key)) continue;
          final specFile = File('$_reference/$key.spec.json');
          if (!specFile.existsSync()) {
            differences.add('$key: no spec golden');
            continue;
          }
          final story = (await repository.load(key)).getRight().toNullable();
          if (story == null) {
            differences.add('$key: unreadable');
            continue;
          }
          final expected =
              (jsonDecode(specFile.readAsStringSync())
                      as Map<String, Object?>)['spec']!
                  as Map<String, Object?>;
          final spec = buildChartSpec(story);
          final wantYs = (expected['ys']! as List).cast<num>();
          if (wantYs.length != spec.ys.length) {
            differences.add('$key: ys length');
          } else {
            for (var i = 0; i < wantYs.length; i++) {
              if (wantYs[i].toDouble() != spec.ys[i]) {
                differences.add('$key: ys[$i]');
                break;
              }
            }
          }
          for (final entry
              in (expected['label_font']! as Map)
                  .cast<String, Object?>()
                  .entries) {
            final want = (entry.value! as num).toDouble();
            if (spec.labelFont[entry.key] != want) {
              differences.add('$key: font ${entry.key}');
            }
          }
          for (final column in spec.columns) {
            if (column.groups.isEmpty && story.beats.isNotEmpty) {
              differences.add('$key: empty groups on "${column.beat}"');
            }
          }
        }
        differences.take(8).join(', ').should.be('');
        differences.length.should.be(0);
      },
    );
  });
}
