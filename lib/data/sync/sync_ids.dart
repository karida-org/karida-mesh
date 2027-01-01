import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Ids that are the same on every phone and in Karida Cloud (UUID).
abstract final class SyncIds {
  static final _random = Random.secure();

  static String random() => _text(
    Uint8List.fromList([for (var i = 0; i < 16; i++) _random.nextInt(256)]),
    4,
  );

  /// Always the same for the same [text] (UUID version 5). A phone that was
  /// copied from another one so gives the same things the same ids.
  static String of(String text) => _text(
    Uint8List.fromList(
      sha1.convert([..._own, ...utf8.encode(text)]).bytes.sublist(0, 16),
    ),
    5,
  );

  /// Chosen once. Never change it.
  static const _own = [
    0x6b, 0x1f, 0x0c, 0x52, 0x9d, 0x3e, 0x4a, 0x77, //
    0xa4, 0x21, 0x5e, 0x90, 0x13, 0xc8, 0x6d, 0xf2,
  ];

  static String _text(Uint8List b, int version) {
    b[6] = (b[6] & 0x0f) | (version << 4);
    b[8] = (b[8] & 0x3f) | 0x80;
    final hex = [for (final x in b) x.toRadixString(16).padLeft(2, '0')].join();
    return [
      hex.substring(0, 8),
      hex.substring(8, 12),
      hex.substring(12, 16),
      hex.substring(16, 20),
      hex.substring(20),
    ].join('-');
  }
}
