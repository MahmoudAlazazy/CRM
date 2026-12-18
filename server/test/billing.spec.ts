import request from 'supertest';
import { ACCOUNTS, Harness, Session, auth, createHarness, signIn } from './helpers/harness';

/**
 * Plans, limits and subscriptions. The point of these tests: every price and
 * limit is a row, so changing a row changes what a company sees.
 */
describe('billing', () => {
  let harness: Harness;
  let owner: Session;
  let platform: Session;

  beforeAll(async () => {
    harness = await createHarness();
    owner = await signIn(harness.http, ACCOUNTS.owner);
    platform = await signIn(harness.http, ACCOUNTS.platform);
  });

  afterAll(async () => {
    await harness.close();
  });

  const tenantBilling = (session: Session) =>
    request(harness.http).get('/api/v1/billing').set(auth(session.accessToken));

  it('a company sees its own trial, its plan and the catalogue', async () => {
    const response = await tenantBilling(owner).expect(200);
    const body = response.body.data;

    expect(body.subscription.status).toBe('trial');
    expect(body.subscription.daysLeft).toBeGreaterThan(0);
    expect(body.plan.code).toBe('trial');
    expect(body.plans.length).toBeGreaterThanOrEqual(4);
    expect(body.usage.users).toBeGreaterThan(0);
    expect(body.usage.leads).toBeGreaterThan(0);
  });

  it('the trial plan carries the thirty days and the three-user limit', async () => {
    const response = await tenantBilling(owner).expect(200);
    const trial = response.body.data.plans.find((plan: any) => plan.code === 'trial');
    expect(trial.trialDays).toBe(30);
    const users = trial.limits.find((limit: any) => limit.key === 'users');
    expect(users.limitValue).toBe(3);
    const leads = trial.limits.find((limit: any) => limit.key === 'leads');
    expect(leads.limitValue).toBe(500);
  });

  it('the yearly price is ten months, so two months are free', async () => {
    const response = await tenantBilling(owner).expect(200);
    for (const plan of response.body.data.plans) {
      if (Number(plan.priceMonthly) === 0) continue;
      expect(Number(plan.priceYearly)).toBe(Number(plan.priceMonthly) * 10);
    }
  });

  it('only the owner reads the company billing', async () => {
    for (const email of [ACCOUNTS.manager, ACCOUNTS.sales, ACCOUNTS.assistant]) {
      const session = await signIn(harness.http, email);
      const response = await tenantBilling(session);
      expect(response.status).toBe(403);
    }
  });

  it('the platform owner manages the catalogue, a company owner cannot', async () => {
    const asPlatform = await request(harness.http)
      .get('/api/v1/platform/plans')
      .set(auth(platform.accessToken))
      .expect(200);
    expect(asPlatform.body.data.length).toBeGreaterThanOrEqual(4);
    expect(asPlatform.body.data[0].limits).toBeDefined();

    await request(harness.http)
      .get('/api/v1/platform/plans')
      .set(auth(owner.accessToken))
      .expect(403);
  });

  it('a new plan is a row, and it shows up for the companies', async () => {
    const code = `team-${Date.now().toString().slice(-6)}`;
    const created = await request(harness.http)
      .post('/api/v1/platform/plans')
      .set(auth(platform.accessToken))
      .send({
        code,
        name: 'فريق',
        priceMonthly: 3500,
        trialDays: 14,
        features: ['١٠ مستخدمين'],
        limits: [
          { key: 'users', limitValue: 10 },
          { key: 'leads', limitValue: 5000 },
        ],
        position: 9,
      })
      .expect(201);

    expect(created.body.data.code).toBe(code);
    expect(Number(created.body.data.priceMonthly)).toBe(3500);
    expect(Number(created.body.data.priceYearly)).toBe(35000);
    expect(created.body.data.limits.length).toBe(2);

    const catalogue = await request(harness.http)
      .get('/api/v1/billing/plans')
      .set(auth(owner.accessToken))
      .expect(200);
    expect(catalogue.body.data.some((plan: any) => plan.code === code)).toBe(true);
  });

  it('editing a price changes what the company sees, with no code change', async () => {
    const plans = await request(harness.http)
      .get('/api/v1/platform/plans')
      .set(auth(platform.accessToken))
      .expect(200);
    const growth = plans.body.data.find((plan: any) => plan.code === 'growth');

    await request(harness.http)
      .patch(`/api/v1/platform/plans/${growth.id}`)
      .set(auth(platform.accessToken))
      .send({ priceMonthly: 5500, limits: [{ key: 'users', limitValue: 20 }] })
      .expect(200);

    const billing = await tenantBilling(owner).expect(200);
    const updated = billing.body.data.plans.find((plan: any) => plan.code === 'growth');
    expect(Number(updated.priceMonthly)).toBe(5500);
    expect(updated.limits.find((limit: any) => limit.key === 'users').limitValue).toBe(20);

    // put it back so the rest of the suite sees the seeded numbers
    await request(harness.http)
      .patch(`/api/v1/platform/plans/${growth.id}`)
      .set(auth(platform.accessToken))
      .send({
        priceMonthly: 5000,
        limits: [
          { key: 'users', limitValue: 15 },
          { key: 'leads', limitValue: 10000 },
          { key: 'messages', limitValue: 20000, period: 'monthly' },
        ],
      })
      .expect(200);
  });

  it('a plan can be switched off, and then it disappears from the catalogue', async () => {
    const created = await request(harness.http)
      .post('/api/v1/platform/plans')
      .set(auth(platform.accessToken))
      .send({ code: `temp-${Date.now().toString().slice(-6)}`, name: 'مؤقت', priceMonthly: 100 })
      .expect(201);

    await request(harness.http)
      .patch(`/api/v1/platform/plans/${created.body.data.id}`)
      .set(auth(platform.accessToken))
      .send({ isActive: false })
      .expect(200);

    const catalogue = await request(harness.http)
      .get('/api/v1/billing/plans')
      .set(auth(owner.accessToken))
      .expect(200);
    expect(catalogue.body.data.some((plan: any) => plan.id === created.body.data.id)).toBe(false);
  });

  it('the platform lists the companies with their plans', async () => {
    const response = await request(harness.http)
      .get('/api/v1/platform/tenants')
      .set(auth(platform.accessToken))
      .expect(200);

    expect(response.body.data.length).toBeGreaterThanOrEqual(3);
    const demo = response.body.data.find((tenant: any) => tenant.name === 'سكنا للعقارات');
    expect(demo.planCode).toBe('trial');
    expect(demo.subscriptionStatus).toBe('trial');
    expect(demo.trialEndsAt).toBeTruthy();
    expect(demo.members).toBeGreaterThan(0);
  });

  it('a company owner cannot list every company', async () => {
    await request(harness.http)
      .get('/api/v1/platform/tenants')
      .set(auth(owner.accessToken))
      .expect(403);
  });

  it('the platform can move a company to a plan with a discount just for it', async () => {
    const response = await request(harness.http)
      .post(`/api/v1/platform/tenants/${owner.tenantId}/subscription`)
      .set(auth(platform.accessToken))
      .send({ planCode: 'growth', status: 'active', discountPercent: 15, note: 'عرض خاص' })
      .expect(201);

    expect(response.body.data.planCode).toBe('growth');
    expect(Number(response.body.data.discountPercent)).toBe(15);
    expect(response.body.data.currentPeriodEnd).toBeTruthy();

    const billing = await tenantBilling(owner).expect(200);
    expect(billing.body.data.plan.code).toBe('growth');
    expect(billing.body.data.subscription.status).toBe('active');
    expect(Number(billing.body.data.subscription.discountPercent)).toBe(15);

    // back to the trial so the earlier assertions stay true for a re-run
    await request(harness.http)
      .post(`/api/v1/platform/tenants/${owner.tenantId}/subscription`)
      .set(auth(platform.accessToken))
      .send({ planCode: 'trial', status: 'trial' })
      .expect(201);
  });

  it('a fixed price for one company wins over the plan price', async () => {
    await request(harness.http)
      .post(`/api/v1/platform/tenants/${owner.tenantId}/subscription`)
      .set(auth(platform.accessToken))
      .send({ planCode: 'basic', status: 'active', priceOverride: 1999 })
      .expect(201);

    const billing = await tenantBilling(owner).expect(200);
    expect(billing.body.data.plan.code).toBe('basic');
    expect(Number(billing.body.data.subscription.priceOverride)).toBe(1999);

    await request(harness.http)
      .post(`/api/v1/platform/tenants/${owner.tenantId}/subscription`)
      .set(auth(platform.accessToken))
      .send({ planCode: 'trial', status: 'trial' })
      .expect(201);
  });

  it('rejects a plan with a negative price, a bad code or an unknown limit', async () => {
    await request(harness.http)
      .post('/api/v1/platform/plans')
      .set(auth(platform.accessToken))
      .send({ code: 'bad', name: 'سيء', priceMonthly: -1 })
      .expect(422);

    await request(harness.http)
      .post('/api/v1/platform/plans')
      .set(auth(platform.accessToken))
      .send({ code: 'Bad Code!', name: 'سيء', priceMonthly: 100 })
      .expect(422);

    await request(harness.http)
      .post('/api/v1/platform/plans')
      .set(auth(platform.accessToken))
      .send({
        code: `limits-${Date.now().toString().slice(-6)}`,
        name: 'حدود',
        priceMonthly: 100,
        limits: [{ key: 'rockets', limitValue: 1 }],
      })
      .expect(422);
  });

  it('rejects a discount outside 0..100 and an unknown plan', async () => {
    await request(harness.http)
      .post(`/api/v1/platform/tenants/${owner.tenantId}/subscription`)
      .set(auth(platform.accessToken))
      .send({ planCode: 'growth', discountPercent: 150 })
      .expect(422);

    await request(harness.http)
      .post(`/api/v1/platform/tenants/${owner.tenantId}/subscription`)
      .set(auth(platform.accessToken))
      .send({ planCode: 'nope' })
      .expect(422);
  });

  it('a company cannot change its own subscription', async () => {
    await request(harness.http)
      .post(`/api/v1/platform/tenants/${owner.tenantId}/subscription`)
      .set(auth(owner.accessToken))
      .send({ planCode: 'pro' })
      .expect(403);
  });
});

