# YalaFix — Phase 4 Target Full-Stack Architecture

> **Workspace Reality Disclosure (Audited):**
> This workspace (`/app/applet`) contains **only** the React/Vite/TypeScript web frontend (and preserved legacy Flutter/Android files). **No Django / Python backend source code (`manage.py`, apps, models, serializers, migrations, OpenAPI schema) is present in this workspace**, and the container's `python3` (`3.11.2`) has no `pip`, `django`, or `djangorestframework` installed.
> All Django backend designs below are target specifications awaiting the Django repository. No backend code or endpoints are claimed to be implemented or tested here beyond what the frontend already calls against the external API host (`https://yalafix.147-45-79-108.sslip.io`).

---

## 1. Current Audit Summary

| Layer | Status | Evidence |
|---|---|---|
| React + TypeScript + Vite + Tailwind web app | **Present & Verified** | `src/`, `eslint.config.js`, `npm run lint`, `bun test` (25/25 pass), Playwright E2E (5/5 pass, mocked API), `npm run build` |
| Django / DRF Backend source code | **Not Present in Workspace** | No `manage.py`, `requirements*.txt`, `pyproject.toml`, apps, models, serializers, views, URLs, or migrations |
| Live Auth Endpoints (external host, per `docs/BACKEND_REQUIREMENTS.md`) | **Partially Wired** | `login`, `refresh`, `logout`, `register/customer`, `email/verification/*`, `password/forgot`, `password/reset`, `GET /me` called by `src/core/authApi.ts` |
| Extended Auth (`password/change`, `logout-all`, `DELETE /me`) | **Frontend ready (change/logout-all) / Unconfirmed on backend** | Marked "not yet" in `docs/BACKEND_REQUIREMENTS.md` |
| Core Product Modules (profile edit, addresses, orders, technicians, AI diagnosis, reports, messaging, notifications, warranties, media uploads) | **Missing on Backend / Demo or Placeholder on Frontend** | Gated by `VITE_DEMO_DATA` or honest unavailable states |
| Flutter / Dart mobile app | **Preserved (Untouched)** | Android/assets/docs/CI files preserved as-is |

---

## 2. Target System Architecture

```text
  ┌────────────────────────┐    ┌────────────────────────┐
  │   React Web Client     │    │  Flutter Mobile Client │
  │ (Vite / TS / Tailwind) │    │  (Existing JSON JWT)   │
  └───────────┬────────────┘    └───────────┬────────────┘
              │ X-Client-Type: web          │ JSON body refresh_token
              │ HttpOnly Refresh Cookie     │ (legacy-compatible)
              │ + Bearer Access (memory)    │ + Bearer Access
              │ + CSRF protection           │
              └──────────────┬──────────────┘
                             ▼
              ┌─────────────────────────────┐
              │   Reverse Proxy / CDN (TLS) │
              │ HSTS, CSP, frame-ancestors, │
              │ rate limit edge, SPA host   │
              └──────────────┬──────────────┘
                             ▼
              ┌─────────────────────────────┐
              │  Django + DRF API (/api/v1) │
              │  OpenAPI (drf-spectacular)  │
              └─┬──────┬───────┬──────┬─────┘
                │      │       │      │
       ┌────────┘      │       │      └─────────┐
       ▼               ▼       ▼                ▼
┌──────────────┐ ┌──────────┐ ┌──────────┐ ┌──────────────┐
│  PostgreSQL  │ │  Redis   │ │  Celery  │ │ Object Store │
│ (+ PostGIS   │ │ Cache,   │ │ Async AI │ │ (S3 / GCS)   │
│  optional)   │ │ Channels │ │ Emails,  │ │ Private media│
│              │ │ Throttles│ │ Push     │ │ Signed URLs  │
└──────────────┘ └──────────┘ └──────────┘ └──────────────┘
```

### Responsibilities by Layer

1. **Django / DRF Backend** (authoritative source of truth):
   - Enforces authentication, RBAC (`CUSTOMER`, `TECHNICIAN`, `ADMIN`), object-level ownership permissions, password/OTP policy, throttling/lockouts, and transactional order state transitions.
   - Emits consistent JSON envelopes: `{"success": bool, "data": ..., "error": {"code", "message", "details"}, "meta": ...}`.
   - Publishes versioned OpenAPI 3 schema via `drf-spectacular`.
2. **React Frontend**:
   - Strictly presentation + typed API client layer; zero hardcoded business authorization decisions or fake success states.
   - Enforces strict TypeScript, ESLint (`react-hooks` + `jsx-a11y`), 311 AR/EN localization keys, CLDR plurals, RTL/LTR parity, and route-level code splitting.
