/**
 * Test environment. Runs before any module is imported, so the Prisma client
 * and the env helper pick up the test database.
 */
process.env.NODE_ENV = 'test';
process.env.DATABASE_URL ??=
  'postgresql://crm_app:crm_app@127.0.0.1:55432/crm_v2_test?schema=public';
process.env.DIRECT_URL ??=
  'postgresql://postgres@127.0.0.1:55432/crm_v2_test?schema=public';
process.env.JWT_SECRET ??=
  'test-only-secret-4b7e6f0a3c5d8e1b4a7f0c3d6e9b2a5f8c1d4e7b0a3f6c9d';
process.env.RATE_LIMIT_DISABLED = 'true';
process.env.ARGON2_MEMORY_COST = process.env.ARGON2_MEMORY_COST ?? '4096';
process.env.ARGON2_TIME_COST = process.env.ARGON2_TIME_COST ?? '1';
