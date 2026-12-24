import 'dart:io';

import 'package:alluvial_render/alluvial_render.dart';
import 'package:shouldly/shouldly.dart';
import 'package:test/test.dart';

import 'corpus_paths.dart';
import 'goldens_manifest.dart';

/// The number fixture is FROZEN: it records CPython's own formatting (round
/// half to even, `repr`, fixed decimals) for every value the renderer formats,
/// captured from the Python engine before it was retired (ALL-81). It is not
/// regenerated — the Dart port cannot produce CPython's output from Dart — it
/// is the golden the port is pinned against.
///
/// Its path comes from `corpus_paths.dart`: no `/tmp/foo` literal (§6).
final _corpusPath = numberCorpusPath;

void main() {
  // The fixture is committed beside this test. A missing file is a broken
  // checkout and fails the gate; it is never a reason to skip it.
  final corpusThere = File(_corpusPath).existsSync();
  final corpus = corpusThere
      ? File(_corpusPath).readAsLinesSync()
      : const <String>[];

  group('PyNum against CPython', () {
    test(
      'Given the frozen fixture, when read, then it carries its manifest rows',
      () {
        corpusThere.should.be(true);
        final manifest = GoldensManifest.load();
        corpus.length.should.be(manifest.counts['numbers_rows']!);
        (corpus.length > 100).should.be(true);
      },
    );

    test(
      'Given every corpus value, when formatted, then it matches CPython',
      () {
        corpusThere.should.be(true);
        final mismatches = <String>[];
        for (final line in corpus) {
          final cells = line.split('\t');
          if (cells.length < 7) continue;
          final value = double.parse(cells[0]);
          final checks = <String, String>{
            'fixed1': PyNum.fixed(value, 1),
            'fixed0': PyNum.fixed(value, 0),
            'round1': PyNum.repr(PyNum.roundTo(value, 1)),
            'round3': PyNum.repr(PyNum.roundTo(value, 3)),
            'round0': '${PyNum.roundToInt(value)}',
            'repr': PyNum.repr(value),
          };
          final expected = <String, String>{
            'fixed1': cells[1],
            'fixed0': cells[2],
            'round1': cells[3],
            'round3': cells[4],
            'round0': cells[5],
            'repr': cells[6],
          };
          for (final key in checks.keys) {
            if (checks[key] != expected[key]) {
              mismatches.add(
                'value $value  $key: got ${checks[key]}  want ${expected[key]}',
              );
            }
          }
        }
        (mismatches.take(12).join('\n')).should.be('');
        mismatches.length.should.be(0);
      },
    );

    test('Given the known ties, when rounded, then it is half to even', () {
      PyNum.roundToInt(16.5).should.be(16);
      PyNum.roundToInt(17.5).should.be(18);
      PyNum.roundToInt(0.5).should.be(0);
      PyNum.roundToInt(2.5).should.be(2);
      PyNum.roundToInt(3.5).should.be(4);
      PyNum.fixed(2.675, 2).should.be('2.67');
      // 1.005 is really 1.00499999…, so CPython prints 1.00
      PyNum.fixed(1.005, 2).should.be('1.00');
    });

    test('Given a whole number, when printed, then it keeps its point', () {
      PyNum.repr(470.0).should.be('470.0');
      PyNum.repr(26.0).should.be('26.0');
      PyNum.fixed(470.0, 1).should.be('470.0');
    });
  });
}
