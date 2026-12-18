/// What one story's pass through the `format` operation did, or would do.
///
/// The two dry-run spellings are separate from the two write spellings on
/// purpose: a dry run that says `written` would be a lie, and `canonical` in a
/// write pass is the useful fact that nothing needed writing.
enum FormatOutcome {
  /// The stored bytes already are the canonical bytes — nothing to write.
  canonical,

  /// The canonical bytes differ from what is stored; a dry run writes nothing.
  wouldWrite,

  /// The story fails the validator, so a write would be refused.
  wouldRefuse,

  /// The canonical bytes were written.
  written,

  /// The write was attempted and the store refused it.
  refused,

  /// The story could not be read or parsed, so nothing could be decided.
  unreadable;

  /// The word the report prints for this outcome.
  String get label => switch (this) {
    FormatOutcome.canonical => 'canonical',
    FormatOutcome.wouldWrite => 'would-write',
    FormatOutcome.wouldRefuse => 'would-refuse',
    FormatOutcome.written => 'written',
    FormatOutcome.refused => 'refused',
    FormatOutcome.unreadable => 'unreadable',
  };

  /// Whether this outcome means the store is NOT canonical.
  ///
  /// This is the whole answer a canonical-store gate needs: a store whose
  /// stories all report [canonical] cannot drift into a second shape under a
  /// hand-edit and leave the byte-identity parity gate comparing against a
  /// moving target.
  bool get isDrift => this == FormatOutcome.wouldWrite;
}

/// One story's result, as a record so the caller can render it two ways.
typedef FormatReport = ({String key, FormatOutcome outcome, String? detail});
