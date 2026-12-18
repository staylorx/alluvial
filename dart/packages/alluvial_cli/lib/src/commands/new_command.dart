import 'dart:convert';
import 'dart:io';

import 'package:alluvial_domain/alluvial_domain.dart';
import 'package:alluvial_store_yaml/alluvial_store_yaml.dart';

import '../output_format.dart';
import '../store_command.dart';

/// `alluvial new <slug> --store <dir>` — start a story from the store's shape.
///
/// It writes the SAME shape its neighbours are in: the store's authoring header,
/// then the canonical body the writer produces. Nothing is hand-copied — the
/// body comes from the codec and the writer, so a scaffold cannot drift from the
/// store the way a pasted template would.
///
/// The scaffold is the smallest story the validator accepts (two lanes, six
/// beats, one separation), so `new` never writes a file the store would refuse,
/// and the store-format gate stays green afterwards. It refuses to touch a key
/// that already exists: `new` is for starting, not for replacing.
final class NewCommand extends StoreCommand {
  /// Creates the verb over a store factory.
  NewCommand(super.repository) {
    argParser.addOption(
      'title',
      help: "The work's title as it prints. Defaults to the slug, title-cased.",
    );
  }

  @override
  String get name => 'new';

  @override
  String get description =>
      'Scaffold a new story file from the store template.';

  @override
  Future<int> execute() async {
    final slug = argResults!.rest.isEmpty ? null : argResults!.rest.first;
    if (slug == null || slug.isEmpty) {
      stderr.writeln('new needs a slug: alluvial new <slug> --store <dir>');
      return 64;
    }

    final existing = await datasource.rawText(slug).run();
    final lookupFailure = existing.getLeft().toNullable();
    if (lookupFailure != null) {
      stdout.writeln(
        jsonEncode(_error('store-unavailable', lookupFailure.detail)),
      );
      return 1;
    }
    if (existing.getRight().toNullable() != null) {
      stdout.writeln(
        jsonEncode(
          _error(
            'story-exists',
            '$slug is already in the store; new starts a story, it never replaces one',
          ),
        ),
      );
      return 1;
    }

    final title =
        (argResults!['title'] as String?) ?? _titleFromSlug(slug);
    final story = Story.scaffold(slug: slug, title: title);

    // A template that does not pass the store's own gate is a bug in the
    // verb, not a mistake by the caller — say so instead of writing it.
    final findings = const StoryValidator().validate(story);
    final errors = findings.where((finding) => !finding.isWarning).toList();
    if (errors.isNotEmpty) {
      stdout.writeln(
        jsonEncode(_error('template-invalid', errors.first.describe)),
      );
      return 1;
    }

    final written = await datasource
        .writeRaw(slug, scaffoldFileText(story))
        .run();
    final writeFailure = written.getLeft().toNullable();
    if (writeFailure != null) {
      stdout.writeln(
        jsonEncode(_error('story-not-writable', writeFailure.detail)),
      );
      return 1;
    }

    if (format == OutputFormat.json) {
      stdout.writeln(
        jsonEncode({
          'key': slug,
          'slug': story.slug,
          'title': story.title,
          'chars': story.characters.length,
          'beats': story.beats.length,
          'path': '$directory/$slug.yaml',
        }),
      );
    } else {
      stdout.writeln('wrote $directory/$slug.yaml');
      stdout.writeln(
        '${story.characters.length} lanes, ${story.beats.length} beats — '
        'fill them in, then check the store is still canonical.',
      );
    }
    return 0;
  }

  Map<String, Object?> _error(String code, String message) => {
    'error': code,
    'message': message,
  };

  /// `the-lake-house` → `The Lake House`. The scaffold's title is a placeholder
  /// the author replaces, so a readable default beats an empty one.
  String _titleFromSlug(String slug) => slug
      .split(RegExp('[-_]'))
      .where((word) => word.isNotEmpty)
      .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
      .join(' ');
}
