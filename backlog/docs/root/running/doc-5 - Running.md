---
id: doc-5
title: Running
created_date: '2026-11-08T18:53:00Z'
updated_date: '2026-12-24T22:24:01Z'
type: guide
---
## Running

The repo is Dart-only (ALL-81): the Python demos this guide used to run are
retired. From `dart/`:

```bash
dart run melos run gate                                  # analyze, store-format, validate, tests
dart run alluvial_cli:alluvial validate --store ../stories
dart run alluvial_cli:alluvial chart 27-dresses --store ../stories --out 27-dresses.svg
```

The site assets are emitted with `cd dart/packages/alluvial_cli && dart run
tool/build_site.dart <site-clone>`; a deliberate renderer-golden refresh is
`cd dart/packages/alluvial_render && dart run tool/render_goldens.dart`.
