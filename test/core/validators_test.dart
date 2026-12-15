import 'package:flutter_test/flutter_test.dart';
import 'package:yalafix/core/security/validators.dart';

void main() {
  group('email', () {
    test('accepts normal addresses and normalises case/whitespace', () {
      expect(isValidEmail('  Me@Mail.com '), isTrue);
      expect(normalizeEmail('  Me@Mail.com '), 'me@mail.com');
    });

    test('rejects malformed addresses', () {
      for (final bad in [
        '',
        'plain',
        'a@b',
        'a b@c.com',
        '@x.com',
        'a@@x.com',
      ]) {
        expect(isValidEmail(bad), isFalse, reason: bad);
      }
    });

    test('rejects absurdly long input', () {
      expect(isValidEmail('${'a' * 250}@x.com'), isFalse);
    });
  });

  group('password policy', () {
    test('accepts letters + digits of 10+ characters (any script)', () {
      expect(PasswordPolicy.isAcceptable('abcdefgh12'), isTrue);
      expect(PasswordPolicy.isAcceptable('abcd1234'), isFalse);
      expect(PasswordPolicy.isAcceptable('كلمةسر١٢٣٤'), isTrue);
    });

    test('reports each broken rule', () {
      expect(PasswordPolicy.check('a1'), contains(PasswordIssue.tooShort));
      expect(
        PasswordPolicy.check('12345678'),
        contains(PasswordIssue.needsLetter),
      );
      expect(
        PasswordPolicy.check('abcdefgh'),
        contains(PasswordIssue.needsDigit),
      );
      expect(
        PasswordPolicy.check('Password1'),
        contains(PasswordIssue.tooCommon),
      );
      expect(
        PasswordPolicy.check('${'a1' * 70}'),
        contains(PasswordIssue.tooLong),
      );
    });

    test('rejects a password that contains the e-mail name', () {
      expect(
        PasswordPolicy.check('layla2024x', email: 'layla@mail.com'),
        contains(PasswordIssue.containsEmail),
      );
      expect(
        PasswordPolicy.isAcceptable('tr0ub4dor&3', email: 'layla@mail.com'),
        isTrue,
      );
    });
  });
}
