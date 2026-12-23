import 'package:fpdart/fpdart.dart';

import 'md5.dart';
import 'note_failure.dart';

/// A story document as a human-readable Markdown note, and back again.
///
/// This is the note ↔ data loop, ported from the repo's Python
/// `scripts/story_note.py` / `scripts/note_to_json.py` (ALL-60). A story's
/// stored document is drawn as a table a person can read and edit — the cast,
/// the beats, and the character-to-beat pairing made explicit — and read back
/// into the document the store is written from.
///
/// Two kinds of line, and the contract between them:
///
///   - **machine fields** (frontmatter scalars, the `order` list, the cast
///     table, and the `- **field:**` bullets under each `### n · BEAT` block)
///     mirror the document exactly. Regenerating the note rewrites these.
///   - **notes** lines and section 5 are free text and are NEVER generated
///     over from the data, so note-taking can never break a story.
///
/// The note carries a `note_hash` in its frontmatter: the MD5 of everything
/// after the frontmatter — the note's editable half. [bodyHash] recomputes it,
/// so a regeneration can tell a hand-edited note from an untouched one and
/// refuse to clobber the edits (the CLI's `--force` overrides). That guard is
/// the point of the loop: the store is the product, and a writer that quietly
/// rewrites it is a writer that loses work.
///
/// The loop covers the fields the note shows. A document carrying anything else
/// — a hand-tuned `groups` layout, a `blurb`, a non-person `kind` — is REFUSED
/// by [unsupportedReason] rather than round-tripped lossily, mirroring the
/// Python refusal of a hand-tuned layout.
final class StoryNote {
  /// Creates the codec.
  const StoryNote();

  /// The frontmatter key the guard reads and [render] writes.
  static const String hashKey = 'note_hash';

  /// The em dash the store uses for "nothing here".
  static const String dash = '—';

  /// The rubric category id → the label a note prints.
  static const Map<String, String> catLabel = <String, String>{
    'chem': 'chemistry (10)',
    'meet': 'meet-cute (5)',
    'bff': 'best friend (5)',
    'breakup': 'breakup (5)',
    'gesture': 'grand gesture (2)',
    'ebert': "Ebert's three (3)",
  };

  /// The label a note prints → the rubric category id.
  static final Map<String, String> labelCat = <String, String>{
    for (final entry in catLabel.entries) entry.value: entry.key,
  };

  /// Top-level document keys the note can round-trip. Anything else means a
  /// story the note would corrupt, so [unsupportedReason] refuses it.
  static const Set<String> supportedKeys = <String>{
    'slug',
    'title',
    'expression',
    'year',
    'runtime_min',
    'rubric',
    'score',
    'score_note',
    'legend_object',
    'never_separate_ok',
    'caption_source',
    'chart_limits',
    'storylines',
    'order',
    'chars',
    'beats',
  };

  /// Keys inside one cast row the note can round-trip.
  static const Set<String> supportedCharKeys = <String>{
    'id',
    'name',
    'width',
    'colour',
  };

  /// Keys inside one beat the note can round-trip.
  static const Set<String> supportedBeatKeys = <String>{
    'name',
    'loc',
    'cap',
    'tag',
    'cats',
    'clusters',
    'enter',
    'stubs',
  };

