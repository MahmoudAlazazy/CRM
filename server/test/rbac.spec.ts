import request from 'supertest';
import { ACCOUNTS, Harness, Session, auth, createHarness, firstLead, signIn } from './helpers/harness';

/**
 * The permission matrix from docs/PERMISSIONS_MATRIX.md, checked against the
 * running API: every role, every endpoint it may or may not reach.
 */
describe('role-based access', () => {
  let harness: Harness;
  let owner: Session;
  let manager: Session;
  let sales: Session;
  let assistant: Session;
  let platform: Session;
  let leadId: string;

  beforeAll(async () => {
    harness = await createHarness();
    owner = await signIn(harness.http, ACCOUNTS.owner);
    manager = await signIn(harness.http, ACCOUNTS.manager);
    sales = await signIn(harness.http, ACCOUNTS.sales);
    assistant = await signIn(harness.http, ACCOUNTS.assistant);
    platform = await signIn(harness.http, ACCOUNTS.platform);
    leadId = (await firstLead(harness.http, sales.accessToken)).id;
  });

  afterAll(async () => {
    await harness.close();
  });

  const call = (session: Session | null, method: 'get' | 'post' | 'patch', path: string) => {
    const builder = request(harness.http)[method](path);
    return session ? builder.set(auth(session.accessToken)) : builder;
  };

  const allowed = async (session: Session, method: 'get' | 'post' | 'patch', path: string) => {
    const response = await call(session, method, path);
    expect([200, 201, 204]).toContain(response.status);
    return response;
  };

  const forbidden = async (session: Session, method: 'get' | 'post' | 'patch', path: string) => {
    const response = await call(session, method, path);
    expect(response.status).toBe(403);
    expect(response.body.error.code).toBe('FORBIDDEN');
  };

  it('every company role reads the lead list; the platform owner cannot', async () => {
    for (const session of [owner, manager, sales, assistant]) {
      await allowed(session, 'get', '/api/v1/leads');
    }
    await forbidden(platform, 'get', '/api/v1/leads');
  });

  it('owner and team manager can create a lead', async () => {
    for (const session of [owner, manager]) {
      const response = await request(harness.http)
        .post('/api/v1/leads')
        .set(auth(session.accessToken))
        .send({ fullName: `عميل ${session.roleKey}`, phone: '01011112222' });
      expect(response.status).toBe(201);
      expect(response.body.data.reference).toMatch(/^L-\d+$/);
    }
  });

  it('sales and assistant cannot create a lead', async () => {
    for (const session of [sales, assistant]) {
      const response = await request(harness.http)
        .post('/api/v1/leads')
        .set(auth(session.accessToken))
        .send({ fullName: 'محاولة', phone: '01011113333' });
      expect(response.status).toBe(403);
    }
  });

  it('only conversations.assign can hand a lead to someone else', async () => {
    for (const session of [owner, manager]) {
      const response = await request(harness.http)
        .post(`/api/v1/leads/${leadId}/assign`)
        .set(auth(session.accessToken))
        .send({ ownerMembershipId: sales.membershipId });
      expect(response.status).toBe(201);
    }
    await forbidden(sales, 'post', `/api/v1/leads/${leadId}/assign`);
    await forbidden(assistant, 'post', `/api/v1/leads/${leadId}/assign`);
  });

  it('sales moves a lead stage; the assistant cannot', async () => {
    const moved = await request(harness.http)
      .post(`/api/v1/leads/${leadId}/stage`)
      .set(auth(sales.accessToken))
      .send({ stageId: 'viewing' });
    expect([200, 201]).toContain(moved.status);
    expect(moved.body.data.stage.key).toBe('viewing');

    await forbidden(assistant, 'post', `/api/v1/leads/${leadId}/stage`);
  });

  it('logging an activity needs leads.edit, so sales is refused', async () => {
    const response = await request(harness.http)
      .post(`/api/v1/leads/${leadId}/activities`)
      .set(auth(manager.accessToken))
      .send({ type: 'call', subject: 'متابعة' });
    expect(response.status).toBe(201);

    await forbidden(sales, 'post', `/api/v1/leads/${leadId}/activities`);
  });

  it('company settings belong to the owner and the team manager', async () => {
    await allowed(owner, 'get', '/api/v1/organization');
    await allowed(manager, 'get', '/api/v1/organization');
    await forbidden(sales, 'get', '/api/v1/organization');
    await forbidden(assistant, 'get', '/api/v1/organization');
    await forbidden(platform, 'get', '/api/v1/organization');
  });

  it('the team list needs staff.profile.view', async () => {
    await allowed(owner, 'get', '/api/v1/memberships');
    await allowed(manager, 'get', '/api/v1/memberships');
    await forbidden(sales, 'get', '/api/v1/memberships');
    await forbidden(assistant, 'get', '/api/v1/memberships');
  });

  it('roles and permissions belong to the owner alone', async () => {
    const response = await allowed(owner, 'get', '/api/v1/roles');
    expect(response.body.data.length).toBe(5);
    await forbidden(manager, 'get', '/api/v1/roles');
    await forbidden(sales, 'get', '/api/v1/roles');
  });

  it('the audit trail is readable by owner and manager only', async () => {
    await allowed(owner, 'get', '/api/v1/audit-events');
    await allowed(manager, 'get', '/api/v1/audit-events');
    await forbidden(sales, 'get', '/api/v1/audit-events');
    await forbidden(assistant, 'get', '/api/v1/audit-events');
  });

  it('inviting a member needs settings.manage', async () => {
    const response = await request(harness.http)
      .post('/api/v1/memberships/invite')
      .set(auth(manager.accessToken))
      .send({ email: `new-${Date.now()}@sakna.dev`, roleKey: 'sales' });
    expect([201, 409]).toContain(response.status);
    await forbidden(sales, 'post', '/api/v1/memberships/invite');
  });

  it('the pipeline board is open to the four company roles', async () => {
    for (const session of [owner, manager, sales, assistant]) {
      const list = await allowed(session, 'get', '/api/v1/pipelines');
      const pipelineId = list.body.data[0].id;
      await allowed(session, 'get', `/api/v1/pipelines/${pipelineId}/board`);
    }
    await forbidden(platform, 'get', '/api/v1/pipelines');
  });

  it('tasks follow today.view', async () => {
    for (const session of [owner, manager, sales, assistant]) {
      await allowed(session, 'get', '/api/v1/tasks');
    }
    await forbidden(platform, 'get', '/api/v1/tasks');
  });

  it('a request with no token is unauthenticated, never forbidden', async () => {
    const response = await request(harness.http).get('/api/v1/leads').expect(401);
    expect(response.body.error.code).toBe('UNAUTHENTICATED');
  });

  it('a token from a revoked session is refused', async () => {
    const throwaway = await signIn(harness.http, ACCOUNTS.manager);
    await request(harness.http)
      .post('/api/v1/auth/logout')
      .set(auth(throwaway.accessToken))
      .expect(200);
    const response = await request(harness.http)
      .get('/api/v1/leads')
      .set(auth(throwaway.accessToken))
      .expect(401);
    expect(response.body.error.code).toBe('TOKEN_REVOKED');
  });
});
