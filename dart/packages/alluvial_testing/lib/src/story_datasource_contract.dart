import 'package:alluvial_domain/alluvial_domain.dart';
import 'package:shouldly/shouldly.dart';
import 'package:test/test.dart';

/// Opens the datasource under test.
typedef OpenDatasource = StoryDatasource Function();

/// The behaviour every story datasource must have, run against each adapter.
///
/// The two text questions — what a write WOULD put there, and what is there
/// now — are what make a dry run honest: `format` decides whether to write by
/// comparing them. If an adapter answered them loosely the compare would be a
/// fiction and the canonical-store gate would be worthless, so both adapters
/// are held to the same rule here.
void storyDatasourceContract({
  required String adapterName,
  required OpenDatasource open,
}) {
  group('StoryDatasource contract: $adapterName', () {
    test(
      'Given nothing stored, when the stored text is asked for, then it is empty',
      () async {
        final stored = await open().storedText('nobody').run();

        stored.isRight().should.be(true);
        stored.getRight().toNullable()!.should.be('');
      },
    );

    test(
      'Given a document written, when the stored text is asked for, then it is what a write would have put there',
      () async {
        final datasource = open();
        final document = <String, Object?>{
          'slug': 'a-sample',
          'title': 'A Sample',
        };
        final intended = await datasource
            .canonicalText('a-sample', document)
            .run();
        intended.isRight().should.be(true);

        await datasource.write('a-sample', document).run();

        final stored = await datasource.storedText('a-sample').run();
        stored
            .getRight()
            .toNullable()!
            .should
            .be(intended.getRight().toNullable()!);
      },
    );

    test(
      'Given a document already stored, when the intended text is asked for again, then the store is a fixed point',
      () async {
        final datasource = open();
        final document = <String, Object?>{
          'slug': 'a-sample',
          'title': 'A Sample',
        };
        await datasource.write('a-sample', document).run();

        final intended = await datasource
            .canonicalText('a-sample', document)
            .run();
        final stored = await datasource.storedText('a-sample').run();

        stored
            .getRight()
            .toNullable()!
            .should
            .be(intended.getRight().toNullable()!);
      },
    );

    test(
      'Given nothing stored, when the raw text is asked for, then it is null rather than empty',
      () async {
        // "was empty" and "was not there" restore to different stores, so the
        // undo cannot work from a spelling that collapses them.
        final raw = await open().rawText('nobody').run();

        raw.isRight().should.be(true);
        (raw.getRight().toNullable() == null).should.be(true);
      },
    );

    test(
      'Given a stored key, when its old text is put back, then the store holds exactly that text',
      () async {
        final datasource = open();
        final first = <String, Object?>{'slug': 'a-sample', 'title': 'First'};
        await datasource.write('a-sample', first).run();
        final original = (await datasource
                .rawText('a-sample')
                .run())
            .getRight()
            .toNullable()!;

        await datasource.write('a-sample', {
          'slug': 'a-sample',
          'title': 'Second',
        }).run();
        await datasource.writeRaw('a-sample', original).run();

        (await datasource.rawText('a-sample').run())
            .getRight()
            .toNullable()!
            .should
            .be(original);
      },
    );

    test(
      'Given a stored key, when null is put back, then the key is gone',
      () async {
        final datasource = open();
        await datasource
            .write('a-sample', <String, Object?>{'slug': 'a-sample'})
            .run();

        await datasource.writeRaw('a-sample', null).run();

        final gone = await datasource.rawText('a-sample').run();

        (gone.getRight().toNullable() == null).should.be(true);
      },
    );
  });
}