  /// Renders [document] as the note Markdown, with a `note_hash` over its body.
  String render(Map<String, Object?> document) {
    final slug = _str(document['slug']) ?? '';
    final title = _str(document['title']) ?? slug;
    final year = _str(document['year']) ?? '';
    final beats = _maps(document['beats']);
    final chars = _maps(document['chars']);
    final page = '/stories/$slug/';
    final order = _strList(document['order']);
    final orderIds = order.isEmpty
        ? <String>[for (final c in chars) _str(c['id']) ?? '']
        : order;

    final front = <String>[
      '---',
      'type: ${_str(document['expression']) ?? 'film'}-chart',
      'slug: $slug',
      'title: "$title"',
      if (_present(document['expression']))
        'expression: ${document['expression']}',
      'year: $year',
      if (_present(document['runtime_min']))
        'runtime_min: ${document['runtime_min']}',
      if (_present(document['rubric'])) 'rubric: ${document['rubric']}',
      'rubric_score: ${_present(document['score']) ? document['score'] : ''}',
      if (_present(document['score_note']))
        'score_note: "${document['score_note']}"',
      if (_present(document['legend_object']))
        'legend_object: "${document['legend_object']}"',
      if (_present(document['never_separate_ok']))
        'never_separate_ok: "${document['never_separate_ok']}"',
      'chart_path: $page',
      'lanes: ${chars.length}',
      'beats: ${beats.length}',
      'layout: computed',
      'order:',
      for (final id in orderIds) '  - $id',
    ];

    final body = <String>[
      '',
      '# $title ($year) — beat skeleton',
      '',
      '**${beats.length} beats · ${chars.length} lanes · rubric score '
          '${_present(document['score']) ? document['score'] : dash}**  ·  '
          'page: `$page`  ·  from `stories/$slug.yaml`',
      '',
      '> The chart is drawn from a table, and this is that table.',
      '> Lines marked **bold** are the machine fields the chart builder reads.',
      '> `notes:` lines are yours — free text, never overwritten.',
      '',
      if (_present(document['legend_object'])) ...<String>[
        '*Title object:* ${document['legend_object']}  ',
        '',
      ],
      if (_present(document['score_note'])) ...<String>[
        '*Score note:* ${document['score_note']}  ',
        '',
      ],
      '## 1 · Cast of characters',
      '',
      'Weight is ribbon thickness ≈ screen presence (lead 30–34, second 22–28, '
          'third 16–20, minor 12–15). Beat numbers are 1-based, in story order.',
      '',
      '| # | id | on chart | weight | colour | present in beats | notes |',
      '|---|---|---|---|---|---|---|',
      for (var i = 0; i < chars.length; i++)
        _castRow(document, chars[i], i + 1),
      '',
      'Keep the house palette so the charts look like a set: lead A `#1b57c4`, '
          'lead B `#d0316a`, then `#6e9078`, `#9c6552`, `#b09a4e`, `#8d7fa8`, '
          '`#6f8f96`, `#b08a94`.',
      '',
      '## 2 · Plot beats',
      '',
      '`on screen` is who is standing together, left to right as the chart draws '
          'them. `off page` is everyone else — the renderer hatches them.',
      '',
      for (var i = 0; i < beats.length; i++)
        ..._beatBlock(document, beats[i], i + 1),
      if (_storylines(document).isNotEmpty) ...<String>[
        '## 3 · Storylines',
        '',
        'An ensemble gets one shared lane on the chart, so the individual '
            'threads live here instead. Beat numbers refer to section 2.',
        '',
        '| storyline | in it | beats | notes |',
        '|---|---|---|---|',
        for (final t in _storylines(document))
          '| ${_cell(t['name'])} | '
              '${_cell(_nameList(document, _strList(t['chars'])).join(', '))} | '
              '${_intList(t['beats']).join(', ')} | ${_cell(t['notes'])} |',
        '',
      ],
      '## 4 · Provenance and limits',
      '',
      '- **what the chart cannot show:** ${document['chart_limits'] ?? ''}',
      '- **caption source:** ${document['caption_source'] ?? ''}',
      '',
      '## 5 · Free notes',
      '',
      '> Prose goes here. Nothing below this line is read by the builder, so '
          'write as loosely as you like.',
      '',
      _present(document['notes']) ? '${document['notes']}' : '_nothing yet_',
      '',
    ];

    final bodyText = body.join('\n');
    front
      ..add('$hashKey: ${md5OfUtf8(bodyText)}')
      ..add('---');
    return '${front.join('\n')}\n$bodyText';
  }

