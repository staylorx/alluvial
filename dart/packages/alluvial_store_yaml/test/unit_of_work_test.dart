import 'dart:io';

import 'package:alluvial_domain/alluvial_domain.dart';
import 'package:alluvial_store_yaml/alluvial_store_yaml.dart';
import 'package:fpdart/fpdart.dart';
import 'package:shouldly/shouldly.dart';
import 'package:test/test.dart';

/// A folder store whose [failAt]-th write fails.
///
/// It exists to make a failure PARTWAY happen on purpose: a batch that is one
/// unit must leave the store exactly as it was when the third of five writes
/// cannot land, and this is how the test creates that third write.
final class _FailingWrite implements StoryDatasource {
  _FailingWrite(this.inner, this.failAt);

  final StoryDatasource inner;
  final int failAt;
  int writes = 0;

  @override
  TaskEither<DatasourceFailure, Unit> write(
    String slug,
    Map<String, Object?> document,
  ) {
    writes++;
    if (writes == failAt) {
      return TaskEither<DatasourceFailure, Unit>(
        () async => Either.left(DocumentUnwritable(slug, 'injected failure')),
      );
    }
    return inner.write(slug, document);
  }

  @override
  TaskEither<DatasourceFailure, List<String>> slugs() => inner.slugs();

  @override
  TaskEither<DatasourceFailure, Map<String, Object?>> read(String slug) =>
      inner.read(slug);

  @override
  TaskEither<DatasourceFailure, String> canonicalText(
    String slug,
    Map<String, Object?> document,
  ) => inner.canonicalText(slug, document);

  @override
  TaskEither<DatasourceFailure, String> storedText(String slug) =>
      inner.storedText(slug);

  @override
  TaskEither<DatasourceFailure, String?> rawText(String slug) =>
      inner.rawText(slug);

  @override
  TaskEither<DatasourceFailure, Unit> writeRaw(String slug, String? text) =>
      inner.writeRaw(slug, text);
}

void main() {
  late Directory store;

  setUp(() async {
    store = await Directory.systemTemp.createTemp('alluvial_uow_');
  });

  tearDown(() async {
    if (store.existsSync()) await store.delete(recursive: true);
  });

  Map<String, Object?> document(String slug, String title) => {
    'slug': slug,
    'title': title,
  };

  String textOf(String slug) =>
      File('${store.path}/$slug.yaml').readAsStringSync();

  /// Three stories on disk, each with a known original text.
  Future<Map<String, String>> seed() async {
    final real = YamlFolderDatasource(directory: store.path);
    for (final slug in ['one', 'two', 'three']) {
      await real.write(slug, document(slug, 'Original $slug')).run();
    }
    return {
      for (final slug in ['one', 'two', 'three']) slug: textOf(slug),
    };
  }

  List<StoryWrite> batchOf(String label) => [
    for (final slug in ['one', 'two', 'three'])
      (key: slug, document: document(slug, '$label $slug')),
  ];

  group('bufferingUnitOfWork', () {
    test(
      'Given a batch whose second write fails, when committed, then the store is exactly as it was',
      () async {
        final before = await seed();
        final unit = bufferingUnitOfWork(
          _FailingWrite(YamlFolderDatasource(directory: store.path), 2),
        );

        final result = await unit(batchOf('Changed'));

        result.isLeft().should.be(true);
        for (final slug in before.keys) {
          textOf(slug).should.be(before[slug]!);
        }
      },
    );

    test(
      'Given a batch that all lands, when committed, then every write is there',
      () async {
        await seed();
        final unit = bufferingUnitOfWork(
          YamlFolderDatasource(directory: store.path),
        );

        final result = await unit(batchOf('Changed'));

        result.isRight().should.be(true);
        for (final slug in ['one', 'two', 'three']) {
          textOf(slug).should.contain('Changed $slug');
        }
      },
    );

    test(
      'Given a key the store did not have, when the batch rolls back, then it is absent again',
      () async {
        await seed();
        final unit = bufferingUnitOfWork(
          _FailingWrite(YamlFolderDatasource(directory: store.path), 2),
        );

        await unit([
          (key: 'brand-new', document: document('brand-new', 'Fresh')),
          (key: 'two', document: document('two', 'Changed two')),
        ]);

        File('${store.path}/brand-new.yaml').existsSync().should.be(false);
      },
    );
  });

  group('noOpUnitOfWork', () {
    test(
      'Given a store that cannot roll back, when a write fails partway, then it says so by leaving the half-write',
      () async {
        // The honest contrast: this is exactly the state the buffering unit
        // exists to prevent, and the reason the choice is made at the
        // composition root rather than left implicit.
        final before = await seed();
        final unit = noOpUnitOfWork(
          _FailingWrite(YamlFolderDatasource(directory: store.path), 2),
        );

        final result = await unit(batchOf('Changed'));

        result.isLeft().should.be(true);
        textOf('one').should.not.be(before['one']!);
      },
    );
  });
}
