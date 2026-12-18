#!/usr/bin/env node
/**
 * Optional local PostgreSQL for development, so the server can be run without Docker.
 * It uses the PostgreSQL binaries that ship with the `embedded-postgres` dev dependency.
 *
 *   npm run db:up      start (initialises the cluster on first run)
 *   npm run db:down    stop
 *   npm run db:status  is it running?
 *
 * Production and CI should use a real PostgreSQL instance and DATABASE_URL.
 */
import { spawnSync } from 'node:child_process';
import { existsSync, mkdirSync } from 'node:fs';
import path from 'node:path';
const dataDir = process.env.LOCAL_PG_DATA ?? path.join(process.cwd(), '.localdb');
const port = process.env.LOCAL_PG_PORT ?? '55432';
const logFile = path.join(dataDir, 'postgres.log');

const PLATFORM_PACKAGES = {
  'linux-x64': '@embedded-postgres/linux-x64',
  'darwin-arm64': '@embedded-postgres/darwin-arm64',
  'darwin-x64': '@embedded-postgres/darwin-x64',
  'win32-x64': '@embedded-postgres/windows-x64',
};

function binaryDir() {
  const packageName = PLATFORM_PACKAGES[`${process.platform}-${process.arch}`];
  if (!packageName) throw new Error(`No embedded PostgreSQL build for ${process.platform}-${process.arch}`);
  const dir = path.join(process.cwd(), 'node_modules', ...packageName.split('/'), 'native', 'bin');
  if (!existsSync(dir)) {
    throw new Error(`Embedded PostgreSQL is missing. Run "npm install" first (looked in ${dir}).`);
  }
  return dir;
}

const bin = binaryDir();
const command = process.argv[2] ?? 'status';

function run(file, args, options = {}) {
  const result = spawnSync(path.join(bin, file), args, { stdio: 'inherit', ...options });
  if (result.status !== 0) process.exit(result.status ?? 1);
}

switch (command) {
  case 'start': {
    if (!existsSync(path.join(dataDir, 'PG_VERSION'))) {
      mkdirSync(dataDir, { recursive: true });
      run('initdb', ['-D', dataDir, '-U', 'postgres', '--auth=trust', '--encoding=UTF8', '--locale=C']);
    }
    run('pg_ctl', ['-D', dataDir, '-o', `-p ${port} -c listen_addresses=127.0.0.1`, '-l', logFile, 'start']);
    console.log(`PostgreSQL listening on 127.0.0.1:${port} (data: ${dataDir})`);
    console.log(`DATABASE_URL="postgresql://postgres@127.0.0.1:${port}/crm_dev?schema=public"`);
    break;
  }
  case 'stop':
    run('pg_ctl', ['-D', dataDir, '-m', 'fast', 'stop']);
    break;
  case 'status':
    run('pg_ctl', ['-D', dataDir, 'status']);
    break;
  default:
    console.error(`Unknown command "${command}". Use start, stop or status.`);
    process.exit(1);
}
