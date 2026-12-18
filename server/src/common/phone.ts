/**
 * Normalises a typed phone number to E.164 for storage and matching. The original text
 * is kept on the row (ERD §4.7: `phone_raw`), because the display must show what the
 * salesperson wrote.
 *
 * Egyptian numbers are the common case: 01012345678 -> +201012345678.
 */
export function normalizePhone(input: string, defaultCountryCode = '20'): string | null {
  const trimmed = input.trim();
  const digits = trimmed.replace(/[^0-9]/g, '');
  if (!digits) return null;

  if (trimmed.startsWith('+')) return digits.length >= 8 ? `+${digits}` : null;
  if (digits.startsWith('00')) return digits.length >= 10 ? `+${digits.slice(2)}` : null;
  if (digits.startsWith(defaultCountryCode) && digits.length >= 11) return `+${digits}`;
  if (digits.startsWith('0') && digits.length >= 10) return `+${defaultCountryCode}${digits.slice(1)}`;
  return digits.length >= 8 ? `+${defaultCountryCode}${digits}` : null;
}
