import 'dart:convert';
import 'dart:io';

import 'package:alluvial_domain/alluvial_domain.dart';
import 'package:alluvial_render/alluvial_render.dart';
import 'package:alluvial_usecases/alluvial_usecases.dart';

import '../output_format.dart';
import '../store_command.dart';
import '../views.dart';

/// `alluvial note <key>` — the story's readable editing surface, and back.
///
/// Renders a story's stored document as a Markdown note (the note ↔ data loop,
/// ALL-60): the frontmatter, the cast table and the `### n · BEAT` bullets are
/// the machine fields, and everything else is free text. The note carries a
/// `note_hash` over its editable half, so regenerating a note that has been
/// hand-edited is REFUSED rather than clobbered — `--force` overrides, and
/// `--promote` writes the edited note back into the store.
///
/// Nothing outside the note directory is ever touched by a render, and the note
/// directory defaults beside the store (`<store>/../out/notes`). A story the
/// note cannot round-trip losslessly (a hand-tuned `groups` layout, a `blurb`)
/// is SKIPPED with its reason, never written partly.
final class NoteCommand extends StoreCommand {
  /// Creates the verb over a store factory.
  NoteCommand(super.repository) {
    argParser
      ..addOption('out', help: 'Write the note to this file.')
      ..addOption(
        'out-dir',
        help: 'Write a note for every story into this directory.',
      )
      ..addOption(
        'notes',
        help: 'The notes directory (default: <store>/../out/notes).',
      )
      ..addFlag(
        'stdout',
        help: 'Print the note instead of writing it.',
        negatable: false,
      )
      ..addFlag(
        'force',
        help: 'Regenerate even when a note has hand edits.',
        negatable: false,
      )
      ..addFlag(
        'promote',
        help: 'Read the note back and write the store from it.',
        negatable: false,
      )
      ..addFlag(
        'check',
        help: 'Round-trip every braid story through a note and report.',
        negatable: false,
      );
  }

  @override
  String get name => 'note';

  @override
  String get description =>
      'Render a story as an editable Markdown note (with a note_hash guard), '
      'promote an edited note back into the store, or check the loop.';

  /// The codec this verb drives.
  static const StoryNote _note = StoryNote();

  @override
  Future<int> execute() async {
    if (argResults!['check'] as bool) return _check();
    final outDir = argResults!['out-dir'] as String?;
    if (outDir != null) return _renderAll(outDir);
    if (argResults!['promote'] as bool) return _promote();
    final key = argResults!.rest.isEmpty ? null : argResults!.rest.first;
    if (key == null) {
      stderr.writeln(
        'note needs a story key, --out-dir <dir>, --check or --promote:\n'
        '  alluvial note when-harry-met-sally --store stories',
      );
      return 64;
    }
    return _renderOne(key);
  }

  String get _notesDir =>
      (argResults!['notes'] as String?) ?? '$directory/../out/notes';

  Future<int> _renderOne(String key) async {
    final loaded = await LoadStory(open()).call(slug: key);
    final failure = loaded.getLeft().toNullable();
    if (failure != null) {
      stdout.writeln(jsonEncode(failureJson(failure)));
      return 1;
    }
    final story = loaded.getRight().toNullable()!;
    final document = const StoryDocumentCodec().encode(story);
    final unsupported = _note.unsupportedReason(document);
    if (unsupported != null) {
      stdout.writeln(jsonEncode({'key': key, 'skipped': unsupported}));
      return 1;
    }
    final text = _note.render(document);

    if (argResults!['stdout'] as bool) {
      stdout.write(text);
      return 0;
    }

    final target = (argResults!['out'] as String?) ?? '$_notesDir/$key.md';
    final guard = _guard(target);
    if (guard != null) {
      stdout.writeln(
        jsonEncode({'key': key, 'refused': guard, 'path': target}),
      );
      return 1;
    }
    File(target)
      ..createSync(recursive: true)
      ..writeAsStringSync(text);

    if (format == OutputFormat.json) {
      stdout.writeln(
        jsonEncode({
          'key': key,
          'title': story.title,
          'path': target,
          'note_bytes': text.length,
          'note_hash': _note.storedHash(text),
        }),
      );
    } else {
      stdout.writeln('wrote $target (${text.length} bytes)');
    }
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
    final skipped = <Map<String, Object?>>[];
    final refused = <Map<String, Object?>>[];
    for (final summary in summaries) {
      final loaded = await LoadStory(open()).call(slug: summary.key);
      final story = loaded.getRight().toNullable();
      if (story == null) continue;
      if (story.shape != StoryShape.braid) continue;
      final document = const StoryDocumentCodec().encode(story);
      final unsupported = _note.unsupportedReason(document);
      if (unsupported != null) {
        skipped.add({'key': summary.key, 'reason': unsupported});
        continue;
      }
      final path = '${target.path}/${summary.key}.md';
      final guard = _guard(path);
      if (guard != null) {
        refused.add({'key': summary.key, 'reason': guard});
        continue;
      }
      final text = _note.render(document);
      File(path).writeAsStringSync(text);
      written.add({
        'key': summary.key,
        'path': path,
        'note_bytes': text.length,
      });
    }
    stdout.writeln(
      format == OutputFormat.json
          ? jsonEncode({
              'directory': target.path,
              'written': written.length,
              'skipped': skipped.length,
              'refused': refused.length,
              'stories': written,
              'skips': skipped,
              'refusals': refused,
            })
          : 'wrote ${written.length} note(s) into ${target.path}'
                '${skipped.isEmpty ? '' : ', ${skipped.length} skipped'}'
                '${refused.isEmpty ? '' : ', ${refused.length} refused'}',
    );
    return written.isEmpty ? 1 : 0;
  }

