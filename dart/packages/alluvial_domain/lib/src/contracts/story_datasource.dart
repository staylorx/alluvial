import 'package:fpdart/fpdart.dart';

import '../failures/datasource_failure.dart';

/// Mechanical document I/O: list keys, read a document, write a document.
///
/// A datasource is deliberately dumb — it moves mappings in and out of a
/// backing store and knows nothing about what they mean. Two adapters over one
/// contract (a folder of files, and memory) prove the contract is not shaped
/// around either one.
abstract interface class StoryDatasource {
  /// Every story key the store holds, sorted.
  TaskEither<DatasourceFailure, List<String>> slugs();

  /// The raw document stored under [slug].
  TaskEither<DatasourceFailure, Map<String, Object?>> read(String slug);

  /// Writes [document] under [slug], replacing anything already there.
  TaskEither<DatasourceFailure, Unit> write(
    String slug,
    Map<String, Object?> document,
  );

  /// The exact text [write] would put at [slug], without writing it.
  ///
  /// For a store that keeps authored files this is the canonical layout with
  /// the file's own leading comment block preserved — the same body [write]
  /// computes. Comparing it with [storedText] is the honest answer to "would a
  /// write change anything?", which is what `format` reports and what the
  /// canonical-store gate reads. It lives on the datasource because this is the
  /// only layer that can see bytes; the repository contract stays plain.
  TaskEither<DatasourceFailure, String> canonicalText(
    String slug,
    Map<String, Object?> document,
  );

  /// The text [slug] holds right now, or the empty string when it holds
  /// nothing. The other half of the compare [canonicalText] starts.
  TaskEither<DatasourceFailure, String> storedText(String slug);

  /// The exact text at [slug], or null when nothing is stored there.
  ///
  /// [storedText] is this answer with absence collapsed to the empty string. A
  /// batch that has to PUT A FILE BACK cannot work from that: "was empty" and
  /// "was not there" restore to different stores. So the undo asks this.
  TaskEither<DatasourceFailure, String?> rawText(String slug);

  /// Puts [text] at [slug] exactly, or removes [slug] when [text] is null.
  ///
  /// The undo of a buffered commit (§5.6) and nothing else. It writes bytes a
  /// caller already holds, so it deliberately does not re-derive them from a
  /// document — that would make the undo depend on the very encoding the commit
  /// was changing.
  TaskEither<DatasourceFailure, Unit> writeRaw(String slug, String? text);
}
