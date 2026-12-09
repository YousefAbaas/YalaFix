# Backend requirements for the YalaFix customer app

Status: **proposal written from what the app already does**. Endpoint names are suggestions;
the backend team decides the final contract. Please add each endpoint to the OpenAPI document
so the app can be wired without guessing.

## What exists today
Only two endpoints are documented, and the app uses both:

- `POST /api/v1/auth/login/` returns `{access, refresh, user{id, email, role}}`. Errors: 401, 403 (`email_not_verified`), 423.
- `POST /api/v1/auth/token/refresh/` returns `{access}` only (the refresh token is not rotated).

Conventions to keep: JSON, `Authorization: Bearer <access>`, paths under `/api/v1/`, and errors as
`{"success": false, "error": {"code", "message", "details"}}` with a stable `code` (the app shows its own
translated text, so codes matter more than messages).

## Needed to ship (blocks a real release)

| # | Feature | Suggested endpoint | Where the app waits for it |
|---|---|---|---|
| 1 | Customer sign-up | `POST /auth/register/` with name (max 60), email, password, governorate, city, area, latitude, longitude | `permissions_screen.dart` (TODO: send signup data) |
| 2 | E-mail verification | `POST /auth/verify-email/`, `POST /auth/resend-verification/` | login already returns `email_not_verified` |
| 3 | Password reset | `POST /auth/password-reset/request/` (email), `.../verify/` (6-digit code), `.../confirm/` (new password) | `forgot_flow.dart` |
| 4 | Current user | `GET /me/` (id, email, name, role) | account tab shows the saved e-mail only |
| 5 | Account deletion | `DELETE /me/` | App Store and Google Play expect an in-app way to delete an account when sign-up exists; check the current store rules |

Rules the backend must enforce itself (the app only guards the UX): password at least 8 characters with letters and digits, not a common password, not the e-mail name; rate limit and lockout for login and for the 6-digit code.

## Needed for the main flow

| # | Feature | Suggested endpoint | Data the screens use |
|---|---|---|---|
| 6 | AI diagnosis | `POST /diagnoses/` with the user's text (photo and voice later) | `severity` (simple, complex, danger), `heading`, `steps[]`, `note` (`ai_chat_screen.dart`) |
| 7 | Diagnosis history | `GET /diagnoses/` grouped by day | history drawer: title, time |
| 8 | Technical report | `POST /reports/` from a diagnosis | `report_screen.dart` |
| 9 | Technicians | `GET /technicians/?category=&q=&lat=&lng=` and `GET /technicians/{id}/` | id, name, specialty, bio, category (ac, plumbing, electrical, electronics), rating, distance km, reviews count, years, ETA minutes, available now, tags, services (title, price in SAR), reviews (author, rating, text) |
| 10 | Orders | `POST /orders/` (technician, report, service) returns the order number; `GET /orders/?status=`; `GET /orders/{id}/` | `technician_profile_screen.dart` and the "My requests" tab |
| 11 | Order actions | approve and cancel an order, open a dispute | statuses used by the UI: in progress, done, awaiting approval, cancelled, diagnosing, dispute |
| 12 | Chat with a technician | list conversations, list messages, send message, real-time channel (WebSocket) or polling | `messages_screen.dart`, `tech_chat_screen.dart`; each conversation has `last`, `time`, `unread` |
| 13 | Notifications | `GET /notifications/` | `messages_screen.dart` |

## Decisions needed
- **Google sign-in:** the buttons only show "coming soon" and never open the app. Either provide a token-exchange endpoint or drop the buttons.
- **Push notifications:** not in the app today (no Firebase). If wanted, add a device-token endpoint and tell us which service.
- **Pagination:** use one style everywhere (for example `?page=` and `next` links).
- **Error codes:** please publish the list (for example `invalid_credentials`, `account_locked`, `code_expired`) so every one gets a translated message.
- **Production address:** a stable HTTPS domain for `API_BASE_URL` (the current host is a temporary `sslip.io` name).

## Why this order
Items 1 to 5 let a new user create and manage an account, which is the minimum for a store release.
Items 6 to 13 are the product itself and replace the mock data in `lib/data/sample_data.dart`.