  Future<int> _promote() async {
    final key = argResults!.rest.isEmpty ? null : argResults!.rest.first;
    if (key == null) {
      stderr.writeln('--promote needs a story key.');
      return 64;
    }
    final path = (argResults!['out'] as String?) ?? '$_notesDir/$key.md';
    final file = File(path);
    if (!file.existsSync()) {
      stdout.writeln(
        jsonEncode({'error': 'note-not-found', 'message': 'no note at $path'}),
      );
      return 1;
    }
    final parsed = _note.parse(file.readAsStringSync(), film: key);
    final parseFailure = parsed.getLeft().toNullable();
    if (parseFailure != null) {
      stdout.writeln(
        jsonEncode({
          'error': 'note-unreadable',
          'message': parseFailure.describe,
        }),
      );
      return 1;
    }
    final decoded = const StoryDocumentCodec().decode(
      parsed.getRight().toNullable()!,
    );
    final decodeFailure = decoded.getLeft().toNullable();
    if (decodeFailure != null) {
      stdout.writeln(
        jsonEncode({
          'error': 'note-invalid',
          'message': decodeFailure.describe,
        }),
      );
      return 1;
    }
    final saved = await SaveStory(
      open(),
    ).call(story: decoded.getRight().toNullable()!, key: key);
    final saveFailure = saved.getLeft().toNullable();
    if (saveFailure != null) {
      stdout.writeln(jsonEncode(failureJson(saveFailure)));
      return 1;
    }
    stdout.writeln(
      format == OutputFormat.json
          ? jsonEncode({'key': key, 'promoted_from': path})
          : 'wrote $directory/$key.yaml from $path',
    );
    return 0;
  }

  Future<int> _check() async {
    final listed = await ListStories(open()).call();
    final summaries = listed.getRight().toNullable();
    if (summaries == null) {
      stdout.writeln(jsonEncode(failureJson(listed.getLeft().toNullable()!)));
      return 1;
    }
    final reports = <Map<String, Object?>>[];
    var differing = 0;
    for (final summary in summaries) {
      final loaded = await LoadStory(open()).call(slug: summary.key);
      final story = loaded.getRight().toNullable();
      if (story == null || story.shape != StoryShape.braid) continue;
      final document = const StoryDocumentCodec().encode(story);
      final unsupported = _note.unsupportedReason(document);
      if (unsupported != null) {
        reports.add({
          'key': summary.key,
          'outcome': 'skip',
          'detail': unsupported,
        });
        continue;
      }
      final parsed = _note.parse(_note.render(document), film: summary.key);
      final parseFailure = parsed.getLeft().toNullable();
      if (parseFailure != null) {
        differing += 1;
        reports.add({
          'key': summary.key,
          'outcome': 'diff',
          'detail': parseFailure.describe,
        });
        continue;
      }
      final again = const StoryDocumentCodec().decode(
        parsed.getRight().toNullable()!,
      );
      final second = again.getRight().toNullable();
      final sameData =
          second != null &&
          jsonEncode(const StoryDocumentCodec().encode(second)) ==
              jsonEncode(document);
      final sameChart =
          second != null &&
          renderFilmChart(story).svg == renderFilmChart(second).svg;
      if (sameData && sameChart) {
        reports.add({'key': summary.key, 'outcome': 'ok'});
      } else {
        differing += 1;
        reports.add({
          'key': summary.key,
          'outcome': 'diff',
          'detail': 'data-identical: $sameData, chart-identical: $sameChart',
        });
      }
    }
    stdout.writeln(
      format == OutputFormat.json
          ? jsonEncode({
              'count': reports.length,
              'differing': differing,
              'stories': reports,
            })
          : reports
                .map(
                  (r) =>
                      '${'${r['outcome']}'.toUpperCase().padRight(5)} ${r['key']}'
                      '${r['detail'] == null ? '' : ' — ${r['detail']}'}',
                )
                .join('\n'),
    );
    return differing == 0 ? 0 : 1;
  }

  /// The refusal that stops a regeneration clobbering a hand-edited note.
  ///
  /// Null means "safe to write": the file is absent, or its `note_hash` still
  /// matches its body, or the caller passed `--force`.
  String? _guard(String path) {
    final file = File(path);
    if (!file.existsSync()) return null;
    if (argResults!['force'] as bool) return null;
    final existing = file.readAsStringSync();
    final stored = _note.storedHash(existing);
    if (stored == null) {
      return 'the note at $path carries no note_hash — pass --force to '
          'regenerate it';
    }
    if (stored != _note.bodyHash(existing)) {
      return 'the note at $path has hand edits — promote them '
          '(alluvial note <key> --promote) or pass --force';
    }
    return null;
  }
}
