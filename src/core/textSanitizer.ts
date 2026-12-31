/// Cleans free text before it is stored, displayed in a list or sent.

const BIDI_CONTROLS = /[\u061C\u200E\u200F\u202A-\u202E\u2066-\u2069]/g;
// eslint-disable-next-line no-control-regex
const CONTROLS = /[\u0000-\u0008\u000B-\u001F\u007F-\u009F]/g;

export function stripBidiControls(input: string): string {
  return input.replace(BIDI_CONTROLS, '');
}

/// Sanitises a chat message: strips control and bidi characters, trims and
/// caps the length (counted in code points, so emoji are never split).
export function sanitizeChatText(input: string, maxLength = 2000): string {
  const cleaned = stripBidiControls(input).replace(CONTROLS, '').trim();
  const points = Array.from(cleaned);
  if (points.length <= maxLength) return cleaned;
  return points.slice(0, maxLength).join('').trimEnd();
}

export function isolateLtr(run: string): string {
  return `\u2066${run}\u2069`;
}
