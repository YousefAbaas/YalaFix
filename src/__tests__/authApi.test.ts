import { afterEach, describe, expect, it, mock } from 'bun:test';
import { ApiException, AuthApi, SessionStore } from '../core/authApi';

class MemorySessionStore extends SessionStore {
  private map = new Map<string, string>();
  override get accessToken(): string | null {
    return this.map.get('access') ?? null;
  }
  override get refreshToken(): string | null {
    return this.map.get('refresh') ?? null;
  }
  override get userJson(): string | null {
    return this.map.get('user') ?? null;
  }
  override save(access: string, refresh: string): void {
    this.map.set('access', access);
    this.map.set('refresh', refresh);
  }
  override saveUser(json: string): void {
    this.map.set('user', json);
  }
  override signOut(): void {
    this.map.clear();
  }
}

const originalFetch = globalThis.fetch;
const originalWindow = globalThis.window;

function installWindowTimers() {
  if (typeof globalThis.window === 'undefined') {
    (globalThis as unknown as { window: { setTimeout: typeof setTimeout; clearTimeout: typeof clearTimeout } }).window = {
      setTimeout: globalThis.setTimeout.bind(globalThis),
      clearTimeout: globalThis.clearTimeout.bind(globalThis),
    };
  }
}

function jsonResponse(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json' },
  });
}

afterEach(() => {
  globalThis.fetch = originalFetch;
  if (originalWindow === undefined) {
    delete (globalThis as unknown as { window?: unknown }).window;
  } else {
    globalThis.window = originalWindow;
  }
});

describe('AuthApi', () => {
  it('enforces CUSTOMER-only accounts on login', async () => {
    installWindowTimers();
    globalThis.fetch = mock(async () =>
      jsonResponse({
        data: {
          access_token: 'acc-1',
          refresh_token: 'ref-1',
          user: { id: 'u1', email: 'tech@mail.com', account_type: 'TECHNICIAN', full_name: 'T' },
        },
      }),
    ) as unknown as typeof fetch;

    const api = new AuthApi(new MemorySessionStore());
    await expect(api.login('tech@mail.com', 'StrongPass99')).rejects.toMatchObject({
      statusCode: 403,
      code: 'unsupported_role',
    });
  });

  it('deduplicates concurrent refresh-token calls', async () => {
    installWindowTimers();
    let refreshCalls = 0;
    const store = new MemorySessionStore();
    store.save('expired-acc', 'ref-1');

    globalThis.fetch = mock(async (url: string | URL | Request, init?: RequestInit) => {
      const u = String(url);
      if (u.endsWith('/api/v1/auth/refresh')) {
        refreshCalls += 1;
        await new Promise((r) => setTimeout(r, 15));
        return jsonResponse({ data: { access_token: 'fresh-acc', refresh_token: 'ref-2' } });
      }
      const auth = new Headers(init?.headers).get('Authorization');
      if (auth === 'Bearer expired-acc') return jsonResponse({ error: { code: 'token_expired' } }, 401);
      return jsonResponse({ ok: true });
    }) as unknown as typeof fetch;

    const api = new AuthApi(store);
    const [r1, r2] = await Promise.all([
      api.authorizedSend('GET', '/api/v1/auth/me'),
      api.authorizedSend('GET', '/api/v1/auth/me'),
    ]);

    expect(r1.status).toBe(200);
    expect(r2.status).toBe(200);
    expect(refreshCalls).toBe(1);
    expect(store.accessToken).toBe('fresh-acc');
    expect(store.refreshToken).toBe('ref-2');
  });

  it('caches fetchProfile with TTL, deduplicates concurrent calls, and clears on logout', async () => {
    installWindowTimers();
    let meCalls = 0;
    const store = new MemorySessionStore();
    store.save('acc-1', 'ref-1');

    globalThis.fetch = mock(async (url: string | URL | Request) => {
      const u = String(url);
      if (u.endsWith('/api/v1/auth/me')) {
        meCalls += 1;
        await new Promise((r) => setTimeout(r, 10));
        return jsonResponse({
          data: { id: 'c1', email: 'c@mail.com', role: 'CUSTOMER', full_name: 'Tariq' },
        });
      }
      return jsonResponse({ ok: true });
    }) as unknown as typeof fetch;

    const api = new AuthApi(store);
    const [p1, p2] = await Promise.all([api.fetchProfile(), api.fetchProfile()]);
    expect(p1?.fullName).toBe('Tariq');
    expect(p2?.fullName).toBe('Tariq');
    expect(meCalls).toBe(1);

    // Subsequent call within TTL returns cached user with no network fetch.
    const p3 = await api.fetchProfile();
    expect(p3?.fullName).toBe('Tariq');
    expect(meCalls).toBe(1);

    await api.logout();
    expect(store.accessToken).toBeNull();
    await expect(api.fetchProfile()).rejects.toBeInstanceOf(ApiException);
  });

  it('clears session and invokes listener when refresh token is rejected', async () => {
    installWindowTimers();
    let cleared = 0;
    const store = new MemorySessionStore();
    store.save('expired-acc', 'bad-ref');

    globalThis.fetch = mock(async (url: string | URL | Request) => {
      if (String(url).endsWith('/api/v1/auth/refresh')) {
        return jsonResponse({ error: { code: 'refresh_token_reused' } }, 401);
      }
      return jsonResponse({ error: { code: 'token_expired' } }, 401);
    }) as unknown as typeof fetch;

    const api = new AuthApi(store);
    api.setSessionClearedListener(() => {
      cleared += 1;
    });

    await expect(api.authorizedSend('GET', '/api/v1/auth/me')).rejects.toMatchObject({
      code: 'refresh_token_reused',
    });
    expect(cleared).toBe(1);
    expect(store.refreshToken).toBeNull();
  });

  it('propagates external AbortSignal as request_aborted', async () => {
    installWindowTimers();
    const store = new MemorySessionStore();
    store.save('acc-1', 'ref-1');

    const controller = new AbortController();
    controller.abort();

    const api = new AuthApi(store);
    await expect(api.fetchProfile({ signal: controller.signal })).rejects.toMatchObject({
      code: 'request_aborted',
    });
  });
});
