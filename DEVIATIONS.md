# Deviations

Deliberate divergences between this repo and the
[Dart/Flutter Bible](https://github.com/taybiz/dart-flutter-bible) — places where the
code and the doctrine disagree and **this repo must live with it** (bible §1.3).

This file is the record. `AGENTS.md` points here and does not repeat anything from here
(§1.3 D.R.Y.). A divergence that is a **fixable defect** — the code is clearly in the
wrong — is never an entry here; it is a terse item on the repo's queue to go and fix.

The list is **optional** and every entry is a **stated and accepted** exception: the point
of an entry is that the exception is stated and accepted, not that it is owed work. An
entry **may or may not** be associated with a queue item.

Each entry names **the rule and the divergence**, and says why it stands, so a later agent
stops fighting it.

## Departures from `dart-flutter-bible`

Expected (doctrine) vs actual (this repo).

1. **Several classes per file** — `dart/packages/alluvial_domain/lib/src/failures/*`
   (5 + 5), `.../contracts/story_codec.dart` (2),
   `dart/packages/alluvial_render/lib/src/spec/chart_spec.dart` (10),
   `.../engine/vertical_renderer.dart` (3),
   `dart/packages/alluvial_usecases/lib/src/models/timeline.dart` (4)
   - Expected (§3.5, compact): one class per file, one file per class.
   - Actual: sealed failure families and spec value-object sets share a file.
   - Status: **argued exception** — a sealed family reads as one unit and its
     exhaustive switch is a contract; splitting it would scatter that. Recorded,
     not fixed.
2. **The file store is not sembast** — `dart/packages/alluvial_store_yaml`
   - Expected (§5.4): sembast is the default pure-Dart embedded file store.
   - Actual: a hand-rolled `dart:io` + `package:yaml` folder adapter.
   - Status: **argued exception** — the store is authored, human-editable,
     git-diffable YAML, and its byte-identity IS the product gate. A document
     database would destroy the property this repo exists to keep. §5.3
     explicitly declines to force a second file-based adapter.

## Audit sources

The deviation set came from the Windows-lane build and standards audit (2026-09-24),
consolidated onto the board as ALL-41…ALL-50 and re-read against the bible on 2026-11-27.
Retired since (their fixes shipped, so they are no longer deviations): the melos script
contract, the `dart_arch_test` boundary test, the POSIX test-path literals, and the bulk
`format --apply` unit of work (ALL-47, Done).

Retired on a doctrine change rather than a fix (2026-12-20): **the SDK-floor entry.** The
bible made the Dart SDK constraint a **floor, not a pin** (§2 — baseline `>=3.12.0 <4.0.0`,
and a raised floor is explicitly *not* a deviation), so there is no lower number for
`dart_arch_test`'s `^3.11.0` to conflict with: every `pubspec.yaml` here now declares
`>=3.12.0 <4.0.0` and the entry has nothing left to record. Removing a deviation must be
deliberate — fix-by-change, or a doctrine change, never drift.
