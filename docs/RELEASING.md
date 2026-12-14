# Releasing YalaFix

Application ID (Android) and bundle ID (iOS): `com.yalafix.yalafix`.
Choose it once - it cannot be changed after the first store upload.

## Versioning
`pubspec.yaml` `version: x.y.z+N` is the app version source. The part before `+` is the version name.
For local builds and manual store releases, increase `N` above every build ever uploaded
(a failed upload still burns its number).

The GitHub Actions Firebase App Distribution workflow overrides the Android build number with
the workflow `github.run_number` using `--build-number`. This gives every CI-distributed APK
a unique, increasing Android `versionCode`; gaps are normal because pull-request test runs
also increment the workflow run number.

## Android CI toolchain
The GitHub Actions workflow is pinned to Flutter `3.50.1`. Its Android toolchain uses
Android Gradle Plugin `9.1.1`, Gradle `9.3.1`, and Kotlin Gradle Plugin `2.4.10`,
which meet Flutter 3.50's minimum Android build-tool requirements.

## Android signing (one-time)
1. Create an upload key and keep it **outside the repository**:
   ```bash
   keytool -genkey -v -keystore ~/yalafix-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Create `android/key.properties` (git-ignored):
   ```properties
   storeFile=/absolute/path/to/yalafix-upload.jks
   storePassword=...
   keyAlias=upload
   keyPassword=...
   ```
3. Enrol in **Play App Signing** when creating the app in Play Console, and back up the keystore and passwords.
   `assembleRelease` and `bundleRelease` fail if `key.properties` is missing.

## Automated Firebase App Distribution
A push to `master` runs analysis and tests first. Only if they pass, GitHub Actions restores
the Android signing key from repository secrets, builds a release APK, verifies that its
signing certificate matches the configured upload key, and distributes it to the Firebase
App Distribution group `yalafix-team`. Pull requests run checks only and do not use
distribution secrets.

Required GitHub repository secrets:
- `ANDROID_KEYSTORE_BASE64`
- `ANDROID_KEYSTORE_PASSWORD`
- `ANDROID_KEY_ALIAS`
- `ANDROID_KEY_PASSWORD`
- `FIREBASE_SERVICE_ACCOUNT_JSON`

## Build (release)
```bash
flutter build appbundle --release --obfuscate --split-debug-info=symbols/1.0.0+1
flutter build ipa       --release --obfuscate --split-debug-info=symbols/1.0.0+1
```
Archive `symbols/<version>+<N>/` with the artifact (off-machine): it is the only way to read that release's crash traces.
Sample data is off in release; for demos use `--dart-define=DEMO_DATA=true`.

### Build-time settings (`--dart-define`)
| Name | Default | Purpose |
|---|---|---|
| `API_BASE_URL` | `https://yalafix.147-45-79-108.sslip.io` | Backend address. Set your production HTTPS domain for store builds. |
| `EMERGENCY_NUMBER` | `113` | Number dialled by the "civil defence" button on dangerous diagnoses (Syria fire brigade). Change it for another country. |
| `DEMO_DATA` | `false` | Shows sample requests on the home screen. Keep off in store builds. |

Add them to both build commands above, e.g. `--dart-define=API_BASE_URL=https://api.example.com`.
The dialer opens the phone app with the number ready; the user still presses call.

## Expected permissions (assert against the *merged* manifest)
| Platform | Permissions |
|---|---|
| Android | `INTERNET`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `CAMERA`, `POST_NOTIFICATIONS` |
| iOS | `NSLocationWhenInUseUsageDescription`, `NSCameraUsageDescription` (notifications are requested at runtime) |

Check the merged result after `flutter build appbundle`: `android/app/build/intermediates/merged_manifests/release/`.
Any permission not in the table above came from a plugin and must be reviewed or removed with `tools:node="remove"`.

## Store declarations (must match the code at release time)
- **Location** (precise): collected to set the service address and find nearby technicians; linked to the user account; not used for tracking. Declared in `ios/Runner/PrivacyInfo.xcprivacy`; enter the same in Play *Data safety* and App Store *privacy labels*.
- **Camera / photos / voice**: the UI is designed but not wired yet - declare them when the feature sends data to the backend.
- **Account data** (name, email) and **chat messages**: collected once the backend is connected - add them to the declarations in the same change.
- No analytics, advertising or crash-reporting SDK is included. If one is added, update the declarations in the same pull request.
- Both stores require a **privacy policy URL** (not part of this repository).

## Before every release
- [ ] CI green on the release commit; working tree clean
- [ ] Version bumped in `pubspec.yaml` only
- [ ] Release artifact installed and run on a real device (not debug/profile), including an upgrade over the previous release
- [ ] Merged permission set matches the table above
- [ ] Symbols archived; commit tagged; staged rollout with a written halt criterion