3. **Database (PostgreSQL)**:
   - Strong foreign keys, unique/check constraints, composite indexes for geospatial/status queries, UUID primary keys on externally exposed resources, `select_for_update()` inside `transaction.atomic()` for order assignment and refresh-token rotation.
4. **Authentication**:
   - Short-lived JWT access tokens (e.g., 10–15 min).
   - Rotating opaque/hashed refresh tokens stored in a `UserSession` table (enables reuse detection, single-device logout, and `logout-all`).
   - Dual-mode transport preserving 100% Flutter compatibility (JSON body tokens for mobile; `HttpOnly; Secure; SameSite` refresh cookie + CSRF + in-memory access token for web).
5. **External AI Services (Diagnosis & Technical Reports)**:
   - Invoked exclusively server-side through an isolated adapter (timeouts, cost limits, prompt-injection safeguards, schema validation of `severity: simple|complex|danger`, `heading`, `steps[]`, `note`).
   - Client never holds AI API keys.
6. **Maps & Geolocation**:
   - Coordinates stored on `Address` and `TechnicianProfile`; precise customer coordinates **hidden** from technicians until an order is accepted (matches privacy copy already shown in `SignupFlow`).
   - Frontend continues lazy-loading Leaflet strictly on Signup Step 1 / address edit flows.
7. **Notifications**:
   - Persistent `Notification` table for in-app feed + unread counts; Celery workers dispatch email (OTP, reset, receipts) and optional push (FCM/APNs) asynchronously.
8. **Media Storage**:
   - Direct upload validation (MIME sniffing via magic bytes, strict allow-list, size caps, EXIF stripping for images, random UUID keys) to a **private** object-storage bucket; serve strictly via short-lived signed URLs after object-level authorization check.

---

## 3. Recommended Django App Decomposition & Vertical Slice Roadmap

| Slice | Django App | Core Models | Depends On | Frontend Integration Target |
|---|---|---|---|---|
| **1 (Active Contract)** | `accounts` | `User` (custom, UUID, email login, `role`), `UserSession` (hashed refresh token, family/reuse detection), `VerificationCode` (hashed OTP, TTL, attempts) | — | `authApi.ts`, `AuthContext.tsx`, `LoginScreen`, `SignupFlow`, `VerifyEmailScreen`, `ForgotFlow`, `ChangePasswordScreen`, `AccountScreen` |
| **2** | `customers` | `CustomerProfile`, `SavedAddress` (label, governorate, city, area, extra, lat, lng, `is_default`) | `accounts` | `SignupFlow` Steps 1–2 persistence, `AccountScreen` profile edit & saved address |
| **3** | `catalog` | `ServiceCategory` (`ac`, `plumbing`, `electrical`, `electronics`), `ServiceItem` | — | `TechniciansScreen` filter tabs |
| **4** | `technicians` | `TechnicianProfile`, `TechnicianService`, `TechnicianAvailability`, `TechnicianReview` | `accounts`, `catalog` | `TechniciansScreen`, `TechnicianProfileScreen` |
| **5** | `media_uploads` | `MediaAttachment` (owner, purpose, storage_key, mime, size, scan_status) | `accounts` | `ChatComposer` photo/voice uploads |
| **6** | `diagnoses` | `DiagnosisSession`, `DiagnosisMessage`, `DiagnosisResult`, `TechnicalReport` | `accounts`, `media_uploads` | `AiChatScreen`, `ReportScreen` |
| **7** | `orders` | `Order` (human order number, status FSM, technician, report, address snapshot, price snapshot), `OrderStatusEvent`, `Warranty` | `customers`, `technicians`, `diagnoses` | `OrdersScreen`, `HomeScreen` counters, `TechnicianProfileScreen` booking, `AccountScreen` warranties |
| **8** | `messaging` | `Conversation`, `Message` (unique per order/pair, WebSocket via Django Channels + REST polling fallback) | `orders`, `media_uploads` | `MessagesScreen`, `TechChatScreen` |
| **9** | `notifications` | `Notification` (recipient, type, payload JSON, `read_at`), `DeviceToken` | `accounts` | `MessagesScreen` (`NotificationsScreen`), `HomeScreen` bell badge |

### Execution Gate Rule
No slice moves to implementation until the preceding slice has:
1. A documented request/response contract + error codes + authorization matrix.
2. Passing Django unit/API tests (including negative auth/RBAC/concurrency tests) and migrations verified clean.
3. Wired React TypeScript types, API client methods, loading/empty/error states, and passing `npm run lint`, `bun test`, `npm run build`, and Playwright E2E checks.
