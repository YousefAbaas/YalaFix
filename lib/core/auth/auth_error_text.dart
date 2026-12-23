import '../../l10n/generated/app_localizations.dart';
import 'auth_api.dart';

/// Localized text for every authentication failure the API documents
/// (400, 401, 403, 409, 423, 429), keyed by the stable error code and falling
/// back to the HTTP status. The server message is never shown.
String authErrorText(AppLocalizations l, ApiException e) => switch (e.code) {
  'network_error' => l.errNetwork,
  'request_timeout' => l.errTimeout,
  'unsupported_role' || 'forbidden' => l.errCustomerOnly,
  'email_not_verified' => l.errEmailNotVerified,
  'invalid_credentials' => l.errLoginInvalid,
  'account_suspended' => l.errAccountLocked,
  'not_authenticated' ||
  'missing_refresh_token' ||
  'refresh_token_reused' => l.errSessionExpired,
  'rate_limited' => l.errRateLimited,
  'email_already_registered' => l.errEmailTaken,
  'token_invalid' => l.errCodeInvalid,
  'validation_error' => l.errValidation,
  _ => switch (e.statusCode) {
    400 => l.errValidation,
    401 => l.errLoginInvalid,
    403 => l.errCustomerOnly,
    409 => l.errEmailTaken,
    423 => l.errAccountLocked,
    429 => l.errRateLimited,
    _ => l.errGeneric,
  },
};
