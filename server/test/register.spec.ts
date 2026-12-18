import request from 'supertest';
import { Harness, createHarness, signIn } from './helpers/harness';

/**
 * Self-serve signup. The point of these tests: a company only exists once the
 * whole register call succeeds, it starts on a thirty-day trial with the owner
 * role and a working pipeline, and the response issues no session.
 */
describe('register', () => {
  let harness: Harness;
  const created: string[] = [];
  const stamp = Date.now().toString(36);

  beforeAll(async () => {
    harness = await createHarness();
  });

  afterAll(async () => {
    for (const slug of created) {
      const tenant = await harness.prisma.tenant.findUnique({ where: { slug } });
      if (!tenant) continue;
      const memberships = await harness.prisma.membership.findMany({ where: { tenantId: tenant.id } });
      await harness.prisma.auditEvent.deleteMany({ where: { tenantId: tenant.id } });
      await harness.prisma.subscriptionRequest.deleteMany({ where: { tenantId: tenant.id } });
      await harness.prisma.subscription.deleteMany({ where: { tenantId: tenant.id } });
      await harness.prisma.rolePermission.deleteMany({ where: { tenantId: tenant.id } });
      await harness.prisma.membership.deleteMany({ where: { tenantId: tenant.id } });
      await harness.prisma.pipeline.deleteMany({ where: { tenantId: tenant.id } });
      await harness.prisma.tenantCounter.deleteMany({ where: { tenantId: tenant.id } });
      await harness.prisma.role.deleteMany({ where: { tenantId: tenant.id } });
      for (const membership of memberships) {
        await harness.prisma.user.deleteMany({ where: { id: membership.userId } });
      }
      await harness.prisma.tenant.delete({ where: { id: tenant.id } });
    }
    await harness.close();
  });

  const payload = (suffix: string) => ({
    ownerName: 'أحمد الجزار',
    email: `signup-${stamp}-${suffix}@example.com`,
    phone: '+201099887766',
    password: 'Nile2026pass1',
    companyName: `شركة الاختبار ${suffix}`,
    city: 'القاهرة',
    timezone: 'Africa/Cairo',
  });

  it('creates the company, its owner and a trial, and issues no session', async () => {
    const body = payload('a');
    const response = await request(harness.http)
      .post('/api/v1/auth/register')
      .send(body)
      .expect(201);

    const data = response.body.data;
    expect(data.tenantId).toBeTruthy();
    expect(data.email).toBe(body.email);
    expect(data.accessToken).toBeUndefined();
    expect(data.refreshToken).toBeUndefined();
    created.push(data.tenantId && (await harness.prisma.tenant.findUniqueOrThrow({ where: { id: data.tenantId } })).slug);

    const tenant = await harness.prisma.tenant.findUniqueOrThrow({ where: { id: data.tenantId } });
    expect(tenant.status).toBe('active');

    const subscription = await harness.prisma.subscription.findFirstOrThrow({ where: { tenantId: data.tenantId } });
    expect(subscription.status).toBe('trial');
    const days = Math.round((subscription.trialEndsAt!.getTime() - Date.now()) / 86_400_000);
    expect(days).toBeGreaterThanOrEqual(29);

    const pipeline = await harness.prisma.pipeline.findFirstOrThrow({ where: { tenantId: data.tenantId, isDefault: true } });
    const stages = await harness.prisma.pipelineStage.count({ where: { pipelineId: pipeline.id } });
    expect(stages).toBe(6);

    const roles = await harness.prisma.role.count({ where: { tenantId: data.tenantId } });
    expect(roles).toBe(5);
  });

  it('the new owner can sign in and lands as company owner of that company', async () => {
    const body = payload('b');
    const response = await request(harness.http).post('/api/v1/auth/register').send(body).expect(201);
    created.push((await harness.prisma.tenant.findUniqueOrThrow({ where: { id: response.body.data.tenantId } })).slug);

    const session = await signIn(harness.http, body.email, body.password);
    expect(session.roleKey).toBe('company_owner');
    expect(session.tenantId).toBe(response.body.data.tenantId);
    expect(session.permissions).toContain('leads.edit');
    expect(session.permissions).not.toContain('system.console.view');
  });

  it('a paid plan chosen at signup opens a pending request and keeps the trial', async () => {
    const body = { ...payload('g'), planCode: 'growth', billingCycle: 'yearly' };
    const response = await request(harness.http).post('/api/v1/auth/register').send(body).expect(201);
    const tenantId = response.body.data.tenantId;
    created.push((await harness.prisma.tenant.findUniqueOrThrow({ where: { id: tenantId } })).slug);

    expect(response.body.data.requestedPlanCode).toBe('growth');

    const subscription = await harness.prisma.subscription.findFirstOrThrow({ where: { tenantId } });
    expect(subscription.status).toBe('trial');

    const pending = await harness.prisma.subscriptionRequest.findFirstOrThrow({ where: { tenantId } });
    expect(pending.status).toBe('pending');
    const plan = await harness.prisma.plan.findUniqueOrThrow({ where: { id: pending.planId } });
    expect(plan.code).toBe('growth');
  });

  it('refuses an email that already has an account', async () => {
    const body = payload('c');
    await request(harness.http).post('/api/v1/auth/register').send(body).expect(201);
    const first = await harness.prisma.user.findUniqueOrThrow({ where: { email: body.email } });
    created.push((await harness.prisma.membership.findFirstOrThrow({ where: { userId: first.id } })).tenantId);

    const again = await request(harness.http).post('/api/v1/auth/register').send(body).expect(409);
    expect(again.body.error.code).toBe('CONFLICT');

    const tenants = await harness.prisma.membership.count({ where: { userId: first.id } });
    expect(tenants).toBe(1);
  });

  it('refuses a weak password and leaves nothing behind', async () => {
    const body = { ...payload('d'), password: 'short' };
    const response = await request(harness.http).post('/api/v1/auth/register').send(body).expect(422);
    expect(response.body.error.code).toBe('VALIDATION_FAILED');

    const user = await harness.prisma.user.findUnique({ where: { email: body.email } });
    expect(user).toBeNull();
  });
});
