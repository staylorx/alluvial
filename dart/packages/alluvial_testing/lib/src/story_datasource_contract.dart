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
  });
}
