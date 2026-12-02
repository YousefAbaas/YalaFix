# YalaFix

YalaFix is a home-maintenance services platform being developed as a university graduation project. This repository currently contains the Flutter customer application.

## Current application scope

- Onboarding, welcome, sign-in and sign-up UI.
- Customer-only JWT sign-in against the documented authentication API.
- Secure local storage for access and refresh tokens.
- Local session restoration when the app starts.
- Customer home, orders, messages and profile navigation.
- Order, warranty, notification, chat and diagnosis interface previews.

Some service areas are still presentation prototypes. They must not be treated as live backend integrations until the corresponding API contract is supplied and implemented.

## Technology

- Flutter / Dart
- Material Design
- `http` for API requests
- `flutter_secure_storage` for authentication credentials
- `launcher_icons` for Android and iOS launcher icons
- GitHub Actions for static analysis, tests and Android debug builds

## Getting started

### Requirements

- Flutter stable (Dart SDK constraint: `>=3.3.0 <4.0.0`)
- Android Studio with Android SDK and Android SDK Command-line Tools
- An Android emulator or physical Android device for device testing

### Run locally

From the repository root:

```bash
flutter doctor -v
flutter pub get
dart run launcher_icons
flutter analyze
flutter test
flutter run
```

The launcher icon source is `assets/images/logo.png`. Its current source dimensions are rectangular, so the icon generator adds a white background margin rather than stretching the logo to a square. Run the generation command after `flutter pub get` to refresh the native Android and iOS icon resources. GitHub Actions also generates the icons before running its checks and Android debug build.

To build an Android debug APK:

```bash
flutter build apk --debug
```

If Android licenses have not been accepted:

```bash
flutter doctor --android-licenses
```

If `sdkmanager` is missing, open Android Studio → SDK Manager → SDK Tools and install **Android SDK Command-line Tools (latest)** and **Android SDK Platform-Tools**.

## Platform configuration

- Android application ID / namespace: `com.yalafix.yalafix`.
- Android declares internet access and foreground coarse/fine location permissions.
- iOS includes the foreground location usage description required by the location permission flow.
- Location is requested only while the app is in use; background location access is not configured.
- Configure a production Android signing key before publishing a release build. The current release signing configuration uses the debug key for local testing only.

## Authentication API

The current base URL is configured in `lib/services/auth_api.dart`.

Only these routes are currently confirmed by the backend contract:

| Method | Route | Purpose |
| --- | --- | --- |
| POST | `/api/v1/auth/login/` | Sign in with email and password |
| POST | `/api/v1/auth/token/refresh/` | Exchange a refresh token for a new access token |

The login response is expected to contain `access`, `refresh`, and `user` with `id`, `email`, and `role`.

The mobile application accepts the `CUSTOMER` role only. Technician accounts belong in a separate technician client; administrator access is not part of this app.

### Integration boundaries

The following areas remain UI/local-data previews because their endpoint paths and request/response schemas have not yet been provided:

- Registration and email verification
- Password reset and OTP
- Customer profile
- Orders and order status updates
- Warranty records and documents
- Image/file uploads
- Messaging and chat
- Notifications
- AI-assisted diagnosis and urgent-service requests

Do not add guessed endpoint paths or assume that sample data represents live server records. When the backend OpenAPI contract becomes available, implement each integration against its documented schema and add request/response tests.

## Project structure

```text
lib/
  main.dart
  theme.dart
  widgets.dart
  screens/
    app_entry_screen.dart
    home_screen.dart
    login_screen.dart
    onboarding_screen.dart
    welcome_screen.dart
    ...
  services/
    auth_api.dart
test/
  auth_api_test.dart
  widget_test.dart
.github/
  workflows/
    flutter-checks.yml
```

## Quality checks

GitHub Actions runs package resolution, launcher icon generation, `flutter analyze`, `flutter test`, and `flutter build apk --debug` for pull requests targeting `master` and pushes to the active development branch.

A passing CI run confirms those automated checks and the Android debug build only; it does not replace testing on a physical device or emulator. iOS compilation is not currently part of this workflow.

## Development workflow

The active UI/authentication work is maintained on `feat/figma-core-navigation` and proposed through a pull request. Keep changes on the feature branch until they have been reviewed; do not commit unfinished work directly to `master`.
