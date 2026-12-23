/// The alluvial story model: the three entities, the failures, and the
/// contracts a store is built on.
///
/// **This package presents FP-style tuples.** Repository calls answer
/// `Future<Either<DomainFailure, T>>`; the datasource seam answers the unrun
/// `TaskEither<DatasourceFailure, T>` — `.run()` it. No exceptions on the seam.
library;

export 'src/codec/story_document_codec.dart';
export 'src/contracts/story_codec.dart';
export 'src/contracts/story_datasource.dart';
export 'src/contracts/story_repository.dart';
export 'src/contracts/unit_of_work.dart';
export 'src/note/md5.dart';
export 'src/note/note_failure.dart';
export 'src/note/story_note.dart';
export 'src/entities/appearance.dart';
export 'src/entities/beat.dart';
export 'src/entities/beat_kind.dart';
export 'src/entities/character.dart';
export 'src/entities/entity_kind.dart';
export 'src/entities/presence_state.dart';
export 'src/entities/story.dart';
export 'src/entities/story_shape.dart';
export 'src/entities/story_summary.dart';
export 'src/entities/expression.dart';
export 'src/failures/datasource_failure.dart';
export 'src/failures/domain_failure.dart';
export 'src/failures/validation_finding.dart';
export 'src/repository/document_story_repository.dart';
export 'src/validation/story_validator.dart';