  /// Reads a note back into a store document, or explains why it cannot.
  ///
  /// [film] names the story in failure messages.
  Either<NoteParseFailure, Map<String, Object?>> parse(
    String note, {
    String film = '?',
  }) {
    try {
      if (!note.startsWith('---\n')) {
        throw const _NoteError('frontmatter', 'no frontmatter');
      }
      final close = note.indexOf('\n---\n', 4);
      if (close == -1) throw const _NoteError('frontmatter', 'no frontmatter');
      final front = _parseFront(note.substring(4, close));
      if (_str(front['layout']) == 'hand-tuned') {
        throw _NoteError(
          film,
          'layout is hand-tuned — edit stories/$film.yaml directly',
        );
      }
      final sections = _sections(note.substring(close + 5));
      final cast = _parseChars(sections['Cast of characters'] ?? '');
      final beats = _parseBeats(
        sections['Plot beats'] ?? '',
        cast.nameToId,
        film,
      );

      final slug = _str(front['slug']);
      final document = <String, Object?>{
        'slug': slug,
        'title': front['title'] ?? slug,
      };
      for (final key in const ['expression', 'rubric']) {
        if (_present(front[key])) document[key] = front[key];
      }
      for (final key in const ['year', 'runtime_min']) {
        final value = _str(front[key]);
        if (value != null &&
            value.isNotEmpty &&
            value.toLowerCase() != 'none') {
          document[key] = int.tryParse(value) ?? value;
        }
      }
      final score = _str(front['rubric_score']);
      if (score != null && score.isNotEmpty && score.toLowerCase() != 'none') {
        final parsed = int.tryParse(score);
        if (parsed != null) document['score'] = parsed;
      }
      for (final key in const [
        'score_note',
        'legend_object',
        'never_separate_ok',
      ]) {
        if (_present(front[key])) document[key] = front[key];
      }

      final order = _strList(front['order']);
      document['order'] = order.isEmpty
          ? [for (final c in cast.characters) c['id']]
          : order;
      document['chars'] = [
        for (final c in cast.characters)
          {
            for (final e in c.entries)
              if (e.value != null) e.key: e.value,
          },
      ];
      document['beats'] = beats;

      final storylines = _parseStorylines(
        sections['Storylines'],
        cast.nameToId,
      );
      if (storylines != null) document['storylines'] = storylines;

      final provenance = _bullets(sections['Provenance and limits']);
      for (final pair in const [
        ['caption source', 'caption_source'],
        ['what the chart cannot show', 'chart_limits'],
      ]) {
        if (_present(provenance[pair[0]])) {
          document[pair[1]] = provenance[pair[0]];
        }
      }
      return Right(document);
    } on _NoteError catch (error) {
      return Left(NoteParseFailure(error.path, error.message));
    }
  }

  /// The MD5 of a note's editable half — everything after its frontmatter.
  ///
  /// A note with no frontmatter is hashed whole, so the guard still has an
  /// answer rather than silently passing.
  String bodyHash(String note) => md5OfUtf8(_bodyOf(note));

  /// The `note_hash` a note carries, or null when it carries none.
  String? storedHash(String note) {
    if (!note.startsWith('---\n')) return null;
    final close = note.indexOf('\n---\n', 4);
    if (close == -1) return null;
    final match = RegExp(
      '^${RegExp.escape(hashKey)}:[ \\t]*(.*)\$',
      multiLine: true,
    ).firstMatch(note.substring(4, close));
    final value = match?.group(1)?.trim();
    return (value == null || value.isEmpty) ? null : value;
  }

  /// Whether [document] is one the note can carry losslessly; null when it can,
  /// else one sentence naming what it cannot.
  String? unsupportedReason(Map<String, Object?> document) {
    final top = document.keys.where((k) => !supportedKeys.contains(k)).toList();
    if (top.isNotEmpty) {
      return 'the story carries ${top.join(', ')} — the note cannot round-trip '
          'it';
    }
    for (final character in _maps(document['chars'])) {
      final extra = character.keys
          .where((k) => !supportedCharKeys.contains(k))
          .toList();
      if (extra.isNotEmpty) {
        return 'a character carries ${extra.join(', ')} — the note cannot '
            'round-trip it';
      }
    }
    for (final beat in _maps(document['beats'])) {
      final extra = beat.keys
          .where((k) => !supportedBeatKeys.contains(k))
          .toList();
      if (extra.isNotEmpty) {
        return 'a beat carries ${extra.join(', ')} — the note cannot '
            'round-trip it (a hand-tuned `groups` layout is edited in the '
            'store directly)';
      }
    }
    return null;
  }

  // --- rendering helpers ---------------------------------------------------

