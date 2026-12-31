import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Iterable<File> _libFiles() =>
    Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        // Normalise path separators so this also works on Windows.
        .where((f) => !f.path.replaceAll('\\', '/').startsWith('lib/l10n/'));

void main() {
  test('no hard-coded Arabic text outside lib/l10n (use the ARB files)', () {
    final arabic = RegExp('[\u0600-\u06FF]');
    final offenders = <String>[];
    for (final f in _libFiles()) {
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (arabic.hasMatch(lines[i])) offenders.add('${f.path}:${i + 1}');
      }
    }
    expect(offenders, isEmpty);
  });

  test('geometry is directional (mirrors in RTL)', () {
    final banned = RegExp(
      r'EdgeInsets\.fromLTRB|EdgeInsets\.only\([^)]*\b(left|right)\b|'
      r'Alignment\.(center|top|bottom)(Left|Right)|Positioned\(|'
      r'TextAlign\.(left|right)|BorderRadius\.only\([^)]*(Left|Right)|\bleft:|\bright:',
    );
    final offenders = <String>[];
    for (final f in _libFiles()) {
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (banned.hasMatch(lines[i])) offenders.add('${f.path}:${i + 1}');
      }
    }
    expect(offenders, isEmpty);
  });

  test('no print/debugPrint and no runtime font download', () {
    final banned = RegExp(r'\b(print|debugPrint)\(|google_fonts');
    final offenders = <String>[];
    for (final f in _libFiles()) {
      final lines = f.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (banned.hasMatch(lines[i])) offenders.add('${f.path}:${i + 1}');
      }
    }
    expect(offenders, isEmpty);
    expect(
      File('pubspec.yaml').readAsStringSync(),
      isNot(contains('google_fonts:')),
    );
  });

  test('platform hardening stays in place', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains('android:allowBackup="false"'));
    expect(manifest, contains('android:usesCleartextTraffic="false"'));
    expect(manifest, isNot(contains('com.example')));
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    expect(plist, isNot(contains('NSAllowsArbitraryLoads')));
  });
}
