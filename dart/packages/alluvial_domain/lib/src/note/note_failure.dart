/// Why a note could not be read back into a store document.
///
/// Mirrors the codec's [StoryDecodeFailure]: a plain value carrying a location
/// and one sentence, never a throw across a seam.
final class NoteParseFailure {
  /// Creates a failure at [path] with [message].
  const NoteParseFailure(this.path, this.message);

  /// Where in the note the problem is — a section name or a frontmatter key.
  final String path;

  /// What is wrong, in one sentence.
  final String message;

  /// Renders as `path: message`.
  String get describe => '$path: $message';
}
