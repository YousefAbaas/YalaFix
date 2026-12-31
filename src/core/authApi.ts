const DEFAULT_API_BASE_URL = 'https://yalafix.147-45-79-108.sslip.io';

export function resolveApiBaseUrl(raw?: string, isProd = import.meta.env.PROD): string {
  const cleaned = (raw?.trim() || DEFAULT_API_BASE_URL).replace(/\/+$/, '');
  let parsed: URL;
  try {
    parsed = new URL(cleaned);
  } catch {
    throw new Error('Invalid API base URL configuration.');
  }
  const isLocalHost =
    parsed.hostname === 'localhost' ||
    parsed.hostname === '127.0.0.1' ||
    parsed.hostname === '[::1]';
  if (parsed.protocol !== 'https:' && (isProd || !isLocalHost)) {
    throw new Error('API base URL must use HTTPS.');
  }
  return `${parsed.origin}${parsed.pathname}`.replace(/\/+$/, '');
}

/// Backend location. Override per build with VITE_API_BASE_URL.
export const ApiConfig = {
  baseUrl: resolveApiBaseUrl(import.meta.env.VITE_API_BASE_URL),
  endpoint(path: string): string {
    return `${this.baseUrl}${path}`;
  },
};

export class ApiException extends Error {
  constructor(
    public readonly statusCode: number,
    public readonly code: string,
    message: string,
  ) {
    super(message);
    this.name = 'ApiException';
  }
}

export interface AuthUser {
  id: string;
  email: string;
  role: string;
  fullName: string;
}

function parseAuthUser(json: Record<string, unknown>): AuthUser {
  return {
    id: json.id != null ? String(json.id) : '',
    email: json.email != null ? String(json.email) : '',
    role: (json.account_type ?? json.role) != null ? String(json.account_type ?? json.role) : '',
    fullName: (json.full_name ?? json.fullName) != null ? String(json.full_name ?? json.fullName) : '',
  };
}

const STORAGE_KEYS = {
  access: 'yalafix_access_token',
  refresh: 'yalafix_refresh_token',
  user: 'yalafix_user_profile',
};

export class SessionStore {
  get accessToken(): string | null {
    try {
      return localStorage.getItem(STORAGE_KEYS.access);
    } catch {
      return null;
    }
  }

  get refreshToken(): string | null {
    try {
      return localStorage.getItem(STORAGE_KEYS.refresh);
    } catch {
      return null;
    }
  }

  get userJson(): string | null {
    try {
      return localStorage.getItem(STORAGE_KEYS.user);
    } catch {
      return null;
    }
  }

  save(access: string, refresh: string): void {
    try {
      localStorage.setItem(STORAGE_KEYS.access, access);
      localStorage.setItem(STORAGE_KEYS.refresh, refresh);
    } catch {
      // Ignore storage quota / privacy mode errors.
    }
  }

  saveUser(json: string): void {
    try {
      localStorage.setItem(STORAGE_KEYS.user, json);
    } catch {
      // Ignore storage quota / privacy mode errors.
    }
  }

  signOut(): void {
    try {
      localStorage.removeItem(STORAGE_KEYS.access);
      localStorage.removeItem(STORAGE_KEYS.refresh);
      localStorage.removeItem(STORAGE_KEYS.user);
    } catch {
      // Ignore.
    }
  }
}

const REQUEST_TIMEOUT_MS = 25_000;
const PROFILE_TTL_MS = 60_000;
const JSON_HEADERS = {
  Accept: 'application/json',
  'Content-Type': 'application/json',
};

export class AuthApi {
  private refreshing: Promise<string> | null = null;
  private profileInFlight: Promise<AuthUser | null> | null = null;
  private profileCache: { user: AuthUser; cachedAt: number } | null = null;
  private onSessionCleared?: () => void;

  constructor(private readonly session: SessionStore = new SessionStore()) {}

  setSessionClearedListener(listener?: () => void): void {
    this.onSessionCleared = listener;
  }

  invalidateProfileCache(): void {
    this.profileCache = null;
    this.profileInFlight = null;
  }

  async login(email: string, password: string): Promise<AuthUser> {
    const response = await this.guard(() =>
      this.fetchWithTimeout(ApiConfig.endpoint('/api/v1/auth/login'), {
        method: 'POST',
        headers: JSON_HEADERS,
        body: JSON.stringify({ email: email.trim(), password }),
      }),
    );

    if (response.status !== 200) throw await this.toException(response);

    const decoded = await this.decodeJson(response);
    const data = isRecord(decoded.data) ? decoded.data : {};
    const access = typeof data.access_token === 'string' ? data.access_token : '';
    const refresh = typeof data.refresh_token === 'string' ? data.refresh_token : '';
    const userValue = data.user;

    if (!access || !refresh || !isRecord(userValue)) {
      throw new ApiException(502, 'invalid_auth_response', 'Incomplete authentication response.');
    }

    const user = parseAuthUser(userValue);
    if (!user.id || !user.email || !user.role) {
      throw new ApiException(502, 'invalid_user_response', 'Incomplete user information.');
    }

    // Customer app only; technician/admin accounts are rejected.
    if (user.role.toUpperCase() !== 'CUSTOMER') {
      throw new ApiException(403, 'unsupported_role', 'Customer accounts only.');
    }

    this.session.save(access, refresh);
    this.session.saveUser(JSON.stringify(user));
    this.profileCache = { user, cachedAt: Date.now() };
    this.profileInFlight = null;
    return user;
  }

