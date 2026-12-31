# YalaFix Web — Security, Performance & Maintenance Guide

This document records the production hardening completed in the React web application, along with items that intentionally require backend coordination, external build tools, or explicit approval before execution.

## 1. Content Security Policy (CSP)

`index.html` ships a baseline `<meta http-equiv="Content-Security-Policy">` tag restricting:
- `default-src 'self'`
- `script-src 'self'`
- `style-src 'self' 'unsafe-inline'` (required for dynamic component styling and Leaflet markers)
- `font-src 'self' data:`
- `img-src 'self' data: blob: https://*.basemaps.cartocdn.com`
- `connect-src 'self' https://yalafix.147-45-79-108.sslip.io https://*.basemaps.cartocdn.com`
- `base-uri 'self'`, `form-action 'self'`, `object-src 'none'`

**Production Action Required (Reverse Proxy / CDN):**
1. Move this CSP to an HTTP response header (`Content-Security-Policy`) at the hosting layer (Nginx, Cloudflare, Cloud Run, etc.).
2. Add `frame-ancestors 'none';` (or the approved parent origin if embedded), which browsers ignore inside `<meta>` tags.
3. Add `Strict-Transport-Security: max-age=31536000; includeSubDomains; preload`, `X-Content-Type-Options: nosniff`, and `Referrer-Policy: strict-origin-when-cross-origin`.
4. Update `connect-src` when switching away from the default `sslip.io` API origin.

## 2. Authentication Token Storage Migration

**Current State (honest disclosure):**
`src/core/authApi.ts` stores `accessToken` and `refreshToken` in `localStorage` because the current YalaFix backend API returns tokens in JSON bodies for native mobile clients and does not yet issue `HttpOnly` refresh cookies for web clients.

**Mitigations already implemented:**
- `resolveApiBaseUrl()` enforces `https:` in production builds and rejects invalid URLs.
- Refresh-token rotation is single-flight deduplicated to avoid race-condition token invalidation.
- `fetchProfile()` caches responses for 60 seconds, deduplicates concurrent calls, supports `AbortSignal`, and invalidates immediately on login, logout, logout-all, and session clearance.
- `authErrorText()` maps error codes locally without surfacing raw backend stack traces or internal messages.
- `AttemptLimiter` protects auth submission flows against rapid retries with exponential backoff.

**Recommended Backend Migration Path:**
1. Add web auth endpoints (or `X-Client-Type: web` negotiation) that set the refresh token in an `HttpOnly; Secure; SameSite=Strict` (or `SameSite=Lax` for cross-subdomain) cookie.
2. Return short-lived access tokens only in JSON and keep them solely in memory inside `AuthContext` (never written to `localStorage` or `sessionStorage`).
3. Enforce CSRF protection (double-submit token or strict `Origin` validation) on `/refresh` and `/logout`.
4. Replace `SessionStore`'s `localStorage` backing with an in-memory store once the backend supports cookie refresh.

## 3. Production API Origin

The fallback `VITE_API_BASE_URL` currently points to `https://yalafix.147-45-79-108.sslip.io`. Before commercial launch:
- Provision a dedicated domain with managed TLS (e.g., `api.yalafix.com`) and configure `VITE_API_BASE_URL` at build time.
- Update the CSP `connect-src` directive to match the dedicated API domain.

## 4. Font & Asset Optimization Status

- **Completed:** All 7 raster PNG images in `public/assets/images/` were converted to WebP (`-strip -quality 86`), reducing total image payload from `956.8 KB` to `245.7 KB` (`-74.3%`). Components render `<picture>` with WebP primary and PNG fallback. `favicon-32.png` and `favicon-48.png` were generated and wired in `index.html`.
- **Completed:** Almarai `Regular` and `Bold` TTF fonts are preloaded via `<link rel="preload" as="font" crossorigin>`.
- **Pending external tooling:** `woff2_compress`, `fontTools`, and `brotli` are not installed in this container. On a workstation or CI runner with `woff2_compress` or `pyftsubset`, convert `Almarai-Regular.ttf`, `Almarai-Bold.ttf`, and `Almarai-ExtraBold.ttf` to `.woff2`, update `@font-face` in `src/index.css` to list `format('woff2')` before `format('truetype')`, and update the preload links to `type="font/woff2"`.

## 5. Automated Checks & Tooling Boundaries

- **Executed locally in this environment:**
  - `bun test` (unit + AuthApi + i18n parity + RTL/LTR SSR integration tests)
  - `npm run lint` (`tsc --noEmit` with `noUnusedLocals` and `noUnusedParameters`)
  - `npm run build` (`vite build` production bundle verification)
- **Configured for CI (`.github/workflows/web-ci.yml`, `lighthouserc.json`):**
  - Automated typecheck, tests, build, and dev-runtime guard on PRs/pushes touching web files.
  - Lighthouse CI budgets (LCP ≤ 2.5s, CLS ≤ 0.1, TBT ≤ 200ms, initial JS ≤ 280 kB, Accessibility ≥ 0.90, Best Practices ≥ 0.90).
- **Not installed/executed inside this container:**
  - ESLint (`eslint-plugin-react-hooks`, `eslint-plugin-jsx-a11y`), Playwright browser E2E suite, and live Lighthouse CLI run. Install and wire these in CI if full browser automation and lint-rule gating are required.

## 6. Features Requiring Backend Endpoints

The UI strictly avoids fabricating backend integrations. The following remain gated or clearly indicated until real backend endpoints exist:
- AI fault diagnosis streaming / backend persistence (`AiChatScreen`)
- Live orders history, notifications, and technician messaging (`OrdersScreen`, `MessagesScreen`, `TechnicianProfileScreen`, `HomeScreen` counters) — controlled by `VITE_DEMO_DATA`
- Saved address editing and profile photo/edit-profile endpoints (`AccountScreen`)
- Camera / microphone capture permissions and upload APIs in `ChatComposer`

## 7. Legacy Cleanup Candidates (Do NOT Delete Without Approval)

Per project preservation rules, none of the original Flutter repository files were modified or deleted. After the web app moves to its own repository or once Flutter builds are retired, review these candidates:
- `assets/` (duplicate mirror of `public/assets/`)
- `android/build/` (local build artifact directory)
- `.github/workflows/ci.yml` and `.github/workflows/build-apk.yml` (Flutter/Android CI pipelines — left untouched alongside the new `.github/workflows/web-ci.yml`)