describe('subscription requests', () => {
  let harness: Harness;
  let owner: Session;
  let platform: Session;

  beforeAll(async () => {
    harness = await createHarness();
    owner = await signIn(harness.http, ACCOUNTS.owner);
    platform = await signIn(harness.http, ACCOUNTS.platform);
  });

  afterAll(async () => {
    await harness.close();
  });

  it('a company requests a plan and the platform sees it in the queue', async () => {
    const created = await request(harness.http)
      .post('/api/v1/billing/requests')
      .set(auth(owner.accessToken))
      .send({ planCode: 'growth', note: 'عايزين نجرب الأتمتة' })
      .expect(201);

    expect(created.body.data.status).toBe('pending');
    expect(created.body.data.planCode).toBe('growth');

    const queue = await request(harness.http)
      .get('/api/v1/platform/subscription-requests')
      .set(auth(platform.accessToken))
      .expect(200);
    const row = queue.body.data.find((item: any) => item.id === created.body.data.id);
    expect(row).toBeDefined();
    expect(row.tenantName).toBe('سكنا للعقارات');
    expect(row.planCode).toBe('growth');
    expect(Number(row.priceMonthly)).toBe(5000);
  });

  it('a second open request is refused until the first is answered', async () => {
    const response = await request(harness.http)
      .post('/api/v1/billing/requests')
      .set(auth(owner.accessToken))
      .send({ planCode: 'basic' })
      .expect(409);
    expect(response.body.error.code).toBe('CONFLICT');
  });

  it('only the platform can answer a request', async () => {
    const queue = await request(harness.http)
      .get('/api/v1/platform/subscription-requests')
      .set(auth(platform.accessToken))
      .expect(200);
    const id = queue.body.data[0].id;

    await request(harness.http)
      .post(`/api/v1/platform/subscription-requests/${id}/decision`)
      .set(auth(owner.accessToken))
      .send({ approve: true })
      .expect(403);
  });

  it('approval moves the company to the plan and is audited', async () => {
    const queue = await request(harness.http)
      .get('/api/v1/platform/subscription-requests')
      .set(auth(platform.accessToken))
      .expect(200);
    const id = queue.body.data[0].id;

    const decided = await request(harness.http)
      .post(`/api/v1/platform/subscription-requests/${id}/decision`)
      .set(auth(platform.accessToken))
      .send({ approve: true, note: 'اتفعّل' })
      .expect(201);
    expect(decided.body.data.status).toBe('approved');

    const billing = await request(harness.http)
      .get('/api/v1/billing')
      .set(auth(owner.accessToken))
      .expect(200);
    expect(billing.body.data.plan.code).toBe('growth');
    expect(billing.body.data.subscription.status).toBe('active');

    const audit = await request(harness.http)
      .get('/api/v1/audit-events?limit=100')
      .set(auth(owner.accessToken))
      .expect(200);
    expect(audit.body.data.some((row: any) => row.action === 'subscription.approved')).toBe(true);
  });

  it('a rejection leaves the plan untouched and closes the request', async () => {
    const created = await request(harness.http)
      .post('/api/v1/billing/requests')
      .set(auth(owner.accessToken))
      .send({ planCode: 'pro' })
      .expect(201);

    await request(harness.http)
      .post(`/api/v1/platform/subscription-requests/${created.body.data.id}/decision`)
      .set(auth(platform.accessToken))
      .send({ approve: false, note: 'مش دلوقتي' })
      .expect(201);

    const billing = await request(harness.http)
      .get('/api/v1/billing')
      .set(auth(owner.accessToken))
      .expect(200);
    expect(billing.body.data.plan.code).not.toBe('pro');

    await request(harness.http)
      .post(`/api/v1/platform/subscription-requests/${created.body.data.id}/decision`)
      .set(auth(platform.accessToken))
      .send({ approve: true })
      .expect(409);
  });

  it('sales and managers cannot request a plan', async () => {
    for (const email of [ACCOUNTS.manager, ACCOUNTS.sales]) {
      const session = await signIn(harness.http, email);
      await request(harness.http)
        .post('/api/v1/billing/requests')
        .set(auth(session.accessToken))
        .send({ planCode: 'basic' })
        .expect(403);
    }
  });

  it('rejects a request for a plan that does not exist', async () => {
    await request(harness.http)
      .post('/api/v1/billing/requests')
      .set(auth(owner.accessToken))
      .send({ planCode: 'no-such-plan' })
      .expect(422);
  });
});
