// The frozen reference corpus's manifest, as the renderer suites read it.
//
// The manifest lists every committed golden artifact with its SHA-256 and the
// counts the suites check, so the gate cannot go stale or pass vacuously: a
// missing, added or hand-edited golden is a failure, not a silent skip (ALL-81).
import 'dart:convert';
import 'dart:io';

import 'corpus_paths.dart';

/// The committed goldens' manifest (`test/goldens/manifest.json`).
final class GoldensManifest {
  /// Creates a manifest from its decoded fields.
  const GoldensManifest({
    required this.format,
    required this.braids,
    required this.twoClock,
    required this.counts,
    required this.sha256,
  });

  /// The manifest format tag this reader understands.
  static const String expectedFormat = 'alluvial-reference-goldens/1';

  /// The format tag the file carries.
  final String format;

  /// Every braid story with a golden set (default, colour-blind, mini, ito, spec).
  final List<String> braids;

  /// Every two-clock story with a golden SVG.
  final List<String> twoClock;

  /// Artifact counts: `svg`, `spec`, `numbers_rows`.
  final Map<String, int> counts;

  /// SHA-256 of every committed golden file, keyed by its relative path.
  final Map<String, String> sha256;

  /// Read the manifest, or throw with the path when it is not there: the corpus
  /// is committed now, so a missing fixture is a broken checkout, not a reason
  /// to skip the gate.
  static GoldensManifest load() {
    final file = File(manifestPath);
    if (!file.existsSync()) {
      throw StateError(
        'goldens manifest missing at $manifestPath — the reference corpus is '
        'committed; restore it or run `dart run tool/render_goldens.dart`',
      );
    }
    final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    return GoldensManifest(
      format: json['format']! as String,
      braids: (json['braids']! as List).cast<String>(),
      twoClock: (json['two_clock']! as List).cast<String>(),
      counts: (json['counts']! as Map).cast<String, int>(),
      sha256: (json['sha256']! as Map).cast<String, String>(),
    );
  }
}
