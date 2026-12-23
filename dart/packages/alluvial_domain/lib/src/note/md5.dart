import 'dart:convert';
import 'dart:typed_data';

/// MD5 of [bytes], lowercase hex — RFC 1321.
///
/// MD5 is here as a CHANGE-DETECTION digest, not a security primitive: the note
/// guard hashes a note's editable body so a regeneration can tell a hand edit
/// from an untouched file. It is implemented locally, and deliberately, because
/// the domain may reach only itself, `fpdart` and `equatable` (the workspace's
/// boundary gate, `dart/test/architecture_test.dart`) — adding a `crypto`
/// dependency to layer-pure code to compute a non-security checksum is the
/// larger change. The algorithm is fixed and its output is pinned by the
/// known-answer vectors in `test/story_note_test.dart`.
String md5Hex(List<int> bytes) {
  final message = bytes is Uint8List ? bytes : Uint8List.fromList(bytes);
  final bitLength = message.length * 8;

  // 0x80, then zeros, then the 64-bit little-endian bit length — to a block.
  final paddedLength = ((message.length + 8) ~/ 64 + 1) * 64;
  final padded = Uint8List(paddedLength);
  padded.setRange(0, message.length, message);
  padded[message.length] = 0x80;
  final view = ByteData.view(padded.buffer);
  view.setUint32(paddedLength - 8, bitLength & 0xFFFFFFFF, Endian.little);
  view.setUint32(paddedLength - 4, bitLength >> 32, Endian.little);

  var a0 = 0x67452301;
  var b0 = 0xefcdab89;
  var c0 = 0x98badcfe;
  var d0 = 0x10325476;

  final m = Uint32List(16);
  for (var chunk = 0; chunk < paddedLength; chunk += 64) {
    for (var i = 0; i < 16; i++) {
      m[i] = view.getUint32(chunk + i * 4, Endian.little);
    }
    var a = a0;
    var b = b0;
    var c = c0;
    var d = d0;
    for (var i = 0; i < 64; i++) {
      final int f;
      final int g;
      if (i < 16) {
        f = (b & c) | (~b & d);
        g = i;
      } else if (i < 32) {
        f = (d & b) | (~d & c);
        g = (5 * i + 1) % 16;
      } else if (i < 48) {
        f = b ^ c ^ d;
        g = (3 * i + 5) % 16;
      } else {
        f = c ^ (b | ~d);
        g = (7 * i) % 16;
      }
      final previous = d;
      d = c;
      c = b;
      final sum = (a + f + _k[i] + m[g]) & 0xFFFFFFFF;
      b = (b + _rotl(sum, _s[i])) & 0xFFFFFFFF;
      a = previous;
    }
    a0 = (a0 + a) & 0xFFFFFFFF;
    b0 = (b0 + b) & 0xFFFFFFFF;
    c0 = (c0 + c) & 0xFFFFFFFF;
    d0 = (d0 + d) & 0xFFFFFFFF;
  }

  final out = BytesBuilder();
  for (final word in [a0, b0, c0, d0]) {
    out
      ..addByte(word & 0xFF)
      ..addByte((word >> 8) & 0xFF)
      ..addByte((word >> 16) & 0xFF)
      ..addByte((word >> 24) & 0xFF);
  }
  return out
      .toBytes()
      .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
      .join();
}

/// MD5 of [text] in UTF-8 — the form the note guard hashes.
String md5OfUtf8(String text) => md5Hex(utf8.encode(text));

int _rotl(int x, int n) => ((x << n) | (x >> (32 - n))) & 0xFFFFFFFF;

/// The per-round additive constants, `floor(abs(sin(i + 1)) * 2^32)`.
const List<int> _k = <int>[
  0xd76aa478, 0xe8c7b756, 0x242070db, 0xc1bdceee, //
  0xf57c0faf, 0x4787c62a, 0xa8304613, 0xfd469501, //
  0x698098d8, 0x8b44f7af, 0xffff5bb1, 0x895cd7be, //
  0x6b901122, 0xfd987193, 0xa679438e, 0x49b40821, //
  0xf61e2562, 0xc040b340, 0x265e5a51, 0xe9b6c7aa, //
  0xd62f105d, 0x02441453, 0xd8a1e681, 0xe7d3fbc8, //
  0x21e1cde6, 0xc33707d6, 0xf4d50d87, 0x455a14ed, //
  0xa9e3e905, 0xfcefa3f8, 0x676f02d9, 0x8d2a4c8a, //
  0xfffa3942, 0x8771f681, 0x6d9d6122, 0xfde5380c, //
  0xa4beea44, 0x4bdecfa9, 0xf6bb4b60, 0xbebfbc70, //
  0x289b7ec6, 0xeaa127fa, 0xd4ef3085, 0x04881d05, //
  0xd9d4d039, 0xe6db99e5, 0x1fa27cf8, 0xc4ac5665, //
  0xf4292244, 0x432aff97, 0xab9423a7, 0xfc93a039, //
  0x655b59c3, 0x8f0ccc92, 0xffeff47d, 0x85845dd1, //
  0x6fa87e4f, 0xfe2ce6e0, 0xa3014314, 0x4e0811a1, //
  0xf7537e82, 0xbd3af235, 0x2ad7d2bb, 0xeb86d391, //
];

/// The per-round left-rotation amounts.
const List<int> _s = <int>[
  7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, 7, 12, 17, 22, //
  5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20, 5, 9, 14, 20, //
  4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23, 4, 11, 16, 23, //
  6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21, 6, 10, 15, 21, //
];
