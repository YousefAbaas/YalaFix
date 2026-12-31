import { ApiException } from './authApi';
import type { I18nHelpers } from '../i18n';

/// Localized text for every authentication failure the API documents
/// (400, 401, 403, 409, 423, 429), keyed by the stable error code and falling
/// back to the HTTP status. The server message is never shown.
export function authErrorText(i18n: I18nHelpers, e: ApiException): string {
  const { t } = i18n;
  switch (e.code) {
    case 'network_error':
      return t('errNetwork');
    case 'request_timeout':
      return t('errTimeout');
    case 'unsupported_role':
    case 'forbidden':
      return t('errCustomerOnly');
    case 'email_not_verified':
      return t('errEmailNotVerified');
    case 'invalid_credentials':
      return t('errLoginInvalid');
    case 'account_suspended':
      return t('errAccountLocked');
    case 'not_authenticated':
    case 'missing_refresh_token':
    case 'refresh_token_reused':
      return t('errSessionExpired');
    case 'rate_limited':
      return t('errRateLimited');
    case 'email_already_registered':
      return t('errEmailTaken');
    case 'token_invalid':
      return t('errCodeInvalid');
    case 'validation_error':
      return t('errValidation');
    default:
      switch (e.statusCode) {
        case 400:
          return t('errValidation');
        case 401:
          return t('errLoginInvalid');
        case 403:
          return t('errCustomerOnly');
        case 409:
          return t('errEmailTaken');
        case 423:
          return t('errAccountLocked');
        case 429:
          return t('errRateLimited');
        default:
          return t('errGeneric');
      }
  }
}
