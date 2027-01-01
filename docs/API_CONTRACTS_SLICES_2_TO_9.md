# YalaFix — Proposed API Contracts (Slices 2–9)

> **Status: PROPOSED DESIGN CONTRACTS — NOT YET IMPLEMENTED.**
> These contracts align the React web client (`web-client/`), the existing Flutter mobile app, and the separately developed Django/DRF backend. They build on `docs/PLATFORM_ARCHITECTURE.md`, `docs/AUTH_API_CONTRACT_V1.md`, and `docs/BACKEND_REQUIREMENTS.md`. Final endpoint paths and fields must be confirmed in the Django team's OpenAPI schema before wiring any frontend call.

## Shared Conventions
- Base path: `/api/v1/`
- Auth header: `Authorization: Bearer <access_token>` (`CUSTOMER` role enforced on customer routes)
- Response envelope:
  - Success: `{ "success": true, "data": ..., "meta": { "page"?, "next"?, "count"? } }`
  - Error: `{ "success": false, "error": { "code", "message", "details" }, "meta": {} }`
- Pagination: `?page=1&page_size=20` with `meta: { "count", "page", "page_size", "next" }`.
- Primary keys: UUID strings on externally visible resources.
- Timestamps: ISO-8601 UTC (`2026-12-31T12:00:00Z`).

---

## Slice 2 — Customer Profiles & Saved Addresses (`customers`)

| Method & Path | Auth | Purpose |
|---|---|---|
| `GET /api/v1/customers/me/profile` | Customer | Fetch editable profile + default address summary |
| `PATCH /api/v1/customers/me/profile` | Customer | Update `full_name` (2–150 chars), `preferred_locale` (`ar` \| `en`) |
| `GET /api/v1/customers/me/addresses` | Customer | List saved addresses belonging strictly to `request.user` |
| `POST /api/v1/customers/me/addresses` | Customer | Create address (`label`, `governorate`, `city`, `area`, `extra`, `latitude`, `longitude`, `is_default`) |
| `PATCH /api/v1/customers/me/addresses/{id}` | Owner | Update own address (404/403 for other users) |
| `DELETE /api/v1/customers/me/addresses/{id}` | Owner | Delete own address |

**Privacy rule:** Exact `latitude`/`longitude` are never exposed to unaccepted technicians — only approximate area/distance until an order is accepted.

---

## Slice 3 — Service Catalog (`catalog`)

| Method & Path | Auth | Purpose |
|---|---|---|
| `GET /api/v1/categories` | Public / Customer | List active categories (`ac`, `plumbing`, `electrical`, `electronics`) with localized `name_ar` / `name_en` and icon key |

---

## Slice 4 — Technicians & Availability (`technicians`)

| Method & Path | Auth | Purpose |
|---|---|---|
| `GET /api/v1/technicians?category=&q=&lat=&lng=&available_only=` | Customer | Paginated directory of verified technicians ordered by availability/distance/rating |
| `GET /api/v1/technicians/{id}` | Customer | Full public technician profile (`bio`, `years`, `rating`, `reviews_count`, `eta_minutes`, `available_now`, `tags[]`, `services[]`, `reviews[]`) |

Matches `Technician`, `ServiceItem`, and `ReviewItem` in `web-client/src/data/models.ts`:
- `services[]`: `{ "id", "title", "price_sar", "note" }`
- `reviews[]`: `{ "id", "author", "rating", "text", "created_at" }`
- Never return technician phone/private identity documents in public list responses.

---

## Slice 5 — Secure Media Uploads (`media_uploads`)

| Method & Path | Auth | Purpose |
|---|---|---|
| `POST /api/v1/media/uploads` | Customer | Request upload or multipart upload (`purpose`: `diagnosis_photo` \| `diagnosis_voice` \| `chat_image`) |
| `GET /api/v1/media/{id}` | Authorized owner/order participant | Return short-lived signed download URL after object-level authorization |

**Security rules:**
- Validate MIME type by file magic bytes (strict allow-list: `image/jpeg`, `image/png`, `image/webp`, `audio/webm`, `audio/mp4`, `audio/mpeg`).
- Enforce size limits (e.g., images ≤ 8 MB, voice ≤ 10 MB / 120s).
- Strip image EXIF metadata (especially GPS) before persisting.
- Store under random UUID keys in a **private** bucket (no public read).

