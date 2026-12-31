import 'package:flutter_test/flutter_test.dart';
import 'package:yalafix/core/auth/auth_api.dart';
import 'package:yalafix/core/auth/auth_error_text.dart';
import 'package:yalafix/l10n/generated/app_localizations_en.dart';

ApiException _e(int status, String code) =>
    ApiException(statusCode: status, code: code, message: 'ignored');

void main() {
  final l = AppLocalizationsEn();

  test('403 for an admin or technician account says customers only', () {
    expect(authErrorText(l, _e(403, 'forbidden')), l.errCustomerOnly);
    expect(authErrorText(l, _e(403, 'http_403')), l.errCustomerOnly);
  });

  test('403 for an unverified e-mail asks to verify', () {
    expect(
      authErrorText(l, _e(403, 'email_not_verified')),
      l.errEmailNotVerified,
    );
  });

  test('every documented status has its own message', () {
    expect(authErrorText(l, _e(401, 'invalid_credentials')), l.errLoginInvalid);
    expect(authErrorText(l, _e(423, 'account_suspended')), l.errAccountLocked);
    expect(authErrorText(l, _e(429, 'rate_limited')), l.errRateLimited);
    expect(
      authErrorText(l, _e(409, 'email_already_registered')),
      l.errEmailTaken,
    );
    expect(authErrorText(l, _e(401, 'token_invalid')), l.errCodeInvalid);
    expect(authErrorText(l, _e(400, 'validation_error')), l.errValidation);
  });

  test('without a code the HTTP status decides, and unknown is generic', () {
    expect(authErrorText(l, _e(423, 'http_423')), l.errAccountLocked);
    expect(authErrorText(l, _e(429, 'http_429')), l.errRateLimited);
    expect(authErrorText(l, _e(500, 'http_500')), l.errGeneric);
  });

  test('network problems are reported as such', () {
    expect(authErrorText(l, _e(0, 'network_error')), l.errNetwork);
    expect(authErrorText(l, _e(0, 'request_timeout')), l.errTimeout);
  });
}
