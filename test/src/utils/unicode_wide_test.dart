import 'package:flutter_test/flutter_test.dart';
import 'package:xterm/src/utils/unicode_v11.dart';

void main() {
  test('emoji added after Unicode 11 are two cells wide', () {
    for (final cp in [0x1FA99, 0x1F972, 0x1FAE1, 0x1FA84, 0x1FAF6, 0x1F6DC]) {
      expect(unicodeV11.wcwidth(cp), 2, reason: cp.toRadixString(16));
    }
  });

  test('narrow characters stay narrow', () {
    for (final cp in [0x41, 0x1F7E0 - 1, 0x1FAFF, 0x1FA00]) {
      expect(unicodeV11.wcwidth(cp), 1, reason: cp.toRadixString(16));
    }
    expect(unicodeV11.wcwidth(0x1F510), 2);
  });
}
