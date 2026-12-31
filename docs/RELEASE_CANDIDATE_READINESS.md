# YalaFix Web — Release Candidate Readiness, Backend Matrix & Deployment Checklist

This document accompanies the Release Candidate verification pass. Every status below reflects executed evidence rather than assumed completion.

## 1. Bundle Size Objective Analysis (Measured)

| Metric | Objective | Actual Production Build | Delta |
|---|---|---|---|
| Initial JS (raw) | `< 200 KB` | **`255.18 kB`** (`index-BgzeznHb.js`) | `+55.18 kB` |
| Initial JS (gzip) | `< 65 KB` | **`80.41 kB`** | `+15.41 kB` |
| Bare React 19 + ReactDOM 19 (`createRoot` only, 0 app code) | — | **`222.93 kB` raw / `69.12 kB` gzip** | — |
| YalaFix entry app code (router, providers, auth, i18n loader, error boundary, icons) | — | **`~32.25 kB` raw / `~11.29 kB` gzip** | — |
| Initial CSS | — | **`43.42 kB` raw / `9.09 kB` gzip** | — |
| Lazy `LocationPicker` (Leaflet JS + CSS) | Deferred | **`154.23 kB` / `45.27 kB` gzip** JS + `15.61 kB` / `6.46 kB` gzip CSS | Loaded only at Signup Step 1 |
| Dynamic Locales | Deferred | `en`: `23.80 kB` (`8.84 kB` gzip), `ar`: `28.65 kB` (`9.99 kB` gzip) | Only active locale fetched |

**Engineering conclusion:** Reached the practical floor for **React 19.0.0 + `react-dom` 19.0.0** without changing the framework stack. Because bare React 19 + ReactDOM 19 alone exceeds both targets (`222.93 kB` raw / `69.12 kB` gzip), hitting `< 200 KB / < 65 KB` would require either:
1. Replacing React 19 with a smaller compatible runtime (e.g., Preact — breaks the "do not change the existing technology stack" constraint and risks compatibility regressions), or
2. Adopting an adjusted, technically justified React 19 budget: **≤ 265 kB raw / ≤ 85 kB gzip** for the initial entry chunk (currently **`255.18 kB` raw / `80.41 kB` gzip**, passing with headroom).

## 2. Font & Image Optimization Status

- **Images (`public/assets/images/`)**: **VERIFIED COMPLETE**. All 7 PNG assets converted to WebP (`-strip -quality 86`): **`954.5 KiB` → `243.5 KiB` (−74.5%)**. Components use `<picture>` with WebP primary and PNG fallback. `favicon-32.png` (`2.5 KiB`) and `favicon-48.png` (`4.6 KiB`) generated and linked. Chromium E2E confirmed WebP active with `0` broken images and `CLS = 0`.
- **Fonts (`public/assets/fonts/`)**: **BLOCKED BY ENVIRONMENT (WOFF2)**. `Almarai-Regular.ttf` (`150K`), `Almarai-Bold.ttf` (`153K`), and `Almarai-ExtraBold.ttf` (`165K`) are preserved intact, preloaded (`Regular` + `Bold`), and verified loaded (`Almarai:400/700/800`) with full Arabic shaping/diacritics in headless Chromium. Because `woff2_compress`, `brotli`, `fontTools`, and `pyftsubset` are not installed in this container, TTF → WOFF2 conversion must be run externally:
  ```bash
  # Using woff2 tools (Linux/macOS):
  woff2_compress public/assets/fonts/Almarai-Regular.ttf
  woff2_compress public/assets/fonts/Almarai-Bold.ttf
  woff2_compress public/assets/fonts/Almarai-ExtraBold.ttf
  # Or using fontTools + brotli:
  python3 -m pip install fonttools brotli
  for f in public/assets/fonts/Almarai-*.ttf; do
    fonttools ttLib.woff2 compress -o "${f%.ttf}.woff2" "$f"
  done
  ```
  Then update `@font-face` in `src/index.css` to list `format("woff2")` before `format("truetype")`, and update the preload links in `index.html` to `type="font/woff2"`.

