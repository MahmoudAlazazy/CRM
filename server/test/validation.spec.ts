import request from 'supertest';
import { ACCOUNTS, Harness, auth, createHarness, signIn } from './helpers/harness';

/** Every write is validated before it reaches the database. */
describe('validation', () => {
  let harness: Harness;
  let token: string;
  let leadId: string;

  beforeAll(async () => {
    harness = await createHarness();
    token = (await signIn(harness.http, ACCOUNTS.owner)).accessToken;
    const list = await request(harness.http)
      .get('/api/v1/leads')
      .set(auth(token))
      .expect(200);
    leadId = list.body.data[0].id;
  });

  afterAll(async () => {
    await harness.close();
  });

  const createLead = (body: Record<string, unknown>) =>
    request(harness.http).post('/api/v1/leads').set(auth(token)).send(body);

  it('rejects a lead with no name and says which field', async () => {
    const response = await createLead({ phone: '01012345678' }).expect(422);
    expect(response.body.error.code).toBe('VALIDATION_FAILED');
    expect(response.body.error.fields.map((field: any) => field.field)).toContain('fullName');
  });

  it('rejects a one-letter name', async () => {
    const response = await createLead({ fullName: 'م', phone: '01012345678' }).expect(422);
    expect(response.body.error.fields.map((field: any) => field.field)).toContain('fullName');
  });

  it('rejects a phone that is not a phone', async () => {
    const response = await createLead({ fullName: 'عميل', phone: 'abc' }).expect(422);
    expect(response.body.error.fields.map((field: any) => field.field)).toContain('phone');
  });

  it('rejects an unknown source', async () => {
    const response = await createLead({
      fullName: 'عميل',
      phone: '01012345678',
      source: 'carrier-pigeon',
    }).expect(422);
    expect(response.body.error.fields.map((field: any) => field.field)).toContain('source');
  });

  it('rejects a negative budget', async () => {
    const response = await createLead({
      fullName: 'عميل',
      phone: '01012345678',
      budgetAmount: -5,
    }).expect(422);
    expect(response.body.error.fields.map((field: any) => field.field)).toContain('budgetAmount');
  });

  it('rejects a currency that is not ISO-4217', async () => {
    const response = await createLead({
      fullName: 'عميل',
      phone: '01012345678',
      budgetCurrency: 'egp',
    }).expect(422);
    expect(response.body.error.fields.map((field: any) => field.field)).toContain('budgetCurrency');
  });

  it('rejects an unknown unit type', async () => {
    const response = await createLead({
      fullName: 'عميل',
      phone: '01012345678',
      unitType: 'castle',
    }).expect(422);
    expect(response.body.error.fields.map((field: any) => field.field)).toContain('unitType');
  });

  it('refuses a stage that does not exist in this company', async () => {
    const response = await createLead({
      fullName: 'عميل',
      phone: '01012345678',
      stageId: '00000000-0000-4000-8000-000000000000',
    }).expect(404);
    expect(response.body.error.code).toBe('NOT_FOUND');
  });

  it('rejects an activity type that is not in the list', async () => {
    const response = await request(harness.http)
      .post(`/api/v1/leads/${leadId}/activities`)
      .set(auth(token))
      .send({ type: 'telepathy' })
      .expect(422);
    expect(response.body.error.fields.map((field: any) => field.field)).toContain('type');
  });

  it('rejects a page size over the maximum', async () => {
    const response = await request(harness.http)
      .get('/api/v1/leads?limit=500')
      .set(auth(token))
      .expect(422);
    expect(response.body.error.fields.map((field: any) => field.field)).toContain('limit');
  });

  it('rejects a page size of zero', async () => {
    const response = await request(harness.http)
      .get('/api/v1/leads?limit=0')
      .set(auth(token))
      .expect(422);
    expect(response.body.error.fields.map((field: any) => field.field)).toContain('limit');
  });

  it('rejects a sort field that is not allowed', async () => {
    const response = await request(harness.http)
      .get('/api/v1/leads?sort=passwordHash')
      .set(auth(token))
      .expect(422);
    expect(response.body.error.fields.map((field: any) => field.field)).toContain('sort');
  });

  it('rejects a cursor that was not produced by the server', async () => {
    const response = await request(harness.http)
      .get('/api/v1/leads?cursor=bm90LWEtY3Vyc29y')
      .set(auth(token))
      .expect(422);
    expect(response.body.error.fields.map((field: any) => field.field)).toContain('cursor');
  });

  it('rejects a malformed uuid in the path', async () => {
    const response = await request(harness.http)
      .get('/api/v1/leads/not-a-uuid')
      .set(auth(token))
      .expect(422);
    expect(response.body.error.code).toBe('VALIDATION_FAILED');
  });

  it('rejects an invitation with a bad email', async () => {
    const response = await request(harness.http)
      .post('/api/v1/memberships/invite')
      .set(auth(token))
      .send({ email: 'not-an-email', roleKey: 'sales' })
      .expect(422);
    expect(response.body.error.fields.map((field: any) => field.field)).toContain('email');
  });

  it('refuses an invitation to a role that does not exist', async () => {
    const response = await request(harness.http)
      .post('/api/v1/memberships/invite')
      .set(auth(token))
      .send({ email: `ghost-${Date.now()}@sakna.dev`, roleKey: 'emperor' })
      .expect(404);
    expect(response.body.error.code).toBe('NOT_FOUND');
  });

  it('flags a duplicate phone instead of silently creating a twin', async () => {
    const phone = `0109${Date.now().toString().slice(-7)}`;
    const first = await request(harness.http)
      .post('/api/v1/leads')
      .set(auth(token))
      .send({ fullName: 'أول مرة', phone })
      .expect(201);
    const existing = { body: { data: [first.body.data] } };

    const response = await request(harness.http)
      .post('/api/v1/leads')
      .set(auth(token))
      .send({ fullName: 'تكرار', phone })
      .expect(201);
    const candidates = response.body.data.duplicateCandidates;
    expect(candidates.length).toBeGreaterThan(0);
    expect(candidates.some((row: any) => row.id === existing.body.data[0].id)).toBe(true);
    expect(candidates.some((row: any) => row.id === response.body.data.id)).toBe(false);
  });

  it('rejects a field the contract does not define', async () => {
    const response = await request(harness.http)
      .patch(`/api/v1/leads/${leadId}`)
      .set(auth(token))
      .send({ fullName: 'اسم جديد', roleKey: 'company_owner' })
      .expect(422);
    expect(response.body.error.code).toBe('VALIDATION_FAILED');
  });

  it('an empty update is a no-op, not an error', async () => {
    const response = await request(harness.http)
      .patch(`/api/v1/leads/${leadId}`)
      .set(auth(token))
      .send({})
      .expect(200);
    expect(response.body.data.id).toBe(leadId);
  });

  it('rejects an organization name that is too short', async () => {
    const response = await request(harness.http)
      .patch('/api/v1/organization')
      .set(auth(token))
      .send({ name: 'x' })
      .expect(422);
    expect(response.body.error.fields.map((field: any) => field.field)).toContain('name');
  });
});
