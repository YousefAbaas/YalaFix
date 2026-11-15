# YalaFix
1. flutter create . --org com.yalafix --project-name yalafix   (generates android/ios folders; keeps lib/ and pubspec.yaml)
2. flutter pub get
3. flutter run

Assets (optional, drop into assets/images/): logo.png, onboarding1.png, onboarding2.png, onboarding3.png

Android: add to AndroidManifest.xml -> ACCESS_FINE_LOCATION, ACCESS_COARSE_LOCATION, CAMERA, POST_NOTIFICATIONS
iOS: add to Info.plist -> NSLocationWhenInUseUsageDescription, NSCameraUsageDescription
