import 'package:equatable/equatable.dart';

/// One graded category of a rubric: its id, name, points and quoted text.
final class RubricCategory extends Equatable {
  /// Creates a category.
  const RubricCategory({
    required this.id,
    required this.name,
    required this.points,
    required this.text,
  });

  /// The id a beat's `categories` names, e.g. `chem`.
  final String id;

  /// The category's name as it prints.
  final String name;

  /// Points the category is worth.
  final int points;

  /// The category's wording, quoted verbatim from the draft.
  final String text;

  @override
  List<Object?> get props => [id, name, points, text];
}

/// A rubric's prose, quoted verbatim from the draft it was written in.
///
/// The page builder carries the wording so a served page and a standalone page
/// cannot drift apart; the wording is never paraphrased on the page (a change
/// to the draft changes this data, never page copy).
final class RubricProse extends Equatable {
  /// Creates a rubric's prose.
  const RubricProse({
    required this.id,
    required this.title,
    required this.kaling,
    required this.frame,
    required this.categories,
  });

  /// The rubric id a story declares, e.g. `romcom-27`.
  final String id;

  /// The draft's title, quoted.
  final String title;

  /// The epigraph line.
  final String kaling;

  /// The house note, one paragraph per entry.
  final List<String> frame;

  /// The categories, in the order they print.
  final List<RubricCategory> categories;

  /// The points across the genre's own categories — Ebert's dimension is the
  /// one the genre cannot buy, so it does not count toward the genre ceiling.
  int get genrePoints => categories
      .where((category) => category.id != 'ebert')
      .fold(0, (sum, category) => sum + category.points);

  /// The category with [id], or null when this rubric has none.
  RubricCategory? category(String id) {
    for (final category in categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  @override
  List<Object?> get props => [id, title, kaling, frame, categories];
}

/// The rubrics whose prose the page builder carries, by the id a story
/// declares.
///
/// A story that declares no rubric — or one not here — gets no rubric text at
/// all, mirroring the store's rule that a rubric is a property of the story
/// being graded, never a store-wide assumption.
const Map<String, RubricProse> rubricProse = {
  'romcom-27': RubricProse(
    id: 'romcom-27',
    title: 'Romcoms Are Science Fiction, and I Have a Rubric',
    kaling:
        '\u201cI simply regard romantic comedies as a subgenre of sci-fi, in '
        'which the world operates according to different rules than my regular '
        'human world.\u201d \u2014 Mindy Kaling',
    frame: [
      'Twenty-seven points, across five genre categories \u2014 because the '
          "genre's patron saint is a movie called 27 Dresses, and because a "
          "perfect score should look like the film's own title.",
      "Then three more the genre can't buy. The Ebert dimension is always part "
          'of the grade, which makes thirty possible points, but the percentage '
          'runs against the twenty-seven, because the house is 27 Dresses at a '
          'nominal 100%. A movie that clears the genre ceiling lands at 104%, '
          '107%, or 111%: the only way to beat the house is to be a better '
          'movie, not a better romcom.',
      "The house, scored: 27 of 30, nominal 100%. Ebert's three are left "
          "unpicked \u2014 whether the house is a true 27 is still under "
          "review. You don't ding the house the party's at.",
    ],
    categories: [
      RubricCategory(
        id: 'chem',
        name: 'Chemistry',
        points: 10,
        text:
            'The load-bearing wall. Everything else is scaffolding. A bad '
            'meet-cute can be forgiven if the banter lands; nothing forgives '
            'dead eyes.',
      ),
      RubricCategory(
        id: 'meet',
        name: 'Meet-cute',
        points: 5,
        text:
            'An entrance, not a marriage. A spilled coffee is worth two '
            "points. A spilled coffee at a wedding where they're both playing "
            "roles they don't believe in is worth the full five.",
      ),
      RubricCategory(
        id: 'bff',
        name: 'Quirky best friend',
        points: 5,
        text:
            'The category most romcoms overspend on. The rubric quietly '
            'punishes that, and it should.',
      ),
      RubricCategory(
        id: 'breakup',
        name: 'Breakup that makes sense',
        points: 5,
        text:
            'The third-act split should flow from who these people actually '
            'are, not from a misunderstanding that a single conversation would '
            'fix.',
      ),
      RubricCategory(
        id: 'gesture',
        name: 'Gesture that earns it',
        points: 2,
        text:
            'The airport run is worth two points, maximum, and only when the '
            'breakup earned it. The original seven got split: five for the '
            'breakup, two for the gesture.',
      ),
      RubricCategory(
        id: 'ebert',
        name: "Ebert's three scenes",
        points: 3,
        text:
            "Always graded. Hawks' rule in Ebert's voice: three good scenes "
            "and no bad ones \u2014 one point per great scene, and a bad scene "
            "costs one. The genre can't buy these; only the movie can.",
      ),
    ],
  ),
};
