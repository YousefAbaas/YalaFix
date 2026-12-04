/// Client-side throttle for repeated verification attempts (OTP, login).
/// It only slows honest mistakes and brute-force from the UI - the server
/// must enforce the real rate limit.
library;

class AttemptLimiter {
  AttemptLimiter({
    this.maxFailures = 5,
    this.baseLock = const Duration(seconds: 30),
    this.maxLock = const Duration(hours: 1),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final int maxFailures;
  final Duration baseLock;
  final Duration maxLock;
  final DateTime Function() _now;

  int _failures = 0;
  DateTime? _lockedUntil;

  Duration get remaining {
    final until = _lockedUntil;
    if (until == null) return Duration.zero;
    final left = until.difference(_now());
    return left.isNegative ? Duration.zero : left;
  }

  bool get isLocked => remaining > Duration.zero;

  /// Call after a rejected attempt. The lock doubles with every further
  /// failure once [maxFailures] is reached, up to [maxLock].
  void registerFailure() {
    _failures++;
    if (_failures < maxFailures) return;
    final strikes = _failures - maxFailures;
    final factor = strikes > 20 ? 1 << 20 : 1 << strikes;
    final lock = baseLock * factor;
    _lockedUntil = _now().add(lock > maxLock ? maxLock : lock);
  }

  void reset() {
    _failures = 0;
    _lockedUntil = null;
  }
}
