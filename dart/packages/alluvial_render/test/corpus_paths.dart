// Where the gates look for the frozen reference goldens and the store under
// test — the one place both suites read it from.
//
// The goldens are COMMITTED, at `test/goldens/` beside this file: the bytes the
// retired Python engine produced from the store, frozen as the gate the Dart
// renderers must reproduce (ALL-81). `melos run gate` needs no interpreter and
// no generation step; the suite reads the fixture by default. Refreshing a
// golden is a deliberate act — `dart run tool/render_goldens.dart` — never a
// side effect of running the tests.
//
// Doctrine (§6 pitfalls): never hardcode absolute paths in tests — no `/tmp/foo`
// literals, which are also not the same place on every platform. The defaults
// are derived from the package's own resolved location and the `path` package,
// and are overridable by environment variable so another corpus or store can be
// checked.
import 'dart:io';
import 'dart:isolate';

import 'package:path/path.dart' as p;

/// The package's own root (`dart/packages/alluvial_render`), resolved through
/// the package URI so the path does not depend on the process's working
/// directory; falling back to the working directory if the URI ever resolves
/// outside a file scheme.
String _packageRoot() {
  try {
    final uri = Isolate.resolvePackageUriSync(
      Uri.parse('package:alluvial_render/alluvial_render.dart'),
    );
    if (uri != null && uri.scheme == 'file') {
      return p.normalize(p.join(p.dirname(uri.toFilePath()), '..'));
    }
  } on Object {
    // Fall through to the working directory.
  }
  return Directory.current.path;
}

/// The committed reference corpus the renderer gates compare against.
final String referenceDirectory =
    Platform.environment['ALLUVIAL_REFERENCE'] ??
    p.join(_packageRoot(), 'test', 'goldens');

/// The manifest that lists every frozen golden artifact and its SHA-256.
final String manifestPath =
    Platform.environment['ALLUVIAL_MANIFEST'] ??
    p.join(referenceDirectory, 'manifest.json');

/// The store the gates are driven over: the repo's `stories/`, three levels up
/// from the package (`dart/packages/alluvial_render`).
final String storeDirectory =
    Platform.environment['ALLUVIAL_STORE'] ??
    p.normalize(p.join(_packageRoot(), '..', '..', '..', 'stories'));

/// The frozen CPython number fixture, inside [referenceDirectory].
final String numberCorpusPath =
    Platform.environment['ALLUVIAL_NUMBERS'] ??
    p.join(referenceDirectory, 'numbers.tsv');