  restoreSession(): AuthUser | null {
    try {
      const refresh = this.session.refreshToken;
      if (!refresh) return null;
      const raw = this.session.userJson;
      if (!raw) return null;
      const parsed = JSON.parse(raw);
      if (!isRecord(parsed)) return null;
      const user = parseAuthUser(parsed);
      return user.id && user.email && user.role.toUpperCase() === 'CUSTOMER' ? user : null;
    } catch {
      return null;
    }
  }

  async authorizedSend(
    method: string,
    path: string,
    body?: Record<string, unknown>,
    signal?: AbortSignal,
  ): Promise<Response> {
    const token = this.session.accessToken;
    if (!token) {
      throw new ApiException(401, 'not_authenticated', 'Sign in required.');
    }

    const first = await this.sendWithToken(method, path, token, body, signal);
    if (first.status !== 401) return first;

    const current = this.session.accessToken;
    const fresh = current && current !== token ? current : await this.refreshOnce();
    return this.sendWithToken(method, path, fresh, body, signal);
  }

  async fetchProfile(options?: {
    signal?: AbortSignal;
    force?: boolean;
  }): Promise<AuthUser | null> {
    const force = options?.force === true;
    const now = Date.now();
    if (!force && this.profileCache && now - this.profileCache.cachedAt < PROFILE_TTL_MS) {
      return this.profileCache.user;
    }

    if (options?.signal?.aborted) {
      throw new ApiException(0, 'request_aborted', 'Request aborted.');
    }

    if (!force && this.profileInFlight && !options?.signal) {
      return this.profileInFlight;
    }

    const run = async (): Promise<AuthUser | null> => {
      const response = await this.authorizedSend(
        'GET',
        '/api/v1/auth/me',
        undefined,
        options?.signal,
      );
      if (response.status !== 200) throw await this.toException(response);
      const decoded = await this.decodeJson(response);
      const data = decoded.data;
      if (!isRecord(data) || !data.email) return null;
      const user = parseAuthUser(data);
      if (!user.id || user.role.toUpperCase() !== 'CUSTOMER') return null;
      this.session.saveUser(JSON.stringify(user));
      this.profileCache = { user, cachedAt: Date.now() };
      return user;
    };

    if (options?.signal) {
      return run();
    }

    const p = run().finally(() => {
      if (this.profileInFlight === p) this.profileInFlight = null;
    });
    this.profileInFlight = p;
    return p;
  }

  async changePassword(currentPassword: string, newPassword: string): Promise<void> {
    const response = await this.authorizedSend('POST', '/api/v1/auth/password/change', {
      current_password: currentPassword,
      new_password: newPassword,
    });
    if (response.status !== 200) throw await this.toException(response);
  }

  async logoutAll(): Promise<void> {
    const response = await this.authorizedSend('POST', '/api/v1/auth/logout-all');
    if (response.status !== 200) throw await this.toException(response);
    this.invalidateProfileCache();
    this.session.signOut();
  }

  async registerCustomer(fullName: string, email: string, password: string): Promise<void> {
    await this.post(
      '/api/v1/auth/register/customer',
      {
        email: email.trim(),
        password,
        full_name: fullName.trim(),
      },
      201,
    );
  }

  async requestEmailVerification(email: string): Promise<void> {
    await this.post('/api/v1/auth/email/verification/request', {
      email: email.trim(),
    });
  }

  async confirmEmailVerification(email: string, code: string): Promise<void> {
    await this.post('/api/v1/auth/email/verification/confirm', {
      email: email.trim(),
      code,
    });
  }

  async requestPasswordReset(email: string): Promise<void> {
    await this.post('/api/v1/auth/password/forgot', { email: email.trim() });
  }

  async resetPassword(email: string, code: string, newPassword: string): Promise<void> {
    await this.post('/api/v1/auth/password/reset', {
      email: email.trim(),
      code,
      new_password: newPassword,
    });
  }

  async logout(): Promise<void> {
    const refresh = this.session.refreshToken;
    if (refresh) {
      try {
        await this.fetchWithTimeout(
          ApiConfig.endpoint('/api/v1/auth/logout'),
          {
            method: 'POST',
            headers: JSON_HEADERS,
            body: JSON.stringify({ refresh_token: refresh }),
          },
          3000,
        );
      } catch {
        // Offline or rejected: always clear local session.
      }
    }
    this.invalidateProfileCache();
    this.session.signOut();
  }