  String _castRow(
    Map<String, Object?> document,
    Map<String, Object?> character,
    int index,
  ) {
    final numbers = _beatNumbers(document, _str(character['id']) ?? '');
    return '| $index | `${character['id']}` | ${_cell(character['name'])} | '
        '${_present(character['width']) ? character['width'] : dash} | '
        '`${character['colour'] ?? ''}` | '
        '${numbers.isEmpty ? dash : numbers.join(', ')} | '
        '${_cell(character['notes'])} |';
  }

  /// The `### n · NAME` block and its bullets for one beat.
  List<String> _beatBlock(
    Map<String, Object?> document,
    Map<String, Object?> beat,
    int number,
  ) {
    final lines = <String>[
      '### $number · ${beat['name'] ?? ''}',
      '',
      if (beat.containsKey('loc')) '- **at:** ${_cell(beat['loc'])}',
      '- **on screen:** ${_onScreen(document, beat)}',
      '- **off page:** ${_offPage(document, beat)}',
    ];
    final entering = _strList(beat['enter']);
    if (beat.containsKey('enter')) {
      lines.add('- **entering:** ${_nameList(document, entering).join(', ')}');
    }
    final exiting = _strList(beat['stubs']);
    if (beat.containsKey('stubs')) {
      lines.add('- **exiting:** ${_nameList(document, exiting).join(', ')}');
    }
    final cats = _strList(beat['cats']);
    lines
      ..add(
        '- **rubric:** '
        '${cats.isEmpty ? dash : cats.map((c) => catLabel[c] ?? c).join('; ')}',
      )
      ..addAll([
        for (final line in _strList(beat['cap'])) '- **caption:** $line',
      ]);
    if (beat.containsKey('tag')) {
      lines.add('- **tag:** ${_cell(beat['tag'])}');
    }
    lines
      ..add('- **notes:** ${beat['notes'] ?? ''}')
      ..add('');
    return lines;
  }

  String _onScreen(Map<String, Object?> document, Map<String, Object?> beat) {
    final groups = <String>[
      for (final cluster in _clusters(beat))
        _nameList(document, cluster).join(' + '),
    ];
    return groups.isEmpty ? dash : groups.join(' | ');
  }

  String _offPage(Map<String, Object?> document, Map<String, Object?> beat) {
    final present = <String>{for (final c in _clusters(beat)) ...c};
    final rest = [
      for (final c in _maps(document['chars']))
        if (!present.contains(_str(c['id'])))
          _str(c['name']) ?? _str(c['id']) ?? '',
    ];
    return rest.isEmpty ? dash : rest.join(', ');
  }

  /// The 1-based beat numbers a character stands in.
  List<int> _beatNumbers(Map<String, Object?> document, String id) {
    final out = <int>[];
    final beats = _maps(document['beats']);
    for (var i = 0; i < beats.length; i++) {
      final flat = <String>[for (final c in _clusters(beats[i])) ...c];
      if (flat.contains(id)) out.add(i + 1);
    }
    return out;
  }

  List<List<String>> _clusters(Map<String, Object?> beat) {
    final raw = beat['clusters'];
    if (raw is! List) return const [];
    return [for (final row in raw) _strList(row)];
  }

  List<String> _nameList(Map<String, Object?> document, List<String> ids) => [
    for (final id in ids) _nameOf(document, id),
  ];

  String _nameOf(Map<String, Object?> document, String id) {
    for (final c in _maps(document['chars'])) {
      if (_str(c['id']) == id) return _str(c['name']) ?? id;
    }
    return id;
  }

  List<Map<String, Object?>> _storylines(Map<String, Object?> document) =>
      _maps(document['storylines']);

  /// A markdown table cell: no pipes, no newlines.
  String _cell(Object? value) {
    if (value == null) return dash;
    final text = '$value'.replaceAll('|', '/').replaceAll('\n', ' ').trim();
    return text.isEmpty ? dash : text;
  }

  // --- parsing helpers -----------------------------------------------------

