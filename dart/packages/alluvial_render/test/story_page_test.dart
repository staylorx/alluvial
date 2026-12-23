import 'package:alluvial_domain/alluvial_domain.dart';
import 'package:alluvial_render/alluvial_render.dart';
import 'package:shouldly/shouldly.dart';
import 'package:test/test.dart';

int _count(String haystack, String needle) {
  var count = 0;
  var index = haystack.indexOf(needle);
  while (index != -1) {
    count += 1;
    index = haystack.indexOf(needle, index + needle.length);
  }
  return count;
}

/// A six-beat braid that declares the romcom rubric, with the first beat
/// earning the meet-cute category — the shape a served page has.
Story _romcom({
  List<String> firstCaption = const ['they meet in a cab'],
}) => Story(
  slug: 'a-romcom',
  title: 'A Romcom',
  shape: StoryShape.braid,
  rubricId: 'romcom-27',
  characters: const [
    Character(
      id: 'ana',
      name: 'Ana',
      kind: EntityKind.person,
      weight: 30,
      colour: '#1b57c4',
    ),
    Character(
      id: 'ben',
      name: 'Ben',
      kind: EntityKind.person,
      weight: 26,
      colour: '#d0316a',
    ),
  ],
  beats: [
    for (var i = 1; i <= 6; i++)
      Beat(
        id: 'beat-$i',
        name: 'BEAT $i',
        kind: BeatKind.beat,
        order: i,
        at: '≈ ${(i - 1) * 10}\u2013${i * 10} min',
        caption: i == 1 ? firstCaption : ['beat $i happens', 'and it costs'],
        tag: i == 1 ? 'MEET-CUTE \u2014 an entrance' : null,
        categories: i == 1 ? const ['meet'] : const [],
      ),
  ],
  appearances: [
    for (var i = 1; i <= 6; i++) ...[
      Appearance(characterId: 'ana', beatId: 'beat-$i', order: 1, party: 1),
      Appearance(
        characterId: 'ben',
        beatId: 'beat-$i',
        order: 2,
        // The leads separate at the last beat, so the derived line reports a
        // pair moving apart.
        party: i == 6 ? 2 : 1,
      ),
    ],
  ],
);

void main() {
  group('the page builder', () {
    test(
      'Given a braid story, when built, then it is one self-contained document',
      () {
        final story = Story.scaffold(slug: 'a-story', title: 'A Story');
        final html = renderStoryPage(story);

        html.should.contain('<!doctype html>');
        // Three inlined charts: the full braid, its colour-blind face, the map.
        _count(html, '<svg ').should.be(3);
        // Every beat is a link on all three charts, and a hit row on two.
        _count(html, 'class="beat-link"').should.be(story.beats.length * 3);
        _count(html, 'class="row-hit"').should.be(story.beats.length * 2);
        _count(html, '<article id=').should.be(story.beats.length);
        // No rubric is declared, so no rubric sheet is carried, and the kicker
        // must not promise rubric text the story has none of (ALL-78).
        _count(html, 'class="rubricsheet"').should.be(0);
        html.should.contain(
          'the <em>what changes</em> line is computed from the lane geometry.</p>',
        );
        _count(html, "text under it is the rubric's own wording").should.be(0);
      },
    );

    test(
      'Given a story declaring the romcom rubric, when built, then the rubric '
      'is quoted as text',
      () {
        final html = renderStoryPage(_romcom());

        _count(html, 'class="rubricsheet"').should.be(1);
        html.should.contain('Mindy Kaling');
        // A graded story keeps the rubric sentence in the kicker (ALL-78).
        html.should.contain("text under it is the rubric's own wording");
        html.should.contain('<dt>Chemistry <span class="rpts">10</span>');
        // The category under beat 1 is the rubric's own wording.
        html.should.contain('<span class="rname">Meet-cute</span>');
        html.should.contain('27 genre points');
      },
    );

    test(
      'Given a pair that separates, when built, then the derived line reports '
      'what moved',
      () {
        final html = renderStoryPage(_romcom());

        html.should.contain('&rarr;');
        html.should.contain('Ana &amp; Ben');
        html.should.contain('together &rarr; apart');
      },
    );

    test(
      'Given a caption carrying HTML metacharacters, when built, then the text '
      'is escaped, not inlined raw',
      () {
        final html = renderStoryPage(
          _romcom(firstCaption: const ['Ana <script>& Ben']),
        );

        html.should.contain('<h2>Ana &lt;script&gt;&amp; Ben</h2>');
      },
    );
  });
}
