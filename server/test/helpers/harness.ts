import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { PrismaClient } from '@prisma/client';
import request from 'supertest';
import { AppModule } from '../../src/app.module';
import { configureApp } from '../../src/app.setup';

/** The seeded accounts from prisma/seed.ts. */
export const PASSWORD = 'Sakna1234!';
export const ACCOUNTS = {
  owner: 'owner@sakna.dev',
  manager: 'manager@sakna.dev',
  sales: 'sales@sakna.dev',
  assistant: 'assistant@sakna.dev',
  platform: 'platform@sakna.dev',
  nileOwner: 'owner@nile-estates.dev',
} as const;

export const DEMO_TENANT = 'سكنا للعقارات';
export const NILE_TENANT = 'النيل للعقارات';

export interface Harness {
  app: INestApplication;
  http: any;
  prisma: PrismaClient;
  close(): Promise<void>;
}

export async function createHarness(): Promise<Harness> {
  const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
  const app = moduleRef.createNestApplication({ logger: false });
  configureApp(app);
  await app.init();

  const prisma = new PrismaClient({
    datasourceUrl: process.env.DIRECT_URL ?? process.env.DATABASE_URL,
  });

  return {
    app,
    http: app.getHttpServer(),
    prisma,
    async close() {
      await prisma.$disconnect();
      await app.close();
    },
  };
}

export interface Session {
  accessToken: string;
  refreshToken: string;
  userId: string;
  membershipId: string;
  tenantId: string;
  roleKey: string;
  permissions: string[];
}

export function auth(token: string): Record<string, string> {
  return { Authorization: `Bearer ${token}` };
}

/** Signs in and returns the tokens plus the identity the server decided. */
export async function signIn(
  http: any,
  email: string,
  password: string = PASSWORD,
): Promise<Session> {
  const response = await request(http)
    .post('/api/v1/auth/login')
    .send({ email, password })
    .expect(200);

  return {
    accessToken: response.body.data.accessToken,
    refreshToken: response.body.data.refreshToken,
    userId: response.body.data.user.id,
    membershipId: response.body.data.membership.id,
    tenantId: response.body.data.tenant.id,
    roleKey: response.body.data.membership.roleKey,
    permissions: response.body.data.permissions,
  };
}

/** The first page of leads for a session. */
export async function firstLead(http: any, token: string) {
  const response = await request(http)
    .get('/api/v1/leads')
    .set(auth(token))
    .expect(200);
  return response.body.data[0];
}