## 3. Real Backend Integration Matrix

Based strictly on `docs/BACKEND_REQUIREMENTS.md` and `src/core/authApi.ts` (no invented routes or fields):

| Feature | Classification | Current Frontend State | Exact Backend Requirement |
|---|---|---|---|
| Customer login | **Fully connected** | `POST /api/v1/auth/login`, CUSTOMER-only check | Move refresh token to `HttpOnly; Secure; SameSite` cookie for web |
| Customer registration | **Fully connected** | `POST /api/v1/auth/register/customer` (name, email, password) | Accept address/coordinates when profile address API is added |
| Email verification (OTP) | **Fully connected** | `POST /api/v1/auth/email/verification/request` & `.../confirm` | Enforce rate limiting and lockout server-side |
| Token refresh & logout | **Fully connected** | `POST /api/v1/auth/refresh` (single-flight) & `POST /api/v1/auth/logout` | Support cookie-backed refresh + CSRF validation |
| Password reset flow | **Fully connected** | `POST /api/v1/auth/password/forgot` & `.../reset` | None beyond server-side rate limiting |
| Fetch profile (`GET /me`) | **Fully connected** | `GET /api/v1/auth/me` with 60s TTL cache, dedup, `AbortSignal` | Confirm production OpenAPI response matches `{id, email, role/account_type, full_name}` |
| Change password | **Partially implemented** | Calls `POST /api/v1/auth/password/change` | Confirm endpoint exists in production OpenAPI (listed as "not yet" in `docs/BACKEND_REQUIREMENTS.md`) |
| Logout all devices | **Partially implemented** | Calls `POST /api/v1/auth/logout-all` | Confirm endpoint exists in production OpenAPI (listed as "not yet" in `docs/BACKEND_REQUIREMENTS.md`) |
| Profile editing & account deletion | **Placeholder / TODO** | `AccountScreen` shows unavailable toast for Edit Profile; no delete-account flow | Add `PATCH /api/v1/me` and `DELETE /api/v1/me` (required by app store rules when sign-up exists) |
| Saved addresses & signup coordinates | **Blocked by backend** | Collected in `SignupFlow` steps 1–2 locally, not persisted after registration | Add address CRUD endpoints and link signup coordinates |
| Google Sign-In | **Placeholder / TODO** | Buttons show "coming soon" toast (`WelcomeScreen`, `LoginScreen`) | Provide OAuth token-exchange endpoint or remove buttons |
| Order creation & tracking | **Using demo data** | Gated by `VITE_DEMO_DATA`; clean empty states when off | `POST /orders/`, `GET /orders/?status=`, `GET /orders/{id}/`, approve/cancel/dispute |
| Technician directory & availability | **Using demo data** | Static sample list in `sampleData.ts` | `GET /technicians/?category=&q=&lat=&lng=` & `GET /technicians/{id}/` |
| AI diagnosis & history | **Placeholder / TODO** | Simulated delay in `AiChatScreen` (`TODO` comment) | `POST /diagnoses/` (text, later photo/voice) & `GET /diagnoses/` |
| Technical reports | **Using demo data** | Simulated 1.6s load in `ReportScreen` | `POST /reports/` & `GET /reports/{id}/` |
| Technician messaging | **Using demo data** | Local state only in `TechChatScreen` & `MessagesScreen` | Conversations list, messages history, send endpoint, WebSocket or polling |
| Notifications | **Using demo data** | Static sample list in `MessagesScreen` (`NotificationsScreen`) | `GET /notifications/` (+ mark-read & push token if needed) |
| Warranty documents | **Using demo data** | Counter reconciled to `0` when `VITE_DEMO_DATA` is off | Warranty list/detail API tied to completed orders |
| Camera & microphone uploads | **Placeholder / TODO** | Honest unavailable feedback in `ChatComposer` | Upload endpoint + virus/type validation + signed URLs |

## 4. Security Risk Register

