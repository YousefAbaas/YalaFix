<div align="center">

<img src="assets/images/logo.png" alt="YalaFix logo" height="120">

# YalaFix

**An AI-assisted home-maintenance app: diagnose a fault, get a technical report, and book a verified technician.**

Flutter · Dart · Arabic + English (RTL/LTR, automatic) · Material 3

*Graduation project - Informatics Engineering*

</div>

---

## Overview

Fixing something at home usually means guessing what is wrong, phoning around, and hoping the price is fair.
YalaFix turns that into one guided flow:

1. **Describe the problem** in text (photo and voice input are designed, not yet wired) and the AI assistant classifies it as *simple*, *complex* or *dangerous*.
2. **Simple faults** get safe step-by-step self-repair instructions. **Complex or dangerous faults** get safety guidance and a recommendation to call a professional (with an emergency path for hazards such as electrical sparks or gas).
3. **Generate a technical report** from the diagnosis and send it, automatically attached, to the best-matching nearby technician.
4. **Chat with the technician**, confirm the order, and track it.

## Screens

> The images below are the **Figma UI designs** the app is built from.

| Authentication | AI assistant |
|---|---|
| ![Authentication](docs/screenshots/auth.png) | ![AI assistant](docs/screenshots/ai-assistant.png) |

**Technicians, booking and chat**

![Technicians](docs/screenshots/technicians.png)

## Features

| Area | What is implemented |
|---|---|
| Onboarding & auth | 3-page onboarding, login, sign-up with e-mail verification (6-digit code) and an interactive location map, permissions, password reset with a 6-digit code |
| AI assistant | Chat UI, typing indicator, history drawer, three diagnosis severities (simple / complex / danger) with matching actions |
| Report & booking | Technical report with skeleton loading, AI-suggested technicians sheet, success dialogs, technician list with filters and search, technician profile, order confirmation |
| Communication | Technician chat, conversations list, notifications |
| Session | Real customer login (JWT), saved session restored at launch, automatic token refresh (rotating refresh token), server-side sign-out; clear messages for every documented error (admin or technician account, unverified e-mail, suspended account, rate limit) |
| Requests & account | "My requests" list with search and status filters (mock data); Account tab with the signed-in e-mail, language and sign-out |
| Safety | On a dangerous diagnosis the civil-defence button opens the phone dialer with 113 (Syria fire brigade; change with `EMERGENCY_NUMBER`) |
| Navigation | Bottom navigation shell (home, requests, messages, account); system back returns to the first tab |
| UX polish | Staggered entrance animations, press feedback, RTL-aware page transitions, animated dialogs; all of it respects the OS *reduce motion* setting |

## Project status

This repository is the **customer client**: **sign-in is real**, everything else still uses **mock data**.

- Connected to the backend (all under `/api/v1/auth/`): login, token refresh, logout, customer registration, e-mail verification (request and confirm) and password reset (forgot and reset). Only verified customer accounts can sign in; technician and admin accounts are refused with a clear message.
- Done: all screens and navigation above, shared design tokens, reusable widgets, animations and a branded loading indicator.
- Not yet connected: `GET /auth/me`, change password or e-mail and session management (documented in the API, not used yet), the diagnosis service, orders, warranties, real-time chat and notifications. Integration points are marked with `// TODO`, and the mock data lives in `sample_data.dart` (shown only with `--dart-define=DEMO_DATA=true`).
- Backend: Django REST API described with OpenAPI.

## Development process

YalaFix was developed with the help of AI tools (Claude, by Anthropic), which appears as a contributor in this repository's history. The AI tools were used to draft and refactor code, write tests and documentation, and prepare pull requests. The requirements, the design, the architectural decisions, the code review, and running and testing the app on a device were done by the author, Yousef Abbas.

## Tech stack

- **Flutter / Dart 3** (Material 3, `flutter_localizations`, Arabic locale)
- `http` (REST client), `flutter_secure_storage` (tokens), `url_launcher` (emergency call), `geolocator`, `permission_handler`; the Almarai font is bundled (no runtime downloads)
- Plain `StatefulWidget` + `Navigator`; the auth client reaches screens through an `InheritedWidget` (`AuthScope`), so tests can inject a fake backend

