import 'package:alluvial_domain/alluvial_domain.dart';
import 'package:fpdart/fpdart.dart';

import 'models/format_report.dart';
import 'save_story.dart';

/// Rewrites stories in the canonical form, and — the part that matters —
/// answers whether any of them would change at all.
///
/// The compare is the point. A dry run that reports `would-write` for every
/// story that merely validates cannot answer "is this store canonical?", and
/// the store is hand-authored by design, so nothing else stops a hand-edit from
/// drifting it into a second shape. Here the intended bytes are put in hand
/// (through [StoryDatasource.canonicalText], the same body the write would
/// produce) and compared with what is stored, so the answer is about bytes and
/// not about the validator.
///
/// The store is the only layer that can see bytes, which is why this use case
/// takes the datasource rather than reaching for it through the repository.
final class FormatStories {
  /// Creates the use case over [repository], [codec] and [datasource].
  const FormatStories(this._repository, this._codec, this._datasource);

  final StoryRepository _repository;
  final StoryCodec _codec;
  final StoryDatasource _datasource;

  /// Every story named by [keys] (or the whole store), with what happened.
  ///
  /// With [apply] false nothing is written; with it true only the stories whose
  /// bytes actually change are written.
  Future<Either<DomainFailure, List<FormatReport>>> call({
    List<String> keys = const [],
    bool apply = false,
  }) async {
    final List<String> wanted;
    if (keys.isNotEmpty) {
      wanted = keys;
    } else {
      final listed = await _repository.list();
      if (listed.isLeft()) return Left(listed.getLeft().toNullable()!);
      wanted = listed
          .getRight()
          .toNullable()!
          .map((summary) => summary.key)
          .toList();
    }

    final reports = <FormatReport>[];
    for (final key in wanted) {
      reports.add(await _one(key, apply: apply));
    }
    return Right(reports);
  }

  Future<FormatReport> _one(String key, {required bool apply}) async {
    final loaded = await _repository.load(key);
    final readFailure = loaded.getLeft().toNullable();
    if (readFailure != null) {
      return (key: key, outcome: FormatOutcome.unreadable, detail: readFailure.describe);
    }
    final story = loaded.getRight().toNullable()!;

    // The intended output, in hand before any decision to write.
    final intended = await _datasource.canonicalText(key, _codec.encode(story)).run();
    final intendedFailure = intended.getLeft().toNullable();
    if (intendedFailure != null) {
      return (key: key, outcome: FormatOutcome.unreadable, detail: intendedFailure.detail);
    }
    final canonical = intended.getRight().toNullable()!;

    final findings = const StoryValidator().validate(story);
    final errors = findings.where((finding) => !finding.isWarning).toList();
    if (errors.isNotEmpty) {
      return (
        key: key,
        outcome: apply ? FormatOutcome.refused : FormatOutcome.wouldRefuse,
        detail: errors.first.describe,
      );
    }

    final stored = await _datasource.storedText(key).run();
    final storedFailure = stored.getLeft().toNullable();
    if (storedFailure != null) {
      return (key: key, outcome: FormatOutcome.unreadable, detail: storedFailure.detail);
    }
    if (stored.getRight().toNullable()! == canonical) {
      return (key: key, outcome: FormatOutcome.canonical, detail: null);
    }
    if (!apply) {
      return (key: key, outcome: FormatOutcome.wouldWrite, detail: null);
    }

    final saved = await SaveStory(_repository).call(story: story, key: key);
    final writeFailure = saved.getLeft().toNullable();
    return writeFailure == null
        ? (key: key, outcome: FormatOutcome.written, detail: null)
        : (key: key, outcome: FormatOutcome.refused, detail: writeFailure.describe);
  }
}
