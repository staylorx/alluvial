import 'dart:convert';
import 'dart:io';

import 'package:alluvial_domain/alluvial_domain.dart';
import 'package:alluvial_usecases/alluvial_usecases.dart';

import '../output_format.dart';
import '../store_command.dart';
import '../views.dart';

/// `alluvial format [key...] [--apply]` — write stories back in canonical form.
///
/// Without `--apply` it COMPARES — the intended bytes against the stored bytes —
/// and reports what would change, touching nothing. That is the difference that
/// makes this verb answerable: a report of `would-write` for every story that
/// merely validates cannot say whether the store is canonical, and the store is
/// hand-authored, so nothing else stops a hand-edit from drifting it into a
/// second shape.
///
/// With `--apply`, only the stories whose bytes actually change are written.
/// The write goes through the repository, so a story with errors is refused
/// rather than written — that guard is the whole reason this verb is safe to
/// point at a store someone else authored.
///
/// $ exit: 0 when the store is canonical (or was made so); 1 when a story is
/// refused, unreadable, or — on a dry run — not canonical. So the dry run IS
/// the gate: `alluvial format --store stories`.
final class FormatCommand extends StoreCommand {
  /// Creates the verb over a store factory and the transaction seam.
  FormatCommand(super.repository, this.unitOfWork) {
    argParser.addFlag(
      'apply',
      help: 'Write the canonical form. Without it, compare and report only.',
      negatable: false,
    );
  }

  @override
  String get name => 'format';

  /// The unit of work a write pass runs in, built over the store it writes to.
  ///
  /// Which store can roll back, and which emulates, is decided at the
  /// composition root and arrives here already chosen.
  final UnitOfWork Function(StoryDatasource datasource) unitOfWork;

  @override
  String get description =>
      'Rewrite stories in the canonical form the writer produces.';

  @override
  Future<int> execute() async {
    final apply = argResults!['apply'] as bool;
    final keys = argResults!.rest;
    final result = await FormatStories(
      open(),
      const StoryDocumentCodec(),
      datasource,
      unitOfWork(datasource),
    ).call(keys: keys, apply: apply);

    final failure = result.getLeft().toNullable();
    if (failure != null) {
      stdout.writeln(jsonEncode(failureJson(failure)));
      return 1;
    }
    final reports = result.getRight().toNullable()!;
    final refused = reports
        .where(
          (report) =>
              report.outcome == FormatOutcome.refused ||
              report.outcome == FormatOutcome.wouldRefuse ||
              report.outcome == FormatOutcome.unreadable,
        )
        .length;
    final drift = reports.where((report) => report.outcome.isDrift).length;
    final canonical = reports
        .where((report) => report.outcome == FormatOutcome.canonical)
        .length;

    if (format == OutputFormat.json) {
      stdout.writeln(
        jsonEncode({
          'store': directory,
          'applied': apply,
          'count': reports.length,
          'canonical': canonical,
          'refused': refused,
          'stories': [
            for (final report in reports)
              {
                'key': report.key,
                'outcome': report.outcome.label,
                if (report.detail != null) 'detail': report.detail,
              },
          ],
        }),
      );
    } else {
      for (final report in reports) {
        stdout.writeln(
          '${report.outcome.label}  ${report.key}'
          '${report.detail == null ? '' : ' — ${report.detail}'}',
        );
      }
      stdout.writeln(
        '${reports.length} stories, $refused refused, $drift not canonical'
        '${apply ? '' : ' (dry run — pass --apply to write)'}',
      );
    }
    return refused == 0 && drift == 0 ? 0 : 1;
  }
}
