import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:shouldly/shouldly.dart';
import 'package:test/test.dart';

import 'corpus_paths.dart';
import 'goldens_manifest.dart';

/// The frozen reference corpus itself: `test/goldens/` is committed, its
/// manifest lists every artifact with a SHA-256 and the counts the suites
/// depend on, and every story in the store must have goldens (ALL-81).
///
/// This is the guard that keeps the byte-identity gate from going stale or
/// passing vacuously: an edited, missing, extra or stale golden is a failure.
String _digest(File file) => sha256.convert(file.readAsBytesSync()).toString();

void main() {
  group('the frozen reference corpus', () {
    test(
      'Given the manifest, when read, then every committed golden is listed with its hash',
      () {
        final manifest = GoldensManifest.load();
        manifest.format.should.be(GoldensManifest.expectedFormat);

        final raw =
            jsonDecode(File(manifestPath).readAsStringSync())
                as Map<String, Object?>;
        (raw['frozen']! as String).isNotEmpty.should.be(true);
        // The manifest itself carries the documented regeneration command.
        (raw['regenerate']! as String).contains('dart run').should.be(true);

        final dir = Directory(referenceDirectory);
        dir.existsSync().should.be(true);

        final onDisk =
            dir
                .listSync(recursive: true)
                .whereType<File>()
                .map(
                  (file) => p
                      .relative(file.path, from: referenceDirectory)
                      .replaceAll(r'\', '/'),
                )
                .where((rel) => rel != 'manifest.json')
                .toList()
              ..sort();
        final listed = manifest.sha256.keys.toList()..sort();
        listed.join('\n').should.be(onDisk.join('\n'));

        for (final entry in manifest.sha256.entries) {
          final file = File(p.join(referenceDirectory, entry.key));
          file.existsSync().should.be(true);
          _digest(file).should.be(entry.value);
        }

        final svgCount = onDisk.where((rel) => rel.endsWith('.svg')).length;
        final specCount = onDisk
            .where((rel) => rel.endsWith('.spec.json'))
            .length;
        svgCount.should.be(manifest.counts['svg']!);
        specCount.should.be(manifest.counts['spec']!);
        specCount.should.be(manifest.braids.length);
        svgCount.should.be(
          manifest.braids.length * 4 + manifest.twoClock.length,
        );
        File(
          numberCorpusPath,
        ).readAsLinesSync().length.should.be(manifest.counts['numbers_rows']!);
      },
    );

    test(
      'Given the store, when compared with the manifest, then every story has goldens and none is stale',
      () {
        final manifest = GoldensManifest.load();
        final keys =
            Directory(storeDirectory)
                .listSync()
                .whereType<File>()
                .map((file) => p.basename(file.path))
                .where((name) => name.endsWith('.yaml'))
                .map((name) => name.substring(0, name.length - '.yaml'.length))
                .toList()
              ..sort();
        final covered = [...manifest.braids, ...manifest.twoClock]..sort();
        keys.join('\n').should.be(covered.join('\n'));
      },
    );
  });
}
