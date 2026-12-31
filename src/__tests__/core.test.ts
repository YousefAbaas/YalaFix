import { describe, expect, it } from 'bun:test';
import en from '../i18n/en.json';
import { buildI18nHelpers } from '../i18n/helpers';
import { AttemptLimiter } from '../core/attemptLimiter';
import { ApiException, resolveApiBaseUrl } from '../core/authApi';
import { authErrorText } from '../core/authErrorText';
import { dialUri, sanitizeDialNumber } from '../core/dialer';
import { isolateLtr, sanitizeChatText, stripBidiControls } from '../core/textSanitizer';
import { isValidEmail, normalizeEmail, PasswordPolicy } from '../core/validators';

describe('validators', () => {
  it('normalizes and validates email addresses', () => {
    expect(normalizeEmail('  User@Mail.COM ')).toBe('user@mail.com');
    expect(isValidEmail('user@example.com')).toBe(true);
    expect(isValidEmail('bad-email')).toBe(false);
    expect(isValidEmail('a@b.c')).toBe(false);
    expect(isValidEmail(`${'a'.repeat(250)}@b.com`)).toBe(false);
  });

  it('enforces PasswordPolicy including Unicode Arabic letters', () => {
    expect(PasswordPolicy.isAcceptable('StrongPass99', 'me@example.com')).toBe(true);
    expect(PasswordPolicy.isAcceptable('كلمةمرورقوية99', 'me@example.com')).toBe(true);
    expect(PasswordPolicy.check('short1')).toContain('tooShort');
    expect(PasswordPolicy.check('1234567890')).toContain('needsLetter');
    expect(PasswordPolicy.check('abcdefghij')).toContain('needsDigit');
    expect(PasswordPolicy.check('password1')).toContain('tooCommon');
    expect(PasswordPolicy.check('myname12345', 'myname@example.com')).toContain('containsEmail');
  });
});

describe('textSanitizer', () => {
  it('strips bidi override and control characters safely', () => {
    expect(stripBidiControls('abc\u202Edef\u200F')).toBe('abcdef');
    expect(sanitizeChatText('  hi\u0000\u202E there  ')).toBe('hi there');
    expect(isolateLtr('123')).toBe('\u2066123\u2069');
  });

  it('caps length by Unicode code points without splitting emoji', () => {
    expect(sanitizeChatText('😀😀😀😀', 2)).toBe('😀😀');
  });
});

describe('AttemptLimiter', () => {
  it('locks after max failures with exponential backoff and resets cleanly', () => {
    let now = 1_000;
    const limiter = new AttemptLimiter(3, 10_000, 30_000, () => now);
    limiter.registerFailure();
    limiter.registerFailure();
    expect(limiter.isLocked).toBe(false);
    limiter.registerFailure();
    expect(limiter.isLocked).toBe(true);
    expect(limiter.remainingSeconds).toBe(10);

    // Next strike doubles lock duration
    limiter.registerFailure();
    expect(limiter.remainingSeconds).toBe(20);

    // Next strike caps at maxLockMs
    limiter.registerFailure();
    expect(limiter.remainingSeconds).toBe(30);

    now += 31_000;
    expect(limiter.isLocked).toBe(false);

    limiter.registerFailure();
    limiter.reset();
    expect(limiter.isLocked).toBe(false);
  });
});

describe('dialer & API URL security', () => {
  it('sanitizes tel: URI inputs strictly', () => {
    expect(sanitizeDialNumber(' +963 113;evil ')).toBe('+963113');
    expect(sanitizeDialNumber('abc')).toBe('113');
    expect(dialUri('113')).toBe('tel:113');
    expect(dialUri('113\nfoo')).toBe('tel:113');
  });

  it('enforces HTTPS for production API URLs', () => {
    expect(resolveApiBaseUrl('https://api.yalafix.com/', true)).toBe('https://api.yalafix.com');
    expect(() => resolveApiBaseUrl('http://api.yalafix.com', true)).toThrow();
    expect(() => resolveApiBaseUrl('http://localhost:8080', true)).toThrow();
    expect(resolveApiBaseUrl('http://localhost:8080/', false)).toBe('http://localhost:8080');
    expect(() => resolveApiBaseUrl('not-a-url', false)).toThrow();
  });
});

describe('authErrorText', () => {
  it('maps error codes and status codes without exposing raw server messages', () => {
    const enI18n = buildI18nHelpers('en', 'en', en, en, () => {});
    const secret = 'INTERNAL_STACK_TRACE_SECRET';
    expect(authErrorText(enI18n, new ApiException(401, 'invalid_credentials', secret))).toBe(
      en.errLoginInvalid,
    );
    expect(authErrorText(enI18n, new ApiException(403, 'unsupported_role', secret))).toBe(
      en.errCustomerOnly,
    );
    expect(authErrorText(enI18n, new ApiException(429, 'unknown_code', secret))).toBe(
      en.errRateLimited,
    );
    expect(authErrorText(enI18n, new ApiException(500, 'weird', secret))).toBe(en.errGeneric);
    expect(authErrorText(enI18n, new ApiException(500, 'weird', secret))).not.toContain(secret);
  });
});
