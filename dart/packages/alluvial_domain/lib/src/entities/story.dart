import 'package:equatable/equatable.dart';

import 'appearance.dart';
import 'beat.dart';
import 'beat_kind.dart';
import 'character.dart';
import 'entity_kind.dart';
import 'presence_state.dart';
import 'story_shape.dart';
import 'expression.dart';

/// One whole story — a film, a book, a play, a series.
///
/// The aggregate is the three entities and nothing else: [characters] are the
/// strands, [beats] are the columns, and [appearances] is the relation between
/// them (who stands in which beat, in what sequence, beside whom). Everything
/// the chart draws is derived from those three; `extra` carries the stored
/// fields the model does not interpret so a read/write round trip loses
/// nothing.
final class Story extends Equatable {
  /// Creates a story from its decoded parts.
  const Story({
    required this.slug,
    required this.title,
    required this.shape,
    this.expression = Expression.film,
    this.year,
    this.runtimeMinutes,
    this.rubricId,
    this.score,
    this.legendObject,
    this.laneOrder = const [],
    this.characters = const [],
    this.beats = const [],
    this.appearances = const [],
    this.extra = const {},
  });

  /// A starter story, as `alluvial new` writes it.
  ///
  /// The smallest thing that PASSES the validator, because a scaffold the store
  /// would refuse is no scaffold at all: two lanes and six beats are a braid's
  /// floor, every beat carries the required `loc` and exactly two caption lines,
  /// and the last beat puts the two leads in separate clusters so the file does
  /// not trip the rule that a romance whose leads share a lane in every beat has
  /// lost its split. Every value is a placeholder meant to be replaced.
  static Story scaffold({required String slug, required String title}) {
    const lea = Character(
      id: 'lea',
      name: 'Lea',
      kind: EntityKind.person,
      weight: 30,
      colour: '#1b57c4',
    );
    const sam = Character(
      id: 'sam',
      name: 'Sam',
      kind: EntityKind.person,
      weight: 26,
      colour: '#c4601b',
    );
    const locations = [
      '≈ 0–15 min',
      '≈ 15–30 min',
      '≈ 30–45 min',
      '≈ 45–60 min',
      '≈ 60–75 min',
      '≈ 75–90 min',
    ];

    final beats = <Beat>[];
    final appearances = <Appearance>[];
    for (var i = 0; i < locations.length; i++) {
      final number = i + 1;
      final id = 'beat-$number';
      final apart = number == locations.length;
      beats.add(
        Beat(
          id: id,
          name: 'BEAT $number',
          kind: BeatKind.beat,
          order: number,
          at: locations[i],
          caption: ['Beat $number — what happens', 'and what it costs'],
        ),
      );
      appearances
        ..add(Appearance(characterId: 'lea', beatId: id, order: 1, party: 1))
        ..add(
          Appearance(
            characterId: 'sam',
            beatId: id,
            order: 2,
            party: apart ? 2 : 1,
          ),
        );
    }

    return Story(
      slug: slug,
      title: title,
      shape: StoryShape.braid,
      laneOrder: const ['lea', 'sam'],
      characters: const [lea, sam],
      beats: beats,
      appearances: appearances,
    );
  }

  /// Stable key; also the store filename.
  final String slug;

  /// The work's title as it prints.
  final String title;

  /// Which authored shape the file uses.
  final StoryShape shape;

  /// The form this story is told in.
  final Expression expression;

  /// Year of release or publication.
  final int? year;

  /// Runtime in minutes, when the work has one.
  final int? runtimeMinutes;

  /// The rubric that grades this story — its store id, e.g. `romcom-27` — or
  /// null when nothing grades it. A rubric is an instrument some stories are
  /// graded by, never an assumption about a story.
  final String? rubricId;

  /// Whole-work rubric score, when it has been taken.
  final int? score;

  /// A title object rather than a person, e.g. `the dresses`.
  final String? legendObject;

  /// Lane stacking order — every character id, most important first.
  final List<String> laneOrder;

  /// The strands of the story.
  final List<Character> characters;

  /// The columns of the story, in told order.
  final List<Beat> beats;

  /// Every character's placement in every beat it appears in.
  final List<Appearance> appearances;

