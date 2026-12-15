/// Input validation shared by every form. Client-side checks are a UX
/// convenience only - the backend must enforce the same rules.
library;

/// Canonical form sent to the server: trimmed and lower-cased.
String normalizeEmail(String input) => input.trim().toLowerCase();

final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

bool isValidEmail(String input) {
  final email = normalizeEmail(input);
  return email.length <= 254 && _emailPattern.hasMatch(email);
}

enum PasswordIssue {
  tooShort,
  tooLong,
  needsLetter,
  needsDigit,
  tooCommon,
  containsEmail,
}

abstract final class PasswordPolicy {
  static const minLength = 10;
  static const maxLength = 128;

  static const _common = {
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
  };

  static final _letter = RegExp(r'\p{L}', unicode: true);
  static final _digit = RegExp(r'\p{Nd}', unicode: true);

  /// Returns every rule the password breaks (empty list = acceptable).
  static List<PasswordIssue> check(String password, {String? email}) {
    final issues = <PasswordIssue>[];
    if (password.length < minLength) issues.add(PasswordIssue.tooShort);
    if (password.length > maxLength) issues.add(PasswordIssue.tooLong);
    if (!_letter.hasMatch(password)) issues.add(PasswordIssue.needsLetter);
    if (!_digit.hasMatch(password)) issues.add(PasswordIssue.needsDigit);
    if (_common.contains(password.toLowerCase())) {
      issues.add(PasswordIssue.tooCommon);
    }
    if (email != null) {
      final local = normalizeEmail(email).split('@').first;
      if (local.length >= 3 && password.toLowerCase().contains(local)) {
        issues.add(PasswordIssue.containsEmail);
      }
    }
    return issues;
  }

  static bool isAcceptable(String password, {String? email}) =>
      check(password, email: email).isEmpty;
}
