import 'dotenv/config';

function int(name: string, fallback: number): number {
  const raw = process.env[name];
  if (raw === undefined || raw === '') return fallback;
  const value = Number(raw);
  if (!Number.isFinite(value) || value <= 0) {
    throw new Error(`Environment variable ${name} must be a positive number, received "${raw}"`);
  }
  return value;
}

/** A switch: on unless the variable is explicitly "false" or "0". */
function flag(name: string, fallback: boolean): boolean {
  const raw = process.env[name];
  if (raw === undefined || raw === '') return fallback;
  return !['false', '0', 'no', 'off'].includes(raw.trim().toLowerCase());
}

export const env = {
  nodeEnv: process.env.NODE_ENV ?? 'development',
  isTest: process.env.NODE_ENV === 'test',
  port: int('PORT', 3000),
  jwtSecret: process.env.JWT_SECRET ?? '',
  accessTokenTtlSeconds: int('ACCESS_TOKEN_TTL_SECONDS', 900),
  refreshTokenTtlDays: int('REFRESH_TOKEN_TTL_DAYS', 30),
  invitationTtlDays: int('INVITATION_TTL_DAYS', 7),
  // Starter data for a brand-new company; on by default, and a switch so a real
  // launch can start empty.
  seedNewCompanies: flag('SEED_NEW_COMPANIES', true),
  argon2MemoryCost: int('ARGON2_MEMORY_COST', 65536),
  argon2TimeCost: int('ARGON2_TIME_COST', 3),
  corsOrigins: (process.env.CORS_ORIGINS ?? '')
    .split(',')
    .map((origin) => origin.trim())
    .filter(Boolean),
  rateLimitDisabled: process.env.RATE_LIMIT_DISABLED === 'true',
  resendApiKey: process.env.RESEND_API_KEY ?? '',
  mailFrom: process.env.MAIL_FROM ?? 'Sakna CRM <onboarding@resend.dev>',
  mailTransport: process.env.MAIL_TRANSPORT ?? (process.env.RESEND_API_KEY ? 'resend' : 'log'),
  /** Resend without a verified domain only delivers to the account owner's own address. */
  mailSandboxMode: process.env.MAIL_SANDBOX_MODE !== 'false',
  appPublicUrl: process.env.APP_PUBLIC_URL ?? 'https://sakna.app',
  passwordResetTtlMinutes: int('PASSWORD_RESET_TTL_MINUTES', 30),
  passwordResetMaxAttempts: int('PASSWORD_RESET_MAX_ATTEMPTS', 5),
  signupCodeTtlMinutes: int('SIGNUP_CODE_TTL_MINUTES', 10),
  signupMaxAttempts: int('SIGNUP_MAX_ATTEMPTS', 5),
  /**
   * TESTING ONLY. When set, this exact code is accepted in place of a real
   * emailed verification code (signup and password reset). Unset means the
   * normal behaviour, unchanged. It must be removed before launch — see README.
   */
  verificationBypassCode: (process.env.VERIFICATION_BYPASS_CODE ?? '').trim(),
};

export function assertEnvironment(): void {
  if (env.jwtSecret.length < 32) {
    throw new Error('JWT_SECRET must be set to at least 32 characters. See .env.example.');
  }
  if (!process.env.DATABASE_URL) throw new Error('DATABASE_URL must be set. See .env.example.');
  if (!process.env.DIRECT_URL) throw new Error('DIRECT_URL must be set (migrations use it).');
}