  /// Stored fields the model does not interpret, carried through untouched.
  final Map<String, Object?> extra;

  /// The character with [id], or null when the story has none.
  Character? character(String id) =>
      characters.where((c) => c.id == id).firstOrNull;

  /// The beat with [id], or null when the story has none.
  Beat? beat(String id) => beats.where((b) => b.id == id).firstOrNull;

  /// Every appearance in [beatId], in the sequence the reader sees.
  List<Appearance> appearancesIn(String beatId) {
    final inBeat = appearances.where((a) => a.beatId == beatId).toList();
    inBeat.sort((a, b) => a.order.compareTo(b.order));
    return inBeat;
  }

  /// The characters standing in [beatId], in sequence. Empty means nobody.
  List<Character> castIn(String beatId) => appearancesIn(
    beatId,
  ).map((a) => character(a.characterId)).nonNulls.toList();

  /// The characters the source does not place in [beatId] at all.
  List<Character> offPageIn(String beatId) {
    final present = appearancesIn(beatId).map((a) => a.characterId).toSet();
    return characters.where((c) => !present.contains(c.id)).toList();
  }

  /// The parties standing in [beatId] — each an ordered cluster of characters.
  List<List<Character>> partiesIn(String beatId) {
    final byParty = <int, List<Appearance>>{};
    for (final a in appearancesIn(beatId)) {
      final party = a.party;
      if (party == null) continue;
      byParty.putIfAbsent(party, () => []).add(a);
    }
    final keys = byParty.keys.toList()..sort();
    return keys
        .map(
          (k) => byParty[k]!
              .map((a) => character(a.characterId))
              .nonNulls
              .toList(),
        )
        .toList();
  }

  /// The characters standing beside [characterId] in [beatId], itself excluded.
  List<Character> partyWith(String characterId, String beatId) {
    final mine = appearancesIn(
      beatId,
    ).where((a) => a.characterId == characterId).firstOrNull;
    if (mine == null) return const [];
    final party = mine.party;
    if (party == null) return const [];
    return appearancesIn(beatId)
        .where((a) => a.party == party && a.characterId != characterId)
        .map((a) => character(a.characterId))
        .nonNulls
        .toList();
  }

  /// The hand-tuned groups standing in [beatId] — the lane position and the
  /// characters standing at it, in the order they were authored.
  ///
  /// Empty when the beat is placed by clusters instead. A hand-tuned beat is
  /// how an already-approved chart stays exactly as approved, so the renderer
  /// must take these positions verbatim.
  List<(double, List<String>)> handTunedGroupsIn(String beatId) {
    final lanes = <double>[];
    final byLane = <double, List<String>>{};
    for (final a in appearancesIn(beatId)) {
      final lane = a.laneY;
      if (lane == null) continue;
      if (!byLane.containsKey(lane)) {
        lanes.add(lane);
        byLane[lane] = [];
      }
      byLane[lane]!.add(a.characterId);
    }
    return [for (final lane in lanes) (lane, byLane[lane]!)];
  }

  /// The beats [characterId] appears in, in told order.
  List<Beat> beatsFor(String characterId) {
    final ids = appearances
        .where((a) => a.characterId == characterId)
        .map((a) => a.beatId)
        .toSet();
    return beats.where((b) => ids.contains(b.id)).toList();
  }

  /// The numbers of the beats [characterId] appears in, in told order.
  List<int> beatNumbersFor(String characterId) =>
      beatsFor(characterId).map((b) => b.order).toList();

  /// The beat [characterId] last appears in, or null when it never does.
  Beat? lastBeatOf(String characterId) => beatsFor(characterId).lastOrNull;

  /// What [characterId] is doing in [beatId], or null when it is absent.
  PresenceState? presenceOf(String characterId, String beatId) => appearancesIn(
    beatId,
  ).where((a) => a.characterId == characterId).firstOrNull?.state;

  @override
  List<Object?> get props => [
    slug,
    title,
    shape,
    expression,
    year,
    runtimeMinutes,
    score,
    legendObject,
    laneOrder,
    characters,
    beats,
    appearances,
    extra,
  ];
}