---

## Slice 6 — AI-Assisted Diagnosis & Technical Reports (`diagnoses`)

| Method & Path | Auth | Purpose |
|---|---|---|
| `POST /api/v1/diagnoses` | Customer | Create session & analyze fault (`text`, optional `media_ids[]`) |
| `POST /api/v1/diagnoses/{id}/messages` | Owner | Continue multi-turn diagnosis conversation |
| `GET /api/v1/diagnoses` | Owner | Grouped diagnosis history (`title`, `created_at`, `severity`) |
| `GET /api/v1/diagnoses/{id}` | Owner | Full session messages & structured result |
| `POST /api/v1/diagnoses/{id}/report` | Owner | Generate structured `TechnicalReport` from diagnosis |
| `GET /api/v1/reports/{id}` | Owner or assigned technician | Fetch report details (`severity`: `simple` \| `complex` \| `danger`, `heading`, `steps[]`, `safety_note`, `recommended_category`) |

**Safety rules:**
- All AI provider API keys remain strictly on the Django server.
- Validate structured AI output schema server-side before saving/returning.
- `danger` severity always includes emergency precaution guidance (UI displays localized civil defense button using `VITE_EMERGENCY_NUMBER`).

---

## Slice 7 — Orders, Assignment & Warranties (`orders`)

| Method & Path | Auth | Purpose |
|---|---|---|
| `POST /api/v1/orders` | Customer | Create order (`technician_id`, `service_id`, `address_id`, optional `report_id`, `notes`); returns human `order_number` inside `transaction.atomic()` with server-side price snapshot |
| `GET /api/v1/orders?status=&q=` | Owner | List customer's orders (`OrderSummary`: `id`, `order_number`, `device`, `status`, `created_at`, `technician_name`) |
| `GET /api/v1/orders/{id}` | Owner / assigned tech | Full order details, status timeline events, price breakdown |
| `POST /api/v1/orders/{id}/approve` | Owner | Customer approves quoted work (`awaiting_approval` → `in_progress`) |
| `POST /api/v1/orders/{id}/cancel` | Owner | Cancel allowed before completion with reason |
| `POST /api/v1/orders/{id}/dispute` | Owner | Open dispute (`reason`, optional `media_ids[]`) |
| `GET /api/v1/warranties` | Owner | List active/expired warranties linked to completed orders |

**Status FSM (enforced server-side with `select_for_update()`):**
`diagnosing` → `awaiting_approval` → `in_progress` → `done` (plus guarded transitions to `cancelled` or `dispute`). Reject invalid transitions with `409 INVALID_STATUS_TRANSITION`.

---

## Slice 8 — Customer–Technician Messaging (`messaging`)

| Method & Path | Auth | Purpose |
|---|---|---|
| `GET /api/v1/conversations` | Participant | List conversations (`id`, `order_id`, `technician`, `last_message`, `last_message_at`, `unread_count`) |
| `GET /api/v1/conversations/{id}/messages?before=` | Participant | Paginated message history |
| `POST /api/v1/conversations/{id}/messages` | Participant | Send sanitized text message (optional `media_id`, optional `report_id`) |
| `POST /api/v1/conversations/{id}/read` | Participant | Mark conversation messages as read |
| `WS /ws/conversations/{id}/` | Token-auth participant | Optional real-time delivery (REST polling remains supported fallback) |

**Authorization:** Verify user is the order's customer or assigned technician on every REST call and WebSocket handshake.

---

## Slice 9 — Notifications (`notifications`)

| Method & Path | Auth | Purpose |
|---|---|---|
| `GET /api/v1/notifications?unread_only=` | Owner | Paginated notification feed + `meta.unread_count` |
| `POST /api/v1/notifications/{id}/read` | Owner | Mark single notification read |
| `POST /api/v1/notifications/read-all` | Owner | Mark all own notifications read |
| `POST /api/v1/devices` | Owner | Register push token (optional, if FCM/APNs is enabled) |

---

## Readiness Checklist Before Wiring Each Slice in `web-client/`
1. Django endpoint documented in OpenAPI with finalized error codes.
2. Backend migrations + unit/API tests (including 401/403 object-level authorization checks) passing.
3. Add typed client module under `web-client/src/core/` and remove the corresponding `VITE_DEMO_DATA` fallback only after real integration tests pass.
