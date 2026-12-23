import 'dart:convert';

import 'package:alluvial_domain/alluvial_domain.dart';
import 'package:shouldly/shouldly.dart';
import 'package:test/test.dart';

const codec = StoryDocumentCodec();
const note = StoryNote();

Map<String, Object?> supportedDocument() => <String, Object?>{
  'slug': 'a-braid',
  'title': 'A Braid',
  'year': 1989,
  'runtime_min': 96,
  'rubric': 'romcom-27',
  'score': 29,
  'score_note': 'ties the top of the table',
  'order': ['harry', 'sally'],
  'chars': <Map<String, Object?>>[
    {'id': 'harry', 'name': 'Harry', 'width': 32, 'colour': '#1b57c4'},
    {'id': 'sally', 'name': 'Sally', 'width': 30, 'colour': '#d0316a'},
  ],
  'beats': <Map<String, Object?>>[
    {
      'name': 'THE DRIVE',
      'loc': '≈ 0–10 min',
      'cap': ['they argue about whether men and women', 'can be friends'],
      'tag': 'MEET-CUTE — an entrance, not a marriage',
      'cats': ['meet'],
      'clusters': [
        ['harry', 'sally'],
      ],
    },
    {
      'name': 'THE FLIGHT',
      'loc': '≈ 10–20 min',
      'cap': ['five years on, a flight', 'the argument resumes'],
      'tag': 'CHEMISTRY — they are good at this part',
      'cats': ['chem'],
      'clusters': [
        ['harry'],
        ['sally'],
      ],
      'enter': ['sally'],
    },
  ],
};

/// The document as the store sees it: decoded through the codec, then encoded.
Map<String, Object?> canonical() =>
    codec.encode(codec.decode(supportedDocument()).getRight().toNullable()!);

void main() {
  group('md5', () {
    test('Given the RFC 1321 vectors, when hashed, then they match', () {
      const vectors = <String, String>{
        '': 'd41d8cd98f00b204e9800998ecf8427e',
        'abc': '900150983cd24fb0d6963f7d28e17f72',
        'message digest': 'f96b697d7cb7938d525a2f31aaf161d0',
        'The quick brown fox jumps over the lazy dog':
            '9e107d9d372bb6826bd81d3542a419d6',
      };
      vectors.forEach((input, expected) {
        md5OfUtf8(input).should.be(expected);
      });
    });
  });

  group('the note ↔ data loop', () {
    test(
      'Given a supported document, when rendered then parsed, then the story is unchanged',
      () {
        final document = canonical();

        final text = note.render(document);
        final parsed = note.parse(text).getRight().toNullable()!;
        final again = codec.encode(
          codec.decode(parsed).getRight().toNullable()!,
        );

        jsonEncode(again).should.be(jsonEncode(document));
      },
    );

    test(
      'Given a note, when rendered, then it carries a note_hash of its body',
      () {
        final text = note.render(canonical());

        text.should.contain('note_hash:');
        note.storedHash(text).should.not.beNull();
        note.storedHash(text).should.be(note.bodyHash(text));
      },
    );

    test('Given a hand-edited note, when its body hash is taken, then it no '
        'longer matches the stored hash', () {
      final text = note.render(canonical());
      final edited = '$text\nstray prose in the machine half\n';

      note.bodyHash(edited).should.not.be(note.storedHash(text)!);
    });

    test(
      'Given a note with no note_hash, when read, then storedHash is null',
      () {
        note.storedHash('# a note with no frontmatter').should.beNull();
      },
    );

    test(
      'Given a free-notes section, when parsed, then it is never read back',
      () {
        final document = canonical();
        final text = note
            .render(document)
            .replaceFirst(
              '_nothing yet_',
              'a sentence a person wrote for themselves',
            );

        final parsed = note.parse(text).getRight().toNullable()!;

        parsed.containsKey('notes').should.be(false);
      },
    );

    test(
      'Given a beat with no loc and no tag, when rendered then parsed, then they stay absent',
      () {
        final document = canonical();
        for (final beat in document['beats']! as List<Object?>) {
          (beat! as Map<String, Object?>)
            ..remove('loc')
            ..remove('tag');
        }

        final text = note.render(document);
        final parsed = note.parse(text).getRight().toNullable()!;
        final again = codec.encode(
          codec.decode(parsed).getRight().toNullable()!,
        );

        jsonEncode(again).should.be(jsonEncode(document));
      },
    );
  });

  group('what the note refuses', () {
    test(
      'Given a supported document, when checked, then nothing is unsupported',
      () {
        note.unsupportedReason(canonical()).should.beNull();
      },
    );

    test('Given a story carrying a field the note does not show, when checked, '
        'then it is named', () {
      final document = canonical()..['blurb'] = 'a one-line blurb';

      note.unsupportedReason(document).should.contain('blurb');
    });

    test(
      'Given a beat with a hand-tuned layout, when checked, then it is named',
      () {
        final document = canonical();
        final beats = document['beats']! as List<Object?>;
        (beats.first! as Map<String, Object?>)['groups'] = [
          [
            10.0,
            ['harry'],
          ],
        ];

        note.unsupportedReason(document).should.contain('groups');
      },
    );

    test('Given a note whose layout is hand-tuned, when parsed, then it is '
        'refused', () {
      final text = note
          .render(canonical())
          .replaceFirst('layout: computed', 'layout: hand-tuned');

      final parsed = note.parse(text, film: 'a-braid');

      parsed.isLeft().should.be(true);
      parsed.getLeft().toNullable()!.describe.should.contain('hand-tuned');
    });

    test(
      'Given a note that is not a note, when parsed, then it is refused',
      () {
        note.parse('not a note at all').isLeft().should.be(true);
      },
    );
  });
}
