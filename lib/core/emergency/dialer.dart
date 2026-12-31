import 'package:url_launcher/url_launcher.dart';

/// Number dialled by the "civil defence" button on dangerous diagnoses.
/// Syria: fire brigade / civil defence is 113 (ambulance 110, police 112).
/// Override for another market: `--dart-define=EMERGENCY_NUMBER=...`
const String civilDefenseNumber = String.fromEnvironment(
  'EMERGENCY_NUMBER',
  defaultValue: '113',
);

Uri dialUri(String number) => Uri(scheme: 'tel', path: number);

/// Opens the phone dialer with [number] ready to call. Returns false when the
/// device cannot place calls, so the caller can show the number instead.
Future<bool> dial(String number) async {
  try {
    return await launchUrl(dialUri(number));
  } catch (_) {
    return false;
  }
}
