# YalaFix — Auth & Customer Session API Contract (v1)

**Slice 1 (`accounts` app)** — Locks the exact contract between the React web app, existing Flutter mobile app, and the Django/DRF backend.

> **Status:** Contract locked from `src/core/authApi.ts` and `docs/BACKEND_REQUIREMENTS.md`. Not yet executed against Django source in this workspace because the Django repository is not present here.

---

## 1. Envelope & Conventions

- Base path: `/api/v1/auth/`
- Transport: **HTTPS only** in staging/production.
- Content-Type: `application/json` (UTF-8).
- Success envelope:
  ```json
  { "success": true, "data": { }, "meta": {} }
  ```
- Error envelope:
  ```json
  {
    "success": false,
    "error": {
      "code": "INVALID_CREDENTIALS",
      "message": "Human-readable fallback (never rendered directly by client).",
      "details": {}
    },
    "meta": {}
  }
  ```

### Stable Error Codes (Must Not Rename)

| HTTP | `error.code` | Client Handling (`authErrorText.ts`) |
|---|---|---|
| 400 | `VALIDATION_ERROR` | `errValidation` + field-level `details` |
| 400 | `TOKEN_INVALID` | `errCodeInvalid` (OTP invalid/expired/used) |
| 401 | `INVALID_CREDENTIALS` | `errLoginInvalid` (or `errCurrentPassword` on password change) |
| 401 | `NOT_AUTHENTICATED` | Trigger refresh or redirect to `/welcome` |
| 401 | `REFRESH_TOKEN_REUSED` | Revoke whole token family, clear session, redirect to `/welcome` |
| 403 | `EMAIL_NOT_VERIFIED` | Prompt `verifyNow` action → `/verify-email` |
| 403 | `FORBIDDEN` | `errCustomerOnly` (rejects `TECHNICIAN` / `ADMIN` on customer app) |
| 409 | `EMAIL_ALREADY_REGISTERED` | `errEmailTaken` (field error on email) |
| 423 | `ACCOUNT_SUSPENDED` | `errAccountLocked` |
| 429 | `RATE_LIMITED` | `errRateLimited` (respect `Retry-After` header) |

---

## 2. Dual-Client Token Strategy (Web + Flutter Compatibility)

| Concern | Flutter Mobile Client (Existing) | React Web Client (Target) |
|---|---|---|
| Client signal | Default / `X-Client-Type: mobile` | Header `X-Client-Type: web` |
| `access_token` | Returned in JSON (`data.access_token`, TTL 15 min) | Returned in JSON (`data.access_token`, TTL 10–15 min); held **only in React memory** |
| `refresh_token` | Returned in JSON (`data.refresh_token`, TTL 30 days) and sent in JSON body on `/refresh` & `/logout` | **NOT returned in JSON.** Set via `Set-Cookie: yalafix_rt=<token>; Path=/api/v1/auth/; HttpOnly; Secure; SameSite=Lax` (use `SameSite=None; Partitioned` only if web and API are cross-site) |
| CSRF defense | N/A (no cookies) | On cookie-authenticated `POST` (`/refresh`, `/logout`, `/logout-all`): verify `Origin` matches allowed web origin allow-list **and** require custom header `X-Requested-With: YalaFix-Web` (or double-submit CSRF cookie + header) |
| CORS | N/A | Pin exact allowed origins (`https://app.yalafix.com`, staging URL). Never `*` with `Allow-Credentials: true` |

---

## 3. Endpoints

### 3.1 `POST /api/v1/auth/register/customer`
- **Auth:** Public (throttled per IP + email).
- **Request:** `{ "full_name": "string (2..150)", "email": "string", "password": "string (10..128)" }`
- **Server rules:** Normalize email (`strip().lower()`); enforce password policy (Unicode letters + digits, not common, not containing email local-part); hash with Argon2/PBKDF2; always assign `role="CUSTOMER"` (ignore any client-supplied role); create unverified user + hashed 6-digit OTP inside `transaction.atomic()`; queue verification email on `transaction.on_commit()`.
- **Response (`201 Created`):** `{ "success": true, "data": { "user": { "id", "email", "account_type": "CUSTOMER", "full_name" } } }`
- **Errors:** `400 VALIDATION_ERROR`, `409 EMAIL_ALREADY_REGISTERED`, `429 RATE_LIMITED`.

### 3.2 `POST /api/v1/auth/email/verification/request`
- **Auth:** Public (strict cooldown 30s + IP/email throttle).
- **Request:** `{ "email": "string" }`
- **Response (`200 OK`):** Always return generic `{ "success": true, "data": {} }` to prevent account enumeration.

### 3.3 `POST /api/v1/auth/email/verification/confirm`
- **Auth:** Public (max 5 failed attempts per OTP before invalidation).
- **Request:** `{ "email": "string", "code": "6 digits" }`
- **Response (`200 OK`):** `{ "success": true, "data": { "verified": true } }`
- **Errors:** `400 TOKEN_INVALID`, `429 RATE_LIMITED`.

