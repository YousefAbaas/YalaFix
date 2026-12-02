# YalaFix

Customer mobile app (Flutter) for an AI-assisted home-maintenance services platform.
Graduation project, Informatics Engineering, Homs University.

## Status

| Area | State |
| --- | --- |
| Onboarding, welcome, login (JWT), forgot-password UI | Working against the backend |
| Session persistence (secure storage), automatic token refresh, logout | Working |
| Home tabs (requests, warranties, messages, profile, notifications, chat, diagnosis, new request) | UI prototype with demo data |
| Sign-up and e-mail verification | Waiting for backend endpoints |
| Google sign-in | Waiting for backend endpoint |
| Real map for the service address | Placeholder |

The demo screens will be connected as the backend documents the matching endpoints.
Only customer accounts can sign in; technician accounts use a separate app.

## Run

```bash
flutter pub get
flutter run
# Point the app at another backend:
flutter run --dart-define=API_BASE_URL=https://your-api.example.com
```

## Checks

```bash
flutter analyze
flutter test
```

GitHub Actions runs the same checks on every pull request to `master`.

## Structure

```
lib/
  main.dart                 App entry, theme, locale (Arabic, RTL)
  theme.dart                Colors and bundled Tajawal font
  widgets.dart              Shared buttons, fields, scaffolds
  services/auth_api.dart    Login, secure token storage, refresh-and-retry requests
  screens/
    session_gate.dart       Chooses Home or onboarding at startup, sign-out helper
    onboarding / welcome / login / signup_flow / forgot_password / permissions
    home_screen.dart        Bottom-navigation shell and tabs
test/                       Unit tests (auth, session) and widget tests
```

## Security notes

- Access and refresh tokens are kept in `flutter_secure_storage`, never in plain preferences.
- Concurrent requests that hit an expired access token share a single refresh call.
- No credentials or admin accounts are embedded in the app.
- The app asks for location, camera and notification permissions only when needed.

## Fonts

Tajawal is bundled in `assets/fonts` under the SIL Open Font License (`OFL.txt`).