| Risk | Severity | Current Status | Remediation |
|---|---|---|---|
| JWT `access_token` & `refresh_token` stored in `localStorage` | **High** | **BLOCKED BY BACKEND** | Backend must issue `HttpOnly; Secure; SameSite` refresh cookie for web clients + CSRF protection; keep short-lived access token in React memory only |
| Ephemeral default API domain (`yalafix.147-45-79-108.sslip.io`) | **Medium** | **REQUIRES HUMAN APPROVAL** | Provision dedicated TLS domain (e.g., `api.yalafix.com`) and set `VITE_API_BASE_URL` per environment |
| CSP delivered via `<meta>` tag (cannot enforce `frame-ancestors`) | **Medium** | **REQUIRES DEPLOYMENT CONFIG** | Move CSP to HTTP response header at reverse proxy/CDN and add `frame-ancestors 'none'`, `HSTS`, `X-Content-Type-Options: nosniff`, `Referrer-Policy` |
| `style-src 'unsafe-inline'` in CSP | **Low** | Accepted for Leaflet/React inline styles | Tighten with nonces/hashes when hosting proxy supports dynamic header injection |
| Dependency vulnerabilities | **Low** | **VERIFIED CLEAN** | `bun audit` checked 165 packages: **0 vulnerabilities found** |
| Token refresh & session expiry | **Low** | **VERIFIED COMPLETE** | Single-flight refresh dedup; 401/403 refresh failure clears session and redirects protected routes to `/welcome` |
| Production HTTPS enforcement | **Low** | **VERIFIED COMPLETE** | `resolveApiBaseUrl()` enforces `https:` in production builds |
| Emergency `tel:` URI sanitization | **Low** | **VERIFIED COMPLETE** | `sanitizeDialNumber()` strips all characters except `[\d+*#]` |
| Error leakage | **Low** | **VERIFIED COMPLETE** | `authErrorText()` maps codes locally; raw server messages are never rendered |

## 5. Production Deployment Checklist (Prepared — Not Executed)

1. **Environment separation**: Maintain separate staging and production builds with explicit `VITE_API_BASE_URL` (HTTPS only, dedicated domain) and `VITE_DEMO_DATA=false` (unset) in production.
2. **Demo-data safeguard**: Confirm `VITE_DEMO_DATA` is NOT `'true'` in production CI/CD environment variables.
3. **Security headers at proxy/CDN**:
   - `Content-Security-Policy`: mirror `index.html` policy, update `connect-src` to production API origin, and append `frame-ancestors 'none';`.
   - `Strict-Transport-Security: max-age=31536000; includeSubDomains; preload`
   - `X-Content-Type-Options: nosniff`
   - `Referrer-Policy: strict-origin-when-cross-origin`
   - `Permissions-Policy: camera=(), microphone=(), geolocation=(self)` (expand when media uploads ship)
4. **Authentication cookie prerequisites**: Do not flip web client to cookie auth until backend exposes `Set-Cookie: ...; HttpOnly; Secure; SameSite=...`, strict CORS (`Access-Control-Allow-Origin` pinned to exact web origin with `Access-Control-Allow-Credentials: true`), and CSRF defense on state-changing routes.
5. **Reproducible build & CI**: Run `.github/workflows/web-ci.yml` (`bun install --frozen-lockfile`, `bun run lint`, `bun test`, `bun run build`, dev-runtime grep check). Verify no secrets are prefixed with `VITE_`.
6. **Observability & error monitoring**: Wire an approved client error tracker (e.g., Sentry) into `ErrorBoundary.componentDidCatch` with PII scrubbing enabled. Never log tokens or passwords.
7. **Backup & rollback**: Tag immutable release builds (`dist/` artifact + checksum); retain at least 3 prior static bundles on CDN/storage for instant rollback.
8. **SPA fallback**: Configure server/CDN to serve `index.html` for unknown client routes (`/login`, `/signup`, `/assistant`, `/technicians`, etc.) with `Cache-Control: no-cache` on `index.html` and immutable long-term caching on hashed `dist/assets/*`.
9. **Legacy cleanup (requires explicit approval)**: Review duplicate root `assets/`, `android/build/`, and Flutter CI files once web app lives independently.
