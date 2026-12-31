import 'package:flutter_test/flutter_test.dart';
import 'package:yalafix/core/security/attempt_limiter.dart';

void main() {
  late DateTime clock;
  AttemptLimiter make() => AttemptLimiter(now: () => clock);

  setUp(() => clock = DateTime(2026, 1, 1, 12));

  test('stays open below the failure limit', () {
    final l = make();
    for (var i = 0; i < 4; i++) {
      l.registerFailure();
    }
    expect(l.isLocked, isFalse);
  });

  test('locks at the limit, then unlocks after the base delay', () {
    final l = make();
    for (var i = 0; i < 5; i++) {
      l.registerFailure();
    }
    expect(l.isLocked, isTrue);
    expect(l.remaining, const Duration(seconds: 30));

    clock = clock.add(const Duration(seconds: 31));
    expect(l.isLocked, isFalse);
  });

  test('lock doubles on each further failure and is capped', () {
    final l = make();
    for (var i = 0; i < 6; i++) {
      l.registerFailure();
    }
    expect(l.remaining, const Duration(seconds: 60));
    for (var i = 0; i < 40; i++) {
      l.registerFailure();
    }
    expect(l.remaining, const Duration(hours: 1));
  });

  test('reset clears the lock', () {
    final l = make();
    for (var i = 0; i < 5; i++) {
      l.registerFailure();
    }
    l.reset();
    expect(l.isLocked, isFalse);
  });
}
