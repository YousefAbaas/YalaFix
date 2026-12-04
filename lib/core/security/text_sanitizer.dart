/// Cleans free text before it is stored, displayed in a list or sent.
library;

// Bidi embedding/override/isolate controls (UAX #9) and invisible marks.
// They can reorder or hide text ("trojan source" style spoofing), so they
// never reach storage or the network; isolation is applied at render time only.
final _bidiControls = RegExp('[\u061C\u200E\u200F\u202A-\u202E\u2066-\u2069]');

// C0/C1 control characters except tab (\t) and line feed (\n).
final _controls = RegExp('[\u0000-\u0008\u000B-\u001F\u007F-\u009F]');

String stripBidiControls(String input) => input.replaceAll(_bidiControls, '');

/// Sanitises a chat message: strips control and bidi characters, trims and
/// caps the length (counted in code points, so emoji are never split).
String sanitizeChatText(String input, {int maxLength = 2000}) {
  final cleaned = stripBidiControls(input).replaceAll(_controls, '').trim();
  final runes = cleaned.runes;
  if (runes.length <= maxLength) return cleaned;
  return String.fromCharCodes(runes.take(maxLength)).trimRight();
}

const _lri = '\u2066';
const _pdi = '\u2069';

/// Wraps a known left-to-right run (order number, phone, e-mail) so it keeps
/// its order inside Arabic text. View layer only - never store the result.
String isolateLtr(String run) => '$_lri$run$_pdi';
