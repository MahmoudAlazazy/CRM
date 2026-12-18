import request from 'supertest';
import {
  ACCOUNTS,
  DEMO_TENANT,
  Harness,
  NILE_TENANT,
  Session,
  auth,
  createHarness,
  firstLead,
  signIn,
} from './helpers/harness';

/** A second company must not see, change or infer anything of the first. */
describe('tenant isolation', () => {
  let harness: Harness;
  let demo: Session;
  let nile: Session;
  let demoLeadId: string;

  beforeAll(async () => {
    harness = await createHarness();
    demo = await signIn(harness.http, ACCOUNTS.owner);
    nile = await signIn(harness.http, ACCOUNTS.nileOwner);
    demoLeadId = (await firstLead(harness.http, demo.accessToken)).id;
  });

  afterAll(async () => {
    await harness.close();
  });

  it('each session is bound to its own tenant', async () => {
    const demoMe = await request(harness.http).get('/api/v1/me').set(auth(demo.accessToken));
    const nileMe = await request(harness.http).get('/api/v1/me').set(auth(nile.accessToken));
    expect(demoMe.body.data.tenant.name).toBe(DEMO_TENANT);
    expect(nileMe.body.data.tenant.name).toBe(NILE_TENANT);
    expect(demoMe.body.data.tenant.id).not.toBe(nileMe.body.data.tenant.id);
  });

  it('the lead list never contains another company rows', async () => {
    const response = await request(harness.http)
      .get('/api/v1/leads?limit=100')
      .set(auth(nile.accessToken))
      .expect(200);
    expect(response.body.data.every((lead: any) => lead.id !== demoLeadId)).toBe(true);
  });

  it('reading another company lead by id is a 404, not a 403', async () => {
    const response = await request(harness.http)
      .get(`/api/v1/leads/${demoLeadId}`)
      .set(auth(nile.accessToken))
      .expect(404);
    expect(response.body.error.code).toBe('NOT_FOUND');
  });

  it('updating another company lead is refused', async () => {
    await request(harness.http)
      .patch(`/api/v1/leads/${demoLeadId}`)
      .set(auth(nile.accessToken))
      .send({ fullName: 'اسم مسروق' })
      .expect(404);
  });

  it('moving another company lead stage is refused', async () => {
    await request(harness.http)
      .post(`/api/v1/leads/${demoLeadId}/stage`)
      .set(auth(nile.accessToken))
      .send({ stageId: 'won' })
      .expect(404);
  });

  it('logging an activity on another company lead is refused', async () => {
    await request(harness.http)
      .post(`/api/v1/leads/${demoLeadId}/activities`)
      .set(auth(nile.accessToken))
      .send({ type: 'call' })
      .expect(404);
  });

  it('the pipeline list holds only that company pipelines', async () => {
    const demoPipelines = await request(harness.http)
      .get('/api/v1/pipelines')
      .set(auth(demo.accessToken))
      .expect(200);
    const nilePipelines = await request(harness.http)
      .get('/api/v1/pipelines')
      .set(auth(nile.accessToken))
      .expect(200);

    const demoIds = demoPipelines.body.data.map((row: any) => row.id);
    expect(nilePipelines.body.data.every((row: any) => !demoIds.includes(row.id))).toBe(true);
  });

  it('the team list holds only that company members', async () => {
    const demoTeam = await request(harness.http)
      .get('/api/v1/memberships?limit=100')
      .set(auth(demo.accessToken))
      .expect(200);
    const nileTeam = await request(harness.http)
      .get('/api/v1/memberships?limit=100')
      .set(auth(nile.accessToken))
      .expect(200);

    const demoEmails = demoTeam.body.data.map((row: any) => row.email ?? row.user?.email);
    expect(nileTeam.body.data.every((row: any) => !demoEmails.includes(row.email ?? row.user?.email))).toBe(
      true,
    );
  });

  it('the audit trail is per company', async () => {
    const nileAudit = await request(harness.http)
      .get('/api/v1/audit-events?limit=100')
      .set(auth(nile.accessToken))
      .expect(200);
    const demoAudit = await request(harness.http)
      .get('/api/v1/audit-events?limit=100')
      .set(auth(demo.accessToken))
      .expect(200);

    const demoIds = demoAudit.body.data.map((row: any) => row.id);
    expect(nileAudit.body.data.every((row: any) => !demoIds.includes(row.id))).toBe(true);
  });

  it('a membership of another company cannot be edited', async () => {
    const team = await request(harness.http)
      .get('/api/v1/memberships?limit=100')
      .set(auth(demo.accessToken))
      .expect(200);
    const demoMembershipId = team.body.data[0].id;

    await request(harness.http)
      .patch(`/api/v1/memberships/${demoMembershipId}`)
      .set(auth(nile.accessToken))
      .send({ jobTitle: 'محاولة' })
      .expect(404);
  });

  it('the same person in two companies keeps the role of the company they chose', async () => {
    const response = await request(harness.http)
      .post('/api/v1/auth/login')
      .send({ email: ACCOUNTS.nileOwner, password: 'Sakna1234!', tenantId: demo.tenantId })
      .expect(403);
    expect(response.body.error.code).toBe('FORBIDDEN');
  });
});
