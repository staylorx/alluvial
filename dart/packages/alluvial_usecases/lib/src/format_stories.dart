import 'package:alluvial_domain/alluvial_domain.dart';
import 'package:fpdart/fpdart.dart';

import 'models/format_report.dart';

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
///
/// A write pass is ONE UNIT OF WORK (§5.5, §5.6): every write is buffered with
/// its intended bytes in hand and handed to [UnitOfWork] together, so a failure
/// partway — disk full, permissions — leaves the store exactly as it was rather
/// than half-formatted. The unit is a required constructor dependency, so which
/// store can roll back and which emulates is decided at the composition root.
final class FormatStories {
  /// Creates the use case over [repository], [codec], [datasource] and
  /// [unitOfWork].
  const FormatStories(
    this._repository,
    this._codec,
    this._datasource,
    this._unitOfWork,
  );

  final StoryRepository _repository;
  final StoryCodec _codec;
  final StoryDatasource _datasource;
  final UnitOfWork _unitOfWork;

  /// Every story named by [keys] (or the whole store), with what happened.
  ///
  /// With [apply] false nothing is written; with it true only the stories whose
  /// bytes actually change are written, as one unit.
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
    final pending = <StoryWrite>[];
    for (final key in wanted) {
      final loaded = await _repository.load(key);
      final readFailure = loaded.getLeft().toNullable();
      if (readFailure != null) {
        reports.add((
          key: key,
          outcome: FormatOutcome.unreadable,
          detail: readFailure.describe,
        ));
        continue;
      }
      final story = loaded.getRight().toNullable()!;
      final encoded = _codec.encode(story);

      final findings = const StoryValidator().validate(story);
      final errors = findings.where((finding) => !finding.isWarning).toList();
      if (errors.isNotEmpty) {
        reports.add((
          key: key,
          outcome: apply ? FormatOutcome.refused : FormatOutcome.wouldRefuse,
          detail: errors.first.describe,
        ));
        continue;
      }

      // The intended output, in hand before any decision to write.
      final intended = await _datasource.canonicalText(key, encoded).run();
      final intendedFailure = intended.getLeft().toNullable();
      if (intendedFailure != null) {
        reports.add((
          key: key,
          outcome: FormatOutcome.unreadable,
          detail: intendedFailure.detail,
        ));
        continue;
      }

      final stored = await _datasource.storedText(key).run();
      final storedFailure = stored.getLeft().toNullable();
      if (storedFailure != null) {
        reports.add((
          key: key,
          outcome: FormatOutcome.unreadable,
          detail: storedFailure.detail,
        ));
        continue;
      }

      if (stored.getRight().toNullable()! ==
          intended.getRight().toNullable()!) {
        reports.add((key: key, outcome: FormatOutcome.canonical, detail: null));
        continue;
      }
      if (!apply) {
        reports.add((
          key: key,
          outcome: FormatOutcome.wouldWrite,
          detail: null,
        ));
        continue;
      }
      // Provisional: a buffered write is not a write that happened. The outcome
      // is decided when the unit commits.
      pending.add((key: key, document: encoded));
      reports.add((key: key, outcome: FormatOutcome.wouldWrite, detail: null));
    }

    if (!apply || pending.isEmpty) return Right(reports);

    final committed = await _unitOfWork(pending);
    final failure = committed.getLeft().toNullable();
    final buffered = {for (final write in pending) write.key};
    final outcome = failure == null
        ? FormatOutcome.written
        : FormatOutcome.refused;
    final detail = failure?.describe;

    return Right([
      for (final report in reports)
        buffered.contains(report.key) &&
                report.outcome == FormatOutcome.wouldWrite
            ? (key: report.key, outcome: outcome, detail: detail)
            : report,
    ]);
  }
}