  Map<String, Object?> _parseFront(String front) {
    final data = <String, Object?>{};
    String? key;
    for (final line in front.split('\n')) {
      if (RegExp(r'^\s+-\s+').hasMatch(line)) {
        if (key == null) {
          throw const _NoteError('frontmatter', 'list item before any key');
        }
        (data.putIfAbsent(key, () => <String>[]) as List<String>).add(
          line.trim().substring(2).trim(),
        );
        continue;
      }
      final match = RegExp(r'^([A-Za-z_]+):\s*(.*)$').firstMatch(line);
      if (match == null) {
        throw _NoteError('frontmatter', 'unparsable frontmatter line: $line');
      }
      key = match.group(1);
      final currentKey = key!;
      final value = match.group(2)!.trim();
      if (value.isEmpty) {
        data[currentKey] = <String>[]; // a list starts here
      } else if (value.startsWith('"') &&
          value.endsWith('"') &&
          value.length >= 2) {
        data[currentKey] = value.substring(1, value.length - 1);
      } else {
        data[currentKey] = value;
      }
    }
    return data;
  }

  Map<String, String> _sections(String body) {
    final out = <String, String>{};
    final heading = RegExp(r'^##\s+.*?·\s*(.+?)\s*$');
    String? key;
    final buffer = <String>[];
    void flush() {
      final current = key;
      if (current != null) out[current] = buffer.join('\n');
      buffer.clear();
    }

    for (final line in body.split('\n')) {
      final match = heading.firstMatch(line);
      if (match != null) {
        flush();
        key = match.group(1)!.trim();
        continue;
      }
      if (key != null) buffer.add(line);
    }
    flush();
    return out;
  }

  _Cast _parseChars(String section) {
    final characters = <Map<String, Object?>>[];
    final nameToId = <String, String>{};
    for (final line in section.split('\n')) {
      if (!line.startsWith('|') || _isSeparator(line)) continue;
      final cells = _cells(line);
      if (cells.length < 7 || cells[0] == '#') continue;
      final id = cells[1].replaceAll('`', '');
      final name = _scalar(cells[2]);
      characters.add(<String, Object?>{
        'id': id,
        'name': name.isEmpty ? id : name,
        'width': int.tryParse(cells[3]) ?? 0,
        'colour': cells[4].replaceAll('`', ''),
        'notes': _scalar(cells[6]).isEmpty ? null : _scalar(cells[6]),
      });
      nameToId[name.isEmpty ? id : name] = id;
    }
    if (characters.isEmpty) {
      throw const _NoteError('Cast of characters', 'no cast table rows found');
    }
    return _Cast(characters, nameToId);
  }

  List<Map<String, Object?>> _parseBeats(
    String section,
    Map<String, String> nameToId,
    String film,
  ) {
    final beats = <Map<String, Object?>>[];
    final heading = RegExp(r'^###\s+(\d+)\s+·\s+(.*)$', multiLine: true);
    final matches = heading.allMatches(section).toList();
    for (var i = 0; i < matches.length; i++) {
      final name = matches[i].group(2)!.trim();
      final start = matches[i].end;
      final stop = i + 1 < matches.length
          ? matches[i + 1].start
          : section.length;
      final text = section.substring(start, stop);

      final beat = <String, Object?>{'name': name};
      final captions = <String>[];
      for (final bullet in _bulletMatches(text)) {
        final key = bullet.$1;
        final value = bullet.$2;
        if (key == 'at') {
          beat['loc'] = _scalar(value);
        } else if (key == 'on screen') {
          final clusters = <List<String>>[];
          if (value != dash) {
            for (final group in value.split(' | ')) {
              final ids = <String>[];
              for (final who in group.split(' + ')) {
                final character = who.trim();
                if (!nameToId.containsKey(character)) {
                  throw _NoteError(
                    film,
                    'beat "$name": unknown character "$character"',
                  );
                }
                ids.add(nameToId[character]!);
              }
              clusters.add(ids);
            }
          }
          beat['clusters'] = clusters;
        } else if (key == 'entering') {
          beat['enter'] = [
            for (final x in value.split(','))
              if (nameToId.containsKey(x.trim())) nameToId[x.trim()]!,
          ];
        } else if (key == 'exiting') {
          beat['stubs'] = [
            for (final x in value.split(','))
              if (nameToId.containsKey(x.trim())) nameToId[x.trim()]!,
          ];
        } else if (key == 'rubric') {
          beat['cats'] = value == dash
              ? <String>[]
              : [
                  for (final x in value.split(';'))
                    if (labelCat.containsKey(x.trim())) labelCat[x.trim()]!,
                ];
        } else if (key == 'caption') {
          captions.add(value);
        } else if (key == 'tag') {
          beat['tag'] = _scalar(value);
        } else if (key == 'notes') {
          if (_scalar(value).isNotEmpty) beat['notes'] = value;
        }
      }
      beat['cap'] = captions;
      const order = [
        'name',
        'loc',
        'cap',
        'tag',
        'cats',
        'clusters',
        'enter',
        'stubs',
        'notes',
      ];
      beats.add({
        for (final key in order)
          if (beat.containsKey(key)) key: beat[key],
      });
    }
    if (beats.isEmpty) throw _NoteError(film, 'no beat blocks found');
    return beats;
  }