### 3.4 `POST /api/v1/auth/login`
- **Auth:** Public (exponential lockout after repeated failures per email + IP).
- **Request:** `{ "email": "string", "password": "string" }`
- **Checks:** Verify password in constant time → check account not suspended (`423`) → check `email_verified` (`403 EMAIL_NOT_VERIFIED`) → check `role == "CUSTOMER"` (`403 FORBIDDEN`) → create `UserSession` row with hashed refresh token & `token_family` UUID.
- **Response (`200 OK`):**
  - Mobile: `{ "success": true, "data": { "access_token", "refresh_token", "user": { "id", "email", "account_type", "full_name" } } }`
  - Web (`X-Client-Type: web`): `{ "success": true, "data": { "access_token", "user": { "id", "email", "account_type", "full_name" } } }` + `Set-Cookie` for refresh token.

### 3.5 `POST /api/v1/auth/refresh`
- **Auth:** Refresh token (JSON body `refresh_token` for mobile; `HttpOnly` cookie + CSRF checks for web).
- **Concurrency & Rotation:** Wrap in `transaction.atomic()` with `select_for_update()` on `UserSession`.
  - If valid & unrevoked: mark old token `replaced_at`, issue new refresh token in the same `token_family`, issue fresh `access_token`.
  - If already rotated/used outside a brief grace window (e.g., 5s for dual-tab retries): **revoke entire `token_family`** and return `401 REFRESH_TOKEN_REUSED`.
- **Response (`200 OK`):** Fresh `access_token` (+ rotated `refresh_token` in JSON for mobile OR rotated cookie for web).

### 3.6 `POST /api/v1/auth/logout`
- **Auth:** Refresh token (mobile body or web cookie + CSRF).
- **Action:** Revoke the `UserSession` row (`revoked_at = now`); for web, clear refresh cookie (`Max-Age=0`). Always return `200 OK` idempotently.

### 3.7 `POST /api/v1/auth/logout-all` *(confirm/implement on Django)*
- **Auth:** `Authorization: Bearer <access>` (web also verifies CSRF header/Origin if clearing cookie).
- **Action:** Revoke all active `UserSession` rows for `request.user` in one atomic update; clear web refresh cookie.
- **Response (`200 OK`):** `{ "success": true, "data": {} }`.

### 3.8 `GET /api/v1/auth/me`
- **Auth:** `Authorization: Bearer <access>` (`CUSTOMER` only).
- **Response (`200 OK`):** `{ "success": true, "data": { "id", "email", "account_type": "CUSTOMER", "full_name" } }`.

### 3.9 `POST /api/v1/auth/password/change` *(confirm/implement on Django)*
- **Auth:** `Authorization: Bearer <access>` (`CUSTOMER` only).
- **Request:** `{ "current_password": "string", "new_password": "string (10..128)" }`
- **Action:** Verify `current_password` (`401 INVALID_CREDENTIALS` on mismatch); validate new password policy; update password hash; optionally revoke all *other* `UserSession` rows.
- **Response (`200 OK`):** `{ "success": true, "data": {} }`.

### 3.10 `POST /api/v1/auth/password/forgot`
- **Auth:** Public (throttled; generic `200 OK` regardless of whether email exists).
- **Request:** `{ "email": "string" }`

### 3.11 `POST /api/v1/auth/password/reset`
- **Auth:** Public (strict attempt limit).
- **Request:** `{ "email": "string", "code": "6 digits", "new_password": "string (10..128)" }`
- **Action:** Verify hashed reset OTP (`400 TOKEN_INVALID`); enforce password policy; atomically update password, mark OTP used, and **revoke all active `UserSession` rows** for that user.
- **Response (`200 OK`):** `{ "success": true, "data": {} }`.

### 3.12 `DELETE /api/v1/auth/me` *(required for commercial/store compliance)*
- **Auth:** `Authorization: Bearer <access>` + password re-confirmation `{ "password": "string" }`.
- **Action:** Atomically anonymize/delete personal data per retention policy (preserving financial/audit order records pseudonymized), revoke all sessions, clear web cookie.

---

## 4. Required Django & Integration Test Matrix (Before Slice 2)

1. Registration rejects duplicate email (`409`), weak password (`400`), ignores client `role="ADMIN"`.
2. Verification code hashes in DB (never plaintext), expires, rejects after 5 wrong guesses (`429`/`400`), blocks enumeration.
3. Login rejects unverified (`403 EMAIL_NOT_VERIFIED`), technician/admin (`403 FORBIDDEN`), suspended (`423`), invalid password (`401`).
4. Mobile login returns JSON tokens; web login (`X-Client-Type: web`) sets `HttpOnly; Secure` cookie and omits `refresh_token` from JSON body.
5. Refresh rotates atomically under concurrent requests; replaying an old refresh token revokes the entire `token_family` (`401 REFRESH_TOKEN_REUSED`).
6. Web `/refresh` and `/logout` reject missing/disallowed `Origin` or missing `X-Requested-With` header.
7. `logout-all` and `password/reset` immediately invalidate all prior refresh sessions.
8. End-to-end Playwright run against real local Django staging server (not mocked routes) passes register → verify → login → refresh → change password → logout-all → forgot/reset.
