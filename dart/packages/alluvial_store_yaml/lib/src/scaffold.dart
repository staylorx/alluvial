import 'package:alluvial_domain/alluvial_domain.dart';

import 'yaml_writer.dart';

/// The authoring header every braid film in the store carries.
///
/// `alluvial new` writes it verbatim, so a scaffolded file is not a second
/// shape — it is the same shape as its neighbours, header and all. Kept here
/// rather than in the CLI because it is the store's own note about the store's
/// own fields.
const List<String> filmBraidHeader = [
  "# A film's braid chart: who stands with whom, beat by beat.",
  '#',
  '# Schema: schema/story.schema.json   (enforced — run: python scripts/stories_yaml.py validate)',
  '# yaml-language-server: \$schema=schema/story.schema.json',
  '#',
  '# Editing notes:',
  '#   cap      exactly two caption lines per beat; anything past ~47 characters',
  '#            is word-wrapped at render time, so keep them short and factual',
  '#   clusters who stands together, left to right. Every character present in the',
  '#            beat must appear in exactly one cluster; anyone absent is drawn',
  '#            off-page (hatched) automatically',
  "#   stubs    a final exit, and it must sit on that character's LAST PRESENT beat",
  "#   cats     which rubric category the beat's shape belongs to — this is a",
  "#            description, NOT points owed (the film's score is the verdict)",
  '#   order    lane stacking order; label size follows `width` instead',
];

/// The file text a scaffold is written from: the header, then the same
/// canonical body every other write produces.
///
/// Going through the writer rather than a hand-copied string is the point — a
/// template that drifted from the writer would be a second shape in a store
/// whose whole gate is that there is only one.
String scaffoldFileText(Story story) => writeYamlDocument(
  const StoryDocumentCodec().encode(story),
  header: filmBraidHeader,
);
