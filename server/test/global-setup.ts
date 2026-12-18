import { spawnSync } from 'node:child_process';

/**
 * Puts the test database in the seeded state the suites expect. Runs once per
 * `jest` invocation, before any suite.
 */
export default function globalSetup(): void {
  const env = {
    ...process.env,
    NODE_ENV: 'test',
    DATABASE_URL:
      process.env.TEST_DATABASE_URL ??
      'postgresql://crm_app:crm_app@127.0.0.1:55432/crm_v2_test?schema=public',
    DIRECT_URL:
      process.env.TEST_DIRECT_URL ??
      'postgresql://postgres@127.0.0.1:55432/crm_v2_test?schema=public',
    SEED_PASSWORD: 'Sakna1234!',
    ARGON2_MEMORY_COST: process.env.ARGON2_MEMORY_COST ?? '4096',
    ARGON2_TIME_COST: process.env.ARGON2_TIME_COST ?? '1',
  };

  // A clean database for every run: rows from an interrupted or older run must
  // never be visible to a suite that assumes the seeded state.
  const reset = spawnSync('npx', ['prisma', 'migrate', 'reset', '--force', '--skip-generate'], {
    env,
    encoding: 'utf8',
  });
  if (reset.status !== 0) {
    throw new Error(`prisma migrate reset failed:\n${reset.stdout}\n${reset.stderr}`);
  }

  const migrate = spawnSync('npx', ['prisma', 'migrate', 'deploy'], { env, encoding: 'utf8' });
  if (migrate.status !== 0) {
    throw new Error(`prisma migrate deploy failed:\n${migrate.stdout}\n${migrate.stderr}`);
  }

  const seed = spawnSync('npm', ['run', 'seed', '--silent'], { env, encoding: 'utf8' });
  if (seed.status !== 0) {
    throw new Error(`seeding the test database failed:\n${seed.stdout}\n${seed.stderr}`);
  }
}
