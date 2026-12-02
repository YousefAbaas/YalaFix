# YalaFix
1. flutter create . --org com.yalafix --project-name yalafix   (generates android/ios folders; keeps lib/ and pubspec.yaml)
2. flutter pub get
3. flutter run

Assets (optional, drop into assets/images/): logo.png, onboarding1.png, onboarding2.png, onboarding3.png

Android: add to AndroidManifest.xml -> ACCESS_FINE_LOCATION, ACCESS_COARSE_LOCATION, CAMERA, POST_NOTIFICATIONS
iOS: add to Info.plist -> NSLocationWhenInUseUsageDescription, NSCameraUsageDescription

## Screens added (from the Figma "Graduation Project" export)
Forgot-password flow (email → code → new password), bottom navigation shell, AI assistant chat
(+ history drawer, simple / complex / danger diagnosis states), technical report (skeleton → content),
suggested technicians sheet + sent dialog, technicians list + profile + order confirmation,
technician chat, conversations list, notifications.

- All data is mock: see `lib/data.dart` and the `// TODO` markers (diagnosis, report, orders, chat, OTP).
- Shared animations live in `lib/animations.dart` and respect the OS "reduce motion" setting.
- Optional asset: `assets/images/technician.png` (falls back to an icon).
- Not designed yet (placeholders): "طلباتي" and "حسابي" tabs, request details.
