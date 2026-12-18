import request from 'supertest';
import { ACCOUNTS, Harness, PASSWORD, auth, createHarness, signIn } from './helpers/harness';

describe('auth', () => {
  let harness: Harness;

  beforeAll(async () => {
    harness = await createHarness();
  });

  afterAll(async () => {
    await harness.close();
  });

  it('signs a sales user in with the role and tenant the server decides', async () => {
    const response = await request(harness.http)
      .post('/api/v1/auth/login')
      .send({ email: ACCOUNTS.sales, password: PASSWORD })
      .expect(200);

    const body = response.body.data;
    expect(body.tokenType).toBe('Bearer');
    expect(body.accessToken).toEqual(expect.any(String));
    expect(body.refreshToken).toEqual(expect.any(String));
    expect(body.expiresIn).toBeGreaterThan(0);
    expect(body.membership.roleKey).toBe('sales');
    expect(body.tenant.name).toBe('سكنى للعقارات');
    expect(body.user.email).toBe(ACCOUNTS.sales);
    expect(body.user).not.toHaveProperty('passwordHash');
  });

  it('returns exactly the permission bundle of the role', async () => {
    const session = await signIn(harness.http, ACCOUNTS.sales);
    expect(session.permissions).toContain('leads.view');
    expect(session.permissions).toContain('conversations.change_stage');
    expect(session.permissions).not.toContain('leads.edit');
    expect(session.permissions).not.toContain('settings.manage');
    expect(session.permissions).not.toContain('team.roles.manage');
  });

  it('gives the platform owner the console permission and nothing of a company', async () => {
    const session = await signIn(harness.http, ACCOUNTS.platform);
    expect(session.roleKey).toBe('system_owner');
    expect(session.permissions).toEqual(['system.console.view']);
  });

  it('normalises the email before lookup', async () => {
    const response = await request(harness.http)
      .post('/api/v1/auth/login')
      .send({ email: '  SALES@Sakna.dev  ', password: PASSWORD })
      .expect(200);
    expect(response.body.data.user.email).toBe(ACCOUNTS.sales);
  });

  it('rejects a wrong password with INVALID_CREDENTIALS', async () => {
    const response = await request(harness.http)
      .post('/api/v1/auth/login')
      .send({ email: ACCOUNTS.sales, password: 'nope-nope-nope' })
      .expect(401);
    expect(response.body.error.code).toBe('INVALID_CREDENTIALS');
  });

  it('answers an unknown email the same way, without leaking that it is unknown', async () => {
    const response = await request(harness.http)
      .post('/api/v1/auth/login')
      .send({ email: 'ghost@sakna.dev', password: 'whatever-1' })
      .expect(401);
    expect(response.body.error.code).toBe('INVALID_CREDENTIALS');
  });

  it('rejects a request without a password', async () => {
    const response = await request(harness.http)
      .post('/api/v1/auth/login')
      .send({ email: ACCOUNTS.sales })
      .expect(422);
    expect(response.body.error.code).toBe('VALIDATION_FAILED');
    expect(response.body.error.fields.map((field: any) => field.field)).toContain('password');
  });

  it('rejects a malformed email', async () => {
    const response = await request(harness.http)
      .post('/api/v1/auth/login')
      .send({ email: 'not-an-email', password: PASSWORD })
      .expect(422);
    expect(response.body.error.fields.map((field: any) => field.field)).toContain('email');
  });

  it('rotates both tokens on refresh', async () => {
    const session = await signIn(harness.http, ACCOUNTS.sales);
    const response = await request(harness.http)
      .post('/api/v1/auth/refresh')
      .send({ refreshToken: session.refreshToken })
      .expect(200);

    expect(response.body.data.accessToken).not.toBe(session.accessToken);
    expect(response.body.data.refreshToken).not.toBe(session.refreshToken);
  });

  it('revokes the whole family when an old refresh token is reused', async () => {
    const session = await signIn(harness.http, ACCOUNTS.sales);
    const rotated = await request(harness.http)
      .post('/api/v1/auth/refresh')
      .send({ refreshToken: session.refreshToken })
      .expect(200);

    const reuse = await request(harness.http)
      .post('/api/v1/auth/refresh')
      .send({ refreshToken: session.refreshToken })
      .expect(401);
    expect(reuse.body.error.code).toBe('TOKEN_REVOKED');

    await request(harness.http)
      .post('/api/v1/auth/refresh')
      .send({ refreshToken: rotated.body.data.refreshToken })
      .expect(401);
  });

  it('rejects a garbage refresh token', async () => {
    const response = await request(harness.http)
      .post('/api/v1/auth/refresh')
      .send({ refreshToken: 'not-a-real-token-that-nobody-issued-1234567890' })
      .expect(401);
    expect(response.body.error.code).toBe('TOKEN_INVALID');
  });

  it('me returns the identity, tenant and effective permissions', async () => {
    const session = await signIn(harness.http, ACCOUNTS.manager);
    const response = await request(harness.http)
      .get('/api/v1/me')
      .set(auth(session.accessToken))
      .expect(200);

    expect(response.body.data.user.email).toBe(ACCOUNTS.manager);
    expect(response.body.data.membership.roleKey).toBe('team_manager');
    expect(response.body.data.tenant.name).toBe('سكنى للعقارات');
    expect(response.body.data.permissions).toContain('leads.edit');
    expect(response.body.data.permissions).not.toContain('billing.view');
    expect(response.body.meta.tenantId).toBe(session.tenantId);
  });

  it('me refuses a request with no token', async () => {
    const response = await request(harness.http).get('/api/v1/me').expect(401);
    expect(response.body.error.code).toBe('UNAUTHENTICATED');
  });

  it('me refuses a token that is not ours', async () => {
    const response = await request(harness.http)
      .get('/api/v1/me')
      .set(auth('eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJmYWtlIn0.nope'))
      .expect(401);
    expect(response.body.error.code).toBe('TOKEN_INVALID');
  });

  it('lists the active sessions and marks the current one', async () => {
    const session = await signIn(harness.http, ACCOUNTS.sales);
    const response = await request(harness.http)
      .get('/api/v1/auth/sessions')
      .set(auth(session.accessToken))
      .expect(200);

    const rows = response.body.data;
    expect(rows.length).toBeGreaterThanOrEqual(1);
    expect(rows.some((row: any) => row.current === true)).toBe(true);
    expect(rows.every((row: any) => row.userId === undefined)).toBe(true);
  });

  it('logout ends the session on the server', async () => {
    const session = await signIn(harness.http, ACCOUNTS.sales);
    await request(harness.http)
      .post('/api/v1/auth/logout')
      .set(auth(session.accessToken))
      .expect(200);

    await request(harness.http)
      .get('/api/v1/me')
      .set(auth(session.accessToken))
      .expect(401);
    await request(harness.http)
      .post('/api/v1/auth/refresh')
      .send({ refreshToken: session.refreshToken })
      .expect(401);
  });

  it('logout-all ends every device of that user', async () => {
    const first = await signIn(harness.http, ACCOUNTS.assistant);
    const second = await signIn(harness.http, ACCOUNTS.assistant);

    const response = await request(harness.http)
      .post('/api/v1/auth/logout-all')
      .set(auth(first.accessToken))
      .expect(200);
    expect(response.body.data.revokedSessions).toBeGreaterThanOrEqual(2);

    await request(harness.http).get('/api/v1/me').set(auth(first.accessToken)).expect(401);
    await request(harness.http).get('/api/v1/me').set(auth(second.accessToken)).expect(401);
  });

  it('locks an account after five wrong passwords and refuses the right one meanwhile', async () => {
    for (let attempt = 0; attempt < 5; attempt++) {
      await request(harness.http)
        .post('/api/v1/auth/login')
        .send({ email: ACCOUNTS.assistant, password: `wrong-password-${attempt}` })
        .expect(401);
    }

    const locked = await request(harness.http)
      .post('/api/v1/auth/login')
      .send({ email: ACCOUNTS.assistant, password: PASSWORD })
      .expect(423);
    expect(locked.body.error.code).toBe('ACCOUNT_LOCKED');

    await harness.prisma.user.update({
      where: { email: ACCOUNTS.assistant },
      data: { failedLoginCount: 0, lockedUntil: null },
    });
    await signIn(harness.http, ACCOUNTS.assistant);
  });

  it('every error carries a request id that matches the header', async () => {
    const response = await request(harness.http).get('/api/v1/me').expect(401);
    expect(response.body.error.requestId).toEqual(expect.any(String));
    expect(response.headers['x-request-id']).toBe(response.body.error.requestId);
  });

  it('health is public', async () => {
    const response = await request(harness.http).get('/api/v1/health').expect(200);
    expect(response.body.data.database).toBe('up');
  });
});
