import 'package:flutter_test/flutter_test.dart';
import 'package:yalafix/core/security/text_sanitizer.dart';

void main() {
  test('strips bidi override/isolate controls (spoofing)', () {
    expect(stripBidiControls('abc\u202Edef\u2066ghi\u2069'), 'abcdefghi');
  });

  test('removes control characters but keeps newline and tab', () {
    expect(sanitizeChatText('a\u0000b\u0007c\nd\te'), 'abc\nd\te');
  });

  test('trims and caps by code points without splitting emoji', () {
    expect(sanitizeChatText('   hi   '), 'hi');
    final long = '😀' * 3000;
    final cut = sanitizeChatText(long, maxLength: 5);
    expect(cut.runes.length, 5);
    expect(cut, '😀😀😀😀😀');
  });

  test('isolateLtr wraps a run without altering it', () {
    expect(isolateLtr('TR-2048'), '\u2066TR-2048\u2069');
    expect(stripBidiControls(isolateLtr('TR-2048')), 'TR-2048');
  });
}
