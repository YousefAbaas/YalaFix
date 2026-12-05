import 'package:flutter_test/flutter_test.dart';
import 'package:yalafix/core/emergency/dialer.dart';

void main() {
  test('dialUri builds a tel: link for the dialer', () {
    expect(dialUri('113').toString(), 'tel:113');
    expect(dialUri('113').scheme, 'tel');
  });

  test('civil defence number defaults to Syria fire brigade 113', () {
    expect(civilDefenseNumber, '113');
  });
}
