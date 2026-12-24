import 'dart:convert';
import 'dart:io';

import 'package:alluvial_store_yaml/alluvial_store_yaml.dart';
import 'package:alluvial_testing/alluvial_testing.dart';
import 'package:shouldly/shouldly.dart';
import 'package:test/test.dart';

/// Drives the shipped surface the way a skill does: a real process, arguments
/// after the verb, stdout captured alone and parsed. A verb that falls back to
/// printing usage fails here, which is the failure this file exists to catch.
void main() {
  late Directory store;

  setUp(() async {
    store = await Directory.systemTemp.createTemp('alluvial_cli_');
    await FolderStoryRepository(
      datasource: YamlFolderDatasource(directory: store.path),
    ).save(sampleStory(), key: 'a-sample');
  });

  tearDown(() async {
    if (store.existsSync()) await store.delete(recursive: true);
  });

  Future<ProcessResult> drive(List<String> args) => Process.run(
    Platform.resolvedExecutable,
    ['run', 'bin/alluvial.dart', ...args],
    workingDirectory: Directory.current.path,
  );

  Map<String, Object?> jsonOf(ProcessResult result) {
    final out = (result.stdout as String).trim();
    out.contains('Usage:').should.be(false);
    out.isEmpty.should.be(false);
    return jsonDecode(out) as Map<String, Object?>;
  }

  test(
    'Given the version verb, when driven, then it answers with JSON',
    () async {
      final result = await drive(['version', '--output', 'json']);

      result.exitCode.should.be(0);
      jsonOf(result)['version'].should.be('0.1.0');
    },
  );

  test(
    'Given the list verb with the store flag after it, when driven, then it counts the store',
    () async {
      final result = await drive([
        'list',
        '--store',
        store.path,
        '--output',
        'json',
      ]);

      result.exitCode.should.be(0);
      final answer = jsonOf(result);
      answer['count'].should.be(1);
      (answer['stories']! as List).length.should.be(1);
    },
  );

  test(
    'Given the show verb, when driven, then it serves the three entities separately',
    () async {
      final result = await drive([
        'show',
        'a-sample',
        '--store',
        store.path,
        '--output',
        'json',
      ]);

      result.exitCode.should.be(0);
      final answer = jsonOf(result);
      answer['slug'].should.be('a-sample');
      (answer['chars']! as List).length.should.be(2);
      (answer['beats']! as List).length.should.be(6);
      (answer['appearances']! as List).length.should.be(12);
    },
  );

  test(
    'Given the validate verb, when driven, then a clean story is clean',
    () async {
      final result = await drive([
        'validate',
        '--store',
        store.path,
        '--output',
        'json',
      ]);

      result.exitCode.should.be(0);
      final answer = jsonOf(result);
      answer['count'].should.be(1);
      answer['invalid'].should.be(0);
    },
  );

  test(
    'Given the timeline verb, when driven, then each beat carries its parties and its off-page list',
    () async {
      final result = await drive([
        'timeline',
        'a-sample',
        '--store',
        store.path,
        '--output',
        'json',
      ]);

      result.exitCode.should.be(0);
      final answer = jsonOf(result);
      final beats = answer['beats']! as List;
      beats.length.should.be(6);
      final first = beats.first as Map<String, Object?>;
      (first['parties']! as List).length.should.be(1);
      (first['off_page']! as List).should.beEmpty();
      first.containsKey('happened').should.be(false);
    },
  );

  test(
    'Given a two-clock story, when laid out, then the timeline exposes its second clock',
    () async {
      await FolderStoryRepository(
        datasource: YamlFolderDatasource(directory: store.path),
      ).save(twoClockStory(), key: 'a-chop');

      final result = await drive([
        'timeline',
        'a-chop',
        '--store',
        store.path,
        '--output',
        'json',
      ]);

      result.exitCode.should.be(0);
      final beats = jsonOf(result)['beats']! as List;
      beats.map((beat) => (beat as Map<String, Object?>)['happened']).should.be(
        [1, 3, 2, 4, 6, 5],
      );
    },
  );

  test(
    'Given the roundtrip verb, when driven, then the store is a fixed point',
    () async {
      final result = await drive([
        'roundtrip',
        '--store',
        store.path,
        '--output',
        'json',
      ]);

      result.exitCode.should.be(0);
      final answer = jsonOf(result);
      answer['changed'].should.be(0);
    },
  );

  test(
    'Given an unknown slug, when shown, then it fails with a parseable code',
    () async {
      final result = await drive([
        'show',
        'nobody-here',
        '--store',
        store.path,
        '--output',
        'json',
      ]);

      result.exitCode.should.be(1);
      jsonOf(result)['error'].should.be('story-not-found');
    },
  );

  test(
    'Given a slug missing from show, when driven, then it is a usage error',
    () async {
      final result = await drive(['show', '--store', store.path]);

      result.exitCode.should.be(64);
    },
  );

  test(
    'Given no store flag at all, when driven, then it is a usage error',
    () async {
      final result = await drive(['list']);

      result.exitCode.should.be(64);
    },
  );

  test(
    'Given an unknown verb, when driven, then it is a usage error rather than a silent success',
    () async {
      final result = await drive(['frobnicate', '--store', store.path]);

      result.exitCode.should.be(64);
    },
  );

  test(
    'Given no arguments at all, when driven, then it is a usage error',
    () async {
      final result = await drive([]);

      result.exitCode.should.be(64);
    },
  );

  test(
    'Given the help flag, when driven, then it succeeds and prints usage',
    () async {
      final result = await drive(['--help']);

      result.exitCode.should.be(0);
      (result.stdout as String).should.contain('list');
    },
  );

  test(
    'Given a canonical store, when format is driven without apply, then it says so and changes nothing',
    () async {
      final before = File('${store.path}/a-sample.yaml').readAsStringSync();

      final result = await drive([
        'format',
        '--store',
        store.path,
        '--output',
        'json',
      ]);

      result.exitCode.should.be(0);
      final answer = jsonOf(result);
      answer['applied'].should.be(false);
      answer['canonical'].should.be(1);
      final entry = (answer['stories']! as List).single;
      (entry as Map<String, Object?>)['key'].should.be('a-sample');
      entry['outcome'].should.be('canonical');
      File('${store.path}/a-sample.yaml').readAsStringSync().should.be(before);
    },
  );

  test(
    'Given a hand-edited store, when format is driven without apply, then it names the drift and fails',
    () async {
      // Same story, different bytes: a quoting change is exactly the drift a
      // hand-edit introduces, and it is invisible to the validator.
      final file = File('${store.path}/a-sample.yaml');
      final edited = file.readAsStringSync().replaceAll(
        "colour: '#1b57c4'",
        'colour: "#1b57c4"',
      );
      file.writeAsStringSync(edited);

      final result = await drive([
        'format',
        '--store',
        store.path,
        '--output',
        'json',
      ]);

      result.exitCode.should.be(1);
      final answer = jsonOf(result);
      answer['canonical'].should.be(0);
      final entry = (answer['stories']! as List).single;
      (entry as Map<String, Object?>)['outcome'].should.be('would-write');
      file.readAsStringSync().should.be(edited);
    },
  );

  test(
    'Given the format verb with apply, when driven, then the file is rewritten in canonical form',
    () async {
      final result = await drive([
        'format',
        '--apply',
        '--store',
        store.path,
        '--output',
        'json',
      ]);

      result.exitCode.should.be(0);
      final text = File('${store.path}/a-sample.yaml').readAsStringSync();
      text.should.contain('slug: a-sample');
      text.should.contain("colour: '#1b57c4'");

      // The pass is now a fixed point: a second dry run has nothing to report.
      final again = await drive([
        'format',
        '--store',
        store.path,
        '--output',
        'json',
      ]);

      again.exitCode.should.be(0);
      jsonOf(again)['canonical'].should.be(1);
    },
  );

  test(
    'Given a fresh slug, when the new verb is driven, then the scaffold validates and is already canonical',
    () async {
      final created = await drive([
        'new',
        'a-new-film',
        '--store',
        store.path,
        '--output',
        'json',
      ]);

      created.exitCode.should.be(0);
      final answer = jsonOf(created);
      answer['key'].should.be('a-new-film');
      answer['title'].should.be('A New Film');
      answer['chars'].should.be(2);
      answer['beats'].should.be(6);

      // The whole point: a scaffold is not a second shape. It carries the
      // store's own header and the writer's own body.
      final file = File('${store.path}/a-new-film.yaml');
      file.existsSync().should.be(true);
      file.readAsStringSync().should.contain('# Editing notes:');
      file.readAsStringSync().should.contain('clusters:');

      final validated = await drive([
        'validate',
        '--store',
        store.path,
        '--output',
        'json',
      ]);
      validated.exitCode.should.be(0);

      final formatted = await drive([
        'format',
        '--store',
        store.path,
        '--output',
        'json',
      ]);
      formatted.exitCode.should.be(0);
      jsonOf(formatted)['refused'].should.be(0);
    },
  );

  test(
    'Given a key the store already holds, when the new verb is driven, then it refuses and writes nothing',
    () async {
      final before = File('${store.path}/a-sample.yaml').readAsStringSync();

      final result = await drive([
        'new',
        'a-sample',
        '--store',
        store.path,
        '--output',
        'json',
      ]);

      result.exitCode.should.be(1);
      jsonOf(result)['error'].should.be('story-exists');
      File('${store.path}/a-sample.yaml').readAsStringSync().should.be(before);
    },
  );

  test(
    'Given no slug at all, when the new verb is driven, then it is a usage error',
    () async {
      final result = await drive(['new', '--store', store.path]);

      result.exitCode.should.be(64);
    },
  );

  test(
    'Given a story, when charted, then the SVG lands where the caller asked',
    () async {
      final out = File('${store.path}/chart.svg');
      final result = await drive([
        'chart',
        'a-sample',
        '--store',
        store.path,
        '--out',
        out.path,
      ]);

      result.exitCode.should.be(0);
      final svg = out.readAsStringSync();
      svg.startsWith('<svg class="chart"').should.be(true);
      svg.endsWith('</svg>').should.be(true);

      final summary = jsonOf(result);
      summary['key'].should.be('a-sample');
      summary['shape'].should.be('braid');
      ((summary['height']! as int) > 0).should.be(true);
      ((summary['svg_bytes']! as int) > 1000).should.be(true);
      summary['lane_overlaps'].should.be(0);
    },
  );

  test(
    'Given the svg flag, when charted, then the bytes go to stdout',
    () async {
      final result = await drive([
        'chart',
        'a-sample',
        '--store',
        store.path,
        '--svg',
      ]);

      result.exitCode.should.be(0);
      (result.stdout as String)
          .startsWith('<svg class="chart"')
          .should
          .be(true);
    },
  );

  test('Given no key, when charted, then it is a usage error', () async {
    final result = await drive(['chart', '--store', store.path]);
    result.exitCode.should.be(64);
  });

  test(
    'Given a braid story, when the two-clock variant is asked for, then it is refused',
    () async {
      final result = await drive([
        'chart',
        'a-sample',
        '--store',
        store.path,
        '--variant',
        'two-clock',
      ]);
      result.exitCode.should.be(64);
    },
  );

  test(
    'Given the out-dir flag, when charted, then every story is drawn',
    () async {
      final dir = await Directory.systemTemp.createTemp('alluvial_charts_');
      final result = await drive([
        'chart',
        '--out-dir',
        dir.path,
        '--store',
        store.path,
      ]);

      result.exitCode.should.be(0);
      final summary = jsonOf(result);
      summary['count'].should.be(1);
      File('${dir.path}/a-sample.svg').existsSync().should.be(true);
      await dir.delete(recursive: true);
    },
  );

  test(
    'Given the text output flag, when driven, then a person gets prose',
    () async {
      final result = await drive([
        'timeline',
        'a-sample',
        '--store',
        store.path,
        '--output',
        'text',
      ]);

      result.exitCode.should.be(0);
      final out = result.stdout as String;
      out.should.contain('A Sample (a-sample)');
      out.should.contain('lanes: Lea, Sam');
    },
  );

  test(
    'Given a story, when noted, then a note with a note_hash lands where asked',
    () async {
      final out = File('${store.path}/a-sample.md');
      final result = await drive([
        'note',
        'a-sample',
        '--store',
        store.path,
        '--out',
        out.path,
        '--output',
        'json',
      ]);

      result.exitCode.should.be(0);
      final text = out.readAsStringSync();
      text.should.contain('note_hash:');
      text.should.contain('- **on screen:**');
      jsonOf(result)['note_hash'].should.not.beNull();
    },
  );

  test(
    'Given a note with a hand edit, when regenerated, then it is refused',
    () async {
      final out = File('${store.path}/a-sample.md');
      await drive([
        'note',
        'a-sample',
        '--store',
        store.path,
        '--out',
        out.path,
      ]);
      final edited = '${out.readAsStringSync()}\nstray prose\n';
      out.writeAsStringSync(edited);

      final result = await drive([
        'note',
        'a-sample',
        '--store',
        store.path,
        '--out',
        out.path,
        '--output',
        'json',
      ]);

      result.exitCode.should.be(1);
      (jsonOf(result)['refused']! as String).should.contain('hand edits');
      out.readAsStringSync().should.be(edited);
    },
  );

  test(
    'Given a note with an edited machine field, when promoted, then the store changes and stays canonical',
    () async {
      final out = File('${store.path}/a-sample.md');
      await drive([
        'note',
        'a-sample',
        '--store',
        store.path,
        '--out',
        out.path,
      ]);
      out.writeAsStringSync(
        out.readAsStringSync().replaceFirst('first line', 'first line edited'),
      );

      final promoted = await drive([
        'note',
        'a-sample',
        '--store',
        store.path,
        '--out',
        out.path,
        '--promote',
      ]);

      promoted.exitCode.should.be(0);
      File(
        '${store.path}/a-sample.yaml',
      ).readAsStringSync().should.contain('first line edited');

      final formatted = await drive([
        'format',
        '--store',
        store.path,
        '--output',
        'json',
      ]);
      formatted.exitCode.should.be(0);
      jsonOf(formatted)['canonical'].should.be(1);
    },
  );

  test(
    'Given the check flag, when driven, then the store round-trips through notes',
    () async {
      final result = await drive([
        'note',
        '--check',
        '--store',
        store.path,
        '--output',
        'json',
      ]);

      result.exitCode.should.be(0);
      final answer = jsonOf(result);
      answer['count'].should.be(1);
      answer['differing'].should.be(0);
    },
  );

  test(
    'Given no key and no flag, when noted, then it is a usage error',
    () async {
      final result = await drive(['note', '--store', store.path]);
      result.exitCode.should.be(64);
    },
  );

  test(
    'Given the page verb, when driven, then it builds the standalone page',
    () async {
      final out = File('${store.path}/a-sample.html');
      final result = await drive([
        'page',
        'a-sample',
        '--store',
        store.path,
        '--out',
        out.path,
        '--output',
        'json',
      ]);

      result.exitCode.should.be(0);
      final answer = jsonOf(result);
      answer['beats'].should.be(6);
      answer['svg_tags'].should.be(3);
      answer['beat_links'].should.be(18);
      out.existsSync().should.be(true);
      out.readAsStringSync().should.contain('<!doctype html>');
    },
  );

  test(
    'Given the page verb with --stdout, when driven, then the page prints alone',
    () async {
      final result = await drive([
        'page',
        'a-sample',
        '--store',
        store.path,
        '--stdout',
      ]);

      result.exitCode.should.be(0);
      (result.stdout as String).should.contain('<!doctype html>');
    },
  );

  test(
    'Given no key and no flag, when paged, then it is a usage error',
    () async {
      final result = await drive(['page', '--store', store.path]);
      result.exitCode.should.be(64);
    },
  );

  test(
    'Given the committed notes, when the repo store is rendered, then every '
    'note is one the loop writes — no stale note survives (ALL-79)',
    () async {
      // The repo root sits three levels up from this package, the same
      // convention the render suite's corpus_paths.dart uses for `stories/`.
      final repo = Directory('${Directory.current.path}/../../..');
      final repoStore = Directory('${repo.path}/stories');
      final committed = Directory('${repo.path}/out/notes');
      if (!repoStore.existsSync() || !committed.existsSync()) {
        markTestSkipped('repo store or notes directory not present');
        return;
      }

      final fresh = await Directory.systemTemp.createTemp('alluvial_notes_');
      addTearDown(() async {
        if (fresh.existsSync()) await fresh.delete(recursive: true);
      });
      final result = await drive([
        'note',
        '--out-dir',
        fresh.path,
        '--store',
        repoStore.path,
        '--force',
      ]);
      result.exitCode.should.be(0);

      Map<String, String> notesIn(Directory dir) => {
        for (final entry in dir.listSync().whereType<File>())
          entry.uri.pathSegments.last: entry.readAsStringSync(),
      };

      final expected = notesIn(fresh);
      final actual = notesIn(committed);
      (actual.keys.toList()..sort()).should.be(expected.keys.toList()..sort());
      for (final entry in expected.entries) {
        if (actual[entry.key] != entry.value) {
          fail('out/notes/${entry.key} is not what `alluvial note` writes');
        }
      }
    },
  );
}