  private async post(
    path: string,
    body: Record<string, unknown>,
    expect = 200,
  ): Promise<void> {
    const response = await this.guard(() =>
      this.fetchWithTimeout(ApiConfig.endpoint(path), {
        method: 'POST',
        headers: JSON_HEADERS,
        body: JSON.stringify(body),
      }),
    );
    if (response.status !== expect) throw await this.toException(response);
  }

  private refreshOnce(): Promise<string> {
    if (this.refreshing) return this.refreshing;
    const p = this.refreshAccessToken().finally(() => {
      this.refreshing = null;
    });
    this.refreshing = p;
    return p;
  }

  private async refreshAccessToken(): Promise<string> {
    const refresh = this.session.refreshToken;
    if (!refresh) {
      throw new ApiException(401, 'missing_refresh_token', 'No saved session.');
    }
    const response = await this.guard(() =>
      this.fetchWithTimeout(ApiConfig.endpoint('/api/v1/auth/refresh'), {
        method: 'POST',
        headers: JSON_HEADERS,
        body: JSON.stringify({ refresh_token: refresh }),
      }),
    );
    if (response.status !== 200) {
      const err = await this.toException(response);
      if (response.status === 400 || response.status === 401 || response.status === 403) {
        this.invalidateProfileCache();
        this.session.signOut();
        this.onSessionCleared?.();
      }
      throw err;
    }
    const decoded = await this.decodeJson(response);
    const data = isRecord(decoded.data) ? decoded.data : {};
    const access = typeof data.access_token === 'string' ? data.access_token : '';
    if (!access) {
      throw new ApiException(502, 'invalid_refresh_response', 'Incomplete refresh response.');
    }
    const rotated = typeof data.refresh_token === 'string' ? data.refresh_token : '';
    this.session.save(access, rotated || refresh);
    return access;
  }

  private sendWithToken(
    method: string,
    path: string,
    token: string,
    body?: Record<string, unknown>,
    signal?: AbortSignal,
  ): Promise<Response> {
    const headers: Record<string, string> = {
      Accept: 'application/json',
      Authorization: `Bearer ${token}`,
    };
    if (body) headers['Content-Type'] = 'application/json';
    return this.guard(
      () =>
        this.fetchWithTimeout(
          ApiConfig.endpoint(path),
          {
            method: method.toUpperCase(),
            headers,
            body: body ? JSON.stringify(body) : undefined,
          },
          REQUEST_TIMEOUT_MS,
          signal,
        ),
      signal,
    );
  }

  private async fetchWithTimeout(
    url: string,
    init: RequestInit,
    timeoutMs = REQUEST_TIMEOUT_MS,
    externalSignal?: AbortSignal,
  ): Promise<Response> {
    const controller = new AbortController();
    const onExternalAbort = () => controller.abort();
    if (externalSignal) {
      if (externalSignal.aborted) {
        controller.abort();
      } else {
        externalSignal.addEventListener('abort', onExternalAbort, { once: true });
      }
    }
    const timer = globalThis.setTimeout(() => controller.abort(), timeoutMs);
    try {
      return await fetch(url, { ...init, signal: controller.signal });
    } finally {
      globalThis.clearTimeout(timer);
      externalSignal?.removeEventListener('abort', onExternalAbort);
    }
  }

  private async guard(
    call: () => Promise<Response>,
    externalSignal?: AbortSignal,
  ): Promise<Response> {
    try {
      return await call();
    } catch (err) {
      if (externalSignal?.aborted) {
        throw new ApiException(0, 'request_aborted', 'Request aborted.');
      }
      if (err instanceof DOMException && err.name === 'AbortError') {
        throw new ApiException(0, 'request_timeout', 'Request timed out.');
      }
      throw new ApiException(0, 'network_error', 'Network unreachable.');
    }
  }

  private async toException(response: Response): Promise<ApiException> {
    const decoded = await this.decodeJson(response);
    const errorObj = isRecord(decoded.error) ? decoded.error : decoded;
    const code =
      errorObj.code != null
        ? String(errorObj.code).toLowerCase()
        : `http_${response.status}`;
    const message =
      errorObj.message != null ? String(errorObj.message) : `HTTP ${response.status}`;
    return new ApiException(response.status, code, message);
  }

  private async decodeJson(response: Response): Promise<Record<string, unknown>> {
    try {
      const value = await response.json();
      return isRecord(value) ? value : {};
    } catch {
      return {};
    }
  }
}

function isRecord(val: unknown): val is Record<string, unknown> {
  return typeof val === 'object' && val !== null && !Array.isArray(val);
}

export const defaultAuthApi = new AuthApi();
