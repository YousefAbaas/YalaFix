/// Input validation shared by every form. Client-side checks are a UX
/// convenience only - the backend must enforce the same rules.

export function normalizeEmail(input: string): string {
  return input.trim().toLowerCase();
}

const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;

export function isValidEmail(input: string): boolean {
  const email = normalizeEmail(input);
  return email.length <= 254 && EMAIL_PATTERN.test(email);
}

export type PasswordIssue =
  | 'tooShort'
  | 'tooLong'
  | 'needsLetter'
  | 'needsDigit'
  | 'tooCommon'
  | 'containsEmail';

const COMMON_PASSWORDS = new Set([
  'password',
  'password1',
  '12345678',
  '123456789',
  '1234567890',
  'qwerty123',
  'iloveyou',
  '11111111',
  '00000000',
  'abc12345',
]);

const LETTER_PATTERN = /\p{L}/u;
const DIGIT_PATTERN = /\p{Nd}/u;

export const PasswordPolicy = {
  minLength: 10,
  maxLength: 128,

  check(password: string, email?: string): PasswordIssue[] {
    const issues: PasswordIssue[] = [];
    if (password.length < this.minLength) issues.push('tooShort');
    if (password.length > this.maxLength) issues.push('tooLong');
    if (!LETTER_PATTERN.test(password)) issues.push('needsLetter');
    if (!DIGIT_PATTERN.test(password)) issues.push('needsDigit');
    if (COMMON_PASSWORDS.has(password.toLowerCase())) {
      issues.push('tooCommon');
    }
    if (email) {
      const local = normalizeEmail(email).split('@')[0];
      if (local && local.length >= 3 && password.toLowerCase().includes(local)) {
        issues.push('containsEmail');
      }
    }
    return issues;
  },

  isAcceptable(password: string, email?: string): boolean {
    return this.check(password, email).length === 0;
  },
};