  List<Map<String, Object?>>? _parseStorylines(
    String? section,
    Map<String, String> nameToId,
  ) {
    if (section == null) return null;
    final rows = <Map<String, Object?>>[];
    for (final line in section.split('\n')) {
      if (!line.startsWith('|') || _isSeparator(line)) continue;
      final cells = _cells(line);
      if (cells.length < 4 || cells[0] == 'storyline') continue;
      final ids = [
        for (final x in cells[1].split(','))
          if (nameToId.containsKey(x.trim())) nameToId[x.trim()]!,
      ];
      final numbers = [
        for (final m in RegExp(r'\d+').allMatches(cells[2]))
          int.parse(m.group(0)!),
      ];
      final row = <String, Object?>{
        'name': cells[0],
        'chars': ids,
        'beats': numbers,
      };
      if (_scalar(cells[3]).isNotEmpty) row['notes'] = _scalar(cells[3]);
      rows.add(row);
    }
    return rows.isEmpty ? null : rows;
  }

  Map<String, String> _bullets(String? section) => {
    for (final bullet in _bulletMatches(section ?? '')) bullet.$1: bullet.$2,
  };

  Iterable<(String, String)> _bulletMatches(String text) => RegExp(
    r'^-\s+\*\*(.+?):\*\*\s?(.*)$',
    multiLine: true,
  ).allMatches(text).map((m) => (m.group(1)!, m.group(2)!.trim()));

  List<String> _cells(String line) => [
    for (final cell
        in line.trim().replaceAll(RegExp(r'^\||\|$'), '').split('|'))
      cell.trim(),
  ];

  bool _isSeparator(String line) =>
      line.replaceAll(RegExp(r'[|\- ]'), '').isEmpty;

  String _scalar(String value) {
    final trimmed = value.trim();
    return (trimmed == dash || trimmed.isEmpty) ? '' : trimmed;
  }

  String _bodyOf(String note) {
    if (!note.startsWith('---\n')) return note;
    final close = note.indexOf('\n---\n', 4);
    return close == -1 ? note : note.substring(close + 5);
  }
}

/// A parsed cast: the character rows and the printed-name → id map beats use.
final class _Cast {
  const _Cast(this.characters, this.nameToId);

  final List<Map<String, Object?>> characters;
  final Map<String, String> nameToId;
}

/// A note that cannot be read back, thrown internally and caught in [parse].
final class _NoteError implements Exception {
  const _NoteError(this.path, this.message);

  final String path;
  final String message;

  @override
  String toString() => '$path: $message';
}

bool _present(Object? value) =>
    value != null && '$value'.trim().isNotEmpty && '$value' != 'null';

String? _str(Object? value) => value == null ? null : '$value';

List<String> _strList(Object? value) {
  if (value == null) return const [];
  if (value is String) return value.isEmpty ? const [] : [value];
  if (value is! List) return const [];
  return [for (final row in value) '$row'];
}

List<int> _intList(Object? value) {
  if (value is! List) return const [];
  return [
    for (final row in value)
      if (row is num) row.toInt(),
  ];
}

List<Map<String, Object?>> _maps(Object? value) {
  if (value is! List) return const [];
  return [
    for (final row in value)
      if (row is Map) {for (final e in row.entries) '${e.key}': e.value},
  ];
}
