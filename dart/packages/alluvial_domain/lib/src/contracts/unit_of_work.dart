import 'package:fpdart/fpdart.dart';

import '../contracts/story_datasource.dart';
import '../failures/domain_failure.dart';

/// One document a batch wants written, under the key it belongs at.
typedef StoryWrite = ({String key, Map<String, Object?> document});

/// The transaction seam, on the OPERATION (§5.5).
///
/// A use case that must be all-or-nothing takes one of these as a required
/// constructor dependency, so "this batch is one unit" is stated where the
/// object graph is built rather than implied by the loop inside the command.
/// The repository contract stays plain: it is the OPERATION that is
/// transactional, not every read and write.
///
/// A store that cannot roll back says so once, by wiring [noOpUnitOfWork]. A
/// non-transactional store emulates by buffering and committing whole (§5.6) —
/// [bufferingUnitOfWork].
typedef UnitOfWork =
    Future<Either<DomainFailure, Unit>> Function(List<StoryWrite> writes);

/// Applies [writes] one at a time, with no rollback.
///
/// The honest "this store cannot roll back" wiring. It exists so a store that
/// cannot do better says so in one place, at the composition root, instead of
/// leaving a half-applied batch as an accident of the code.
UnitOfWork noOpUnitOfWork(StoryDatasource datasource) => (writes) async {
  for (final write in writes) {
    final result = await datasource.write(write.key, write.document).run();
    final failure = result.getLeft().toNullable();
    if (failure != null) {
      return Either<DomainFailure, Unit>.left(
        StoryNotWritable(write.key, failure.detail),
      );
    }
  }
  return Either<DomainFailure, Unit>.right(unit);
};

/// Emulates a transaction over a store that has none: buffer, then commit whole.
///
/// Every write is in hand before the first one lands, and each key's PREVIOUS
/// text is captured before it is touched. If a write fails partway the captured
/// texts are put back, so the batch either all lands or the store is left
/// exactly as it was — which is the whole point of a bulk write being one unit.
UnitOfWork bufferingUnitOfWork(StoryDatasource datasource) => (writes) async {
  final prior = <String, String?>{};
  for (final write in writes) {
    final text = await datasource.rawText(write.key).run();
    final failure = text.getLeft().toNullable();
    if (failure != null) {
      return Either<DomainFailure, Unit>.left(
        StoreUnavailable(failure.location, failure.detail),
      );
    }
    prior[write.key] = text.getRight().toNullable();
  }

  for (final write in writes) {
    final result = await datasource.write(write.key, write.document).run();
    final failure = result.getLeft().toNullable();
    if (failure == null) continue;
    await _putBack(datasource, prior);
    return Either<DomainFailure, Unit>.left(
      StoryNotWritable(write.key, failure.detail),
    );
  }
  return Either<DomainFailure, Unit>.right(unit);
};

/// Restores every captured text, best effort — the failure being reported is the
/// write that broke, not the undo.
Future<void> _putBack(
  StoryDatasource datasource,
  Map<String, String?> prior,
) async {
  for (final entry in prior.entries) {
    await datasource.writeRaw(entry.key, entry.value).run();
  }
}
