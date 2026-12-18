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

export const env = {
  nodeEnv: process.env.NODE_ENV ?? 'development',
  isTest: process.env.NODE_ENV === 'test',
  port: int('PORT', 3000),
  jwtSecret: process.env.JWT_SECRET ?? '',
  accessTokenTtlSeconds: int('ACCESS_TOKEN_TTL_SECONDS', 900),
  refreshTokenTtlDays: int('REFRESH_TOKEN_TTL_DAYS', 30),
  invitationTtlDays: int('INVITATION_TTL_DAYS', 7),
  argon2MemoryCost: int('ARGON2_MEMORY_COST', 65536),
  argon2TimeCost: int('ARGON2_TIME_COST', 3),
  corsOrigins: (process.env.CORS_ORIGINS ?? '')
    .split(',')
    .map((origin) => origin.trim())
    .filter(Boolean),
  rateLimitDisabled: process.env.RATE_LIMIT_DISABLED === 'true',
};

export function assertEnvironment(): void {
  if (env.jwtSecret.length < 32) {
    throw new Error('JWT_SECRET must be set to at least 32 characters. See .env.example.');
  }
  if (!process.env.DATABASE_URL) throw new Error('DATABASE_URL must be set. See .env.example.');
  if (!process.env.DIRECT_URL) throw new Error('DIRECT_URL must be set (migrations use it).');
}
