/// Number dialled by the "civil defence" button on dangerous diagnoses.
/// Syria: fire brigade / civil defence is 113 (ambulance 110, police 112).
export function sanitizeDialNumber(raw: string): string {
  const cleaned = raw.trim().replace(/[^\d+*#]/g, '');
  if (!cleaned) return '113';
  return cleaned;
}

export const civilDefenseNumber: string = sanitizeDialNumber(
  import.meta.env.VITE_EMERGENCY_NUMBER || '113',
);

export function dialUri(number: string): string {
  return `tel:${sanitizeDialNumber(number)}`;
}

export function dial(number: string): boolean {
  try {
    const safe = sanitizeDialNumber(number);
    const link = document.createElement('a');
    link.href = `tel:${safe}`;
    link.style.display = 'none';
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
    return true;
  } catch {
    return false;
  }
}