## Project structure

```
lib/
  main.dart            app entry, theme, RTL locale
  theme.dart           colour tokens + ThemeData
  widgets.dart         shared widgets (buttons, fields, cards, avatar)
  animations.dart      entrance/press/route/dialog animations (reduce-motion aware)
  core/                auth (API client, scope), emergency dialer, locale controller, security helpers (validators, sanitizer, secure store, limiter)
  data/                models + sample (mock) repository
  l10n/                ARB files + generated AppLocalizations
  screens/             one file per screen or flow
assets/images/         logo and onboarding illustrations
assets/fonts/          Almarai (SIL OFL)
docs/screenshots/      UI design previews used in this README
```

## Internationalization
- The app follows the device language automatically (Arabic and English shipped; any other language falls back to English) and the user can override it in **Account → Language**; the choice is saved and restored before the first frame.
- Direction (RTL/LTR) follows the locale; all geometry is directional (`EdgeInsetsDirectional`, `PositionedDirectional`, mirrored back icons).
- Every user-facing string lives in `lib/l10n/app_en.arb` (template) and `app_ar.arb`, with ICU plurals (Arabic has all six CLDR forms). Read text only through `context.l10n.someKey`.
- **Add a language:** copy `app_en.arb` to `app_xx.arb`, translate every value, add the language to the picker (`lib/screens/language_sheet.dart`), then run `flutter gen-l10n`. Tests fail if a key or placeholder is missing.
- `lib/l10n/generated/` is committed. After editing an ARB file run `flutter gen-l10n` and commit the result.

## Security
- Secrets and tokens only go through `SecureStore` (Keychain / Android Keystore) - `lib/core/security/secure_store.dart`; never SharedPreferences or logs.
- Password policy (10+ characters, letters and digits, no common passwords, not the e-mail name), e-mail normalisation, chat/name sanitising (control and bidi-override characters stripped), and a client-side attempt limiter for code entry. These are UX guards: **the backend must enforce the same rules and the real rate limit.**
- Android: backup disabled, cleartext HTTP blocked, system CAs only, R8 shrinking on release. iOS: no ATS exceptions, privacy manifest included.
- No analytics, ads or crash-reporting SDK; fonts are bundled (no runtime downloads).

## Tests
`flutter test` runs: auth client tests (login, token refresh-and-retry, sign-out, error codes), session-restore, requests and account widget tests, emergency dialer tests, widget tests (language selection, RTL/LTR, runtime switch, forgot-password flow), ARB parity and generated-code sync, locale controller, validators, sanitizer, attempt limiter, secure session store, plural forms, and **policy gates** that fail the build on hard-coded Arabic text, physical left/right geometry, `print`, or runtime font downloads.

## Getting started

Requirements: Flutter 3.38.4 or newer (Dart 3.11+), the toolchain recorded in `pubspec.lock`.

```bash
git clone https://github.com/YousefAbaas/YalaFix.git
cd YalaFix
flutter pub get
flutter run
```

Permissions (location, camera, notifications) are already declared for Android and iOS.
Sample requests on the home screen are hidden by default; show them with `flutter run --dart-define=DEMO_DATA=true`.
Point the app at another backend with `--dart-define=API_BASE_URL=https://your-api.example.com`; all build-time settings are listed in [docs/RELEASING.md](docs/RELEASING.md).

Tests and static analysis: `flutter analyze` and `flutter test` (also run by CI).
Release process, signing and store declarations: [docs/RELEASING.md](docs/RELEASING.md).

Optional asset: `assets/images/technician.png` (an icon is shown when it is missing).

## Author

**Yousef Abaas** - Informatics Engineering student (expected graduation 2027), Flutter developer.
GitHub: [@YousefAbaas](https://github.com/YousefAbaas)

## Separate web client

A separate React / TypeScript / Vite implementation is maintained in [`web-client/`](web-client/README.md).
It is an additional web client and does **not** replace the original Flutter application.
The web client still requires completion and verification of its integration with the Django backend.
