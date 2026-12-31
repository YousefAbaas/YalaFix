/// Client-side throttle for repeated verification attempts (OTP, login).
/// It only slows honest mistakes and brute-force from the UI - the server
/// must enforce the real rate limit.

export class AttemptLimiter {
  private failures = 0;
  private lockedUntil: number | null = null;

  constructor(
    private readonly maxFailures = 5,
    private readonly baseLockMs = 30_000,
    private readonly maxLockMs = 3_600_000,
    private readonly now: () => number = () => Date.now(),
  ) {}

  get remainingSeconds(): number {
    if (this.lockedUntil === null) return 0;
    const left = this.lockedUntil - this.now();
    return left <= 0 ? 0 : Math.ceil(left / 1000);
  }

  get isLocked(): boolean {
    return this.remainingSeconds > 0;
  }

  registerFailure(): void {
    this.failures += 1;
    if (this.failures < this.maxFailures) return;
    const strikes = this.failures - this.maxFailures;
    const factor = strikes > 20 ? 1 << 20 : 1 << strikes;
    const lock = Math.min(this.baseLockMs * factor, this.maxLockMs);
    this.lockedUntil = this.now() + lock;
  }

  reset(): void {
    this.failures = 0;
    this.lockedUntil = null;
  }
}
