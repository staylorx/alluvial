import 'py_num.dart';

/// `json.dumps` as CPython writes it — `indent=1`, `ensure_ascii=False`, keys
/// sorted unless [sortKeys] is false — so a generated artifact diffs cleanly
/// against the one the retired Python pipeline produced.
///
/// The details that differ from Dart's own `jsonEncode` are the ones the
/// committed artifacts record: one-space indentation with every item on its
/// own line, a `": "` separator, floats printed through [PyNum.repr] (so a
/// whole number keeps its point: `470.0`, never `470`), and non-ASCII text left
/// as raw UTF-8 rather than `\u` escapes.
String pyJson(Object? value, {bool sortKeys = true}) =>
    _encode(value, 0, sortKeys);

String _encode(Object? value, int depth, bool sortKeys) {
  final pad = ' ' * (depth + 1);
  final closePad = ' ' * depth;
  if (value == null) return 'null';
  if (value is bool) return value ? 'true' : 'false';
  if (value is int) return value.toString();
  if (value is double) return PyNum.repr(value);
  if (value is String) return _string(value);
  if (value is List) {
    if (value.isEmpty) return '[]';
    final items = value
        .map((item) => '$pad${_encode(item, depth + 1, sortKeys)}')
        .join(',\n');
    return '[\n$items\n$closePad]';
  }
  if (value is Map) {
    if (value.isEmpty) return '{}';
    final keys = value.keys.cast<String>().toList();
    if (sortKeys) keys.sort();
    final items = keys
        .map(
          (key) =>
              '$pad${_string(key)}: '
              '${_encode(value[key], depth + 1, sortKeys)}',
        )
        .join(',\n');
    return '{\n$items\n$closePad}';
  }
  throw ArgumentError('cannot encode ${value.runtimeType} as JSON');
}

String _string(String text) {
  final out = StringBuffer('"');
  for (final rune in text.runes) {
    switch (rune) {
      case 0x22:
        out.write(r'\"');
      case 0x5c:
        out.write(r'\\');
      case 0x0a:
        out.write(r'\n');
      case 0x0d:
        out.write(r'\r');
      case 0x09:
        out.write(r'\t');
      case 0x08:
        out.write(r'\b');
      case 0x0c:
        out.write(r'\f');
      default:
        if (rune < 0x20) {
          out.write('\\u${rune.toRadixString(16).padLeft(4, '0')}');
        } else {
          out.write(String.fromCharCode(rune));
        }
    }
  }
  out.write('"');
  return out.toString();
}
