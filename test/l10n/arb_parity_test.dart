import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _arb(String locale) =>
    jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
        as Map<String, dynamic>;

Set<String> _keys(Map<String, dynamic> arb) =>
    arb.keys.where((k) => !k.startsWith('@')).toSet();

final _placeholder = RegExp(r'\{(\w+)(?:,|\})');

Set<String> _placeholdersIn(String message) =>
    _placeholder.allMatches(message).map((m) => m.group(1)!).toSet();

void main() {
  final en = _arb('en');
  final ar = _arb('ar');

  test('every key exists in both locales', () {
    expect(_keys(ar), _keys(en));
  });

  test('placeholders match between locales and the template metadata', () {
    for (final key in _keys(en)) {
      final declared =
          ((en['@$key'] as Map<String, dynamic>?)?['placeholders'] as Map?)
              ?.keys
              .cast<String>()
              .toSet() ??
          <String>{};
      final inEn = _placeholdersIn(en[key] as String);
      final inAr = _placeholdersIn(ar[key] as String);
      expect(inEn, declared, reason: 'en placeholders of "$key"');
      expect(inAr, declared, reason: 'ar placeholders of "$key"');
    }
  });

  test('Arabic plurals provide all six CLDR categories', () {
    for (final key in _keys(ar)) {
      final message = ar[key] as String;
      if (!message.contains('plural,')) continue;
      for (final category in ['zero', 'one', 'two', 'few', 'many', 'other']) {
        expect(
          message,
          contains('$category{'),
          reason: '"$key" lacks $category',
        );
      }
    }
  });

  test('no empty translations', () {
    for (final key in _keys(en)) {
      expect((en[key] as String).trim(), isNotEmpty, reason: 'en $key');
      expect((ar[key] as String).trim(), isNotEmpty, reason: 'ar $key');
    }
  });

  test('generated Dart is in sync with the ARB template', () {
    final generated = File('lib/l10n/generated/app_localizations.dart')
        .readAsStringSync();
    for (final key in _keys(en)) {
      expect(
        RegExp('String (get )?$key\\b').hasMatch(generated),
        isTrue,
        reason: '"$key" missing - run `flutter gen-l10n`',
      );
    }
  });
}
