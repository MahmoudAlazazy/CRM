import request from 'supertest';
import { ACCOUNTS, Harness, auth, createHarness, signIn } from './helpers/harness';

/** The list contract: cursor paging, filters, search and counts. */
describe('pagination and filters', () => {
  let harness: Harness;
  let token: string;

  beforeAll(async () => {
    harness = await createHarness();
    token = (await signIn(harness.http, ACCOUNTS.owner)).accessToken;
  });

  afterAll(async () => {
    await harness.close();
  });

  const list = (query: string) =>
    request(harness.http).get(`/api/v1/leads${query}`).set(auth(token));

  it('returns a page object next to the rows', async () => {
    const response = await list('').expect(200);
    expect(Array.isArray(response.body.data)).toBe(true);
    expect(response.body.page).toMatchObject({
      limit: expect.any(Number),
      hasMore: expect.any(Boolean),
    });
    expect(Object.keys(response.body.page)).toContain('nextCursor');
    expect(response.body.meta.requestId).toEqual(expect.any(String));
    expect(response.body.meta.tenantId).toEqual(expect.any(String));
  });

  it('respects the requested limit', async () => {
    const response = await list('?limit=3').expect(200);
    expect(response.body.data.length).toBe(3);
    expect(response.body.page.limit).toBe(3);
    expect(response.body.page.hasMore).toBe(true);
  });

  it('walks every row with the cursor without repeating one', async () => {
    const seen = new Set<string>();
    let cursor: string | null = null;
    let pages = 0;

    do {
      const query: string = `?limit=4${cursor ? `&cursor=${encodeURIComponent(cursor)}` : ''}`;
      const response = await list(query).expect(200);
      for (const row of response.body.data) {
        expect(seen.has(row.id)).toBe(false);
        seen.add(row.id);
      }
      cursor = response.body.page.nextCursor;
      pages += 1;
      expect(pages).toBeLessThan(20);
    } while (cursor);

    const all = await list('?limit=100').expect(200);
    expect(seen.size).toBe(all.body.data.length);
  });

  it('sorts descending when the field is prefixed with a minus', async () => {
    const response = await list('?sort=-createdAt&limit=5').expect(200);
    const dates = response.body.data.map((row: any) => new Date(row.createdAt).getTime());
    const sorted = [...dates].sort((a, b) => b - a);
    expect(dates).toEqual(sorted);
  });

  it('filters by stage', async () => {
    const response = await list('?stage=new&limit=100').expect(200);
    expect(response.body.data.length).toBeGreaterThan(0);
    expect(response.body.data.every((row: any) => row.stage.key === 'new')).toBe(true);
  });

  it('filters by status, so closed leads drop out of the open list', async () => {
    const open = await list('?status=open&limit=100').expect(200);
    expect(open.body.data.every((row: any) => row.status === 'open')).toBe(true);

    const lost = await list('?status=lost&limit=100').expect(200);
    expect(lost.body.data.every((row: any) => row.status === 'lost')).toBe(true);
    const openIds = open.body.data.map((row: any) => row.id);
    expect(lost.body.data.every((row: any) => !openIds.includes(row.id))).toBe(true);
  });

  it('filters by source', async () => {
    const response = await list('?source=whatsapp&limit=100').expect(200);
    expect(response.body.data.every((row: any) => row.source === 'whatsapp')).toBe(true);
  });

  it('filters by owner', async () => {
    const response = await list('?owner=me&limit=100').expect(200);
    expect(response.body.data.length).toBeGreaterThan(0);
    expect(response.body.data.every((row: any) => row.owner !== null)).toBe(true);
  });

  it('searches by name and by phone', async () => {
    const byName = await list('?q=سارة&limit=100').expect(200);
    expect(byName.body.data.some((row: any) => row.fullName.includes('سارة'))).toBe(true);

    const byPhone = await list('?q=0101234&limit=100').expect(200);
    expect(byPhone.body.data.length).toBeGreaterThan(0);
  });

  it('returns the total when it is asked for', async () => {
    const response = await list('?withCount=true&limit=5').expect(200);
    expect(response.body.page.total).toEqual(expect.any(Number));
    expect(response.body.page.total).toBeGreaterThanOrEqual(response.body.data.length);
  });

  it('finds duplicates by phone and by name', async () => {
    const phone = `0111${Date.now().toString().slice(-7)}`;
    const created = await request(harness.http)
      .post('/api/v1/leads')
      .set(auth(token))
      .send({ fullName: 'عميل التكرار', phone })
      .expect(201);
    const lead = created.body.data;

    const byPhone = await request(harness.http)
      .get(`/api/v1/leads/duplicates?phone=${encodeURIComponent(phone)}`)
      .set(auth(token))
      .expect(200);
    expect(byPhone.body.data.some((row: any) => row.id === lead.id)).toBe(true);

    const byName = await request(harness.http)
      .get(`/api/v1/leads/duplicates?name=${encodeURIComponent(lead.fullName)}`)
      .set(auth(token))
      .expect(200);
    expect(byName.body.data.some((row: any) => row.id === lead.id)).toBe(true);
  });

  it('the board counts every stage of the pipeline', async () => {
    const pipelines = await list('?limit=1');
    const pipelineId = pipelines.body.data[0].pipeline.id;
    const board = await request(harness.http)
      .get(`/api/v1/pipelines/${pipelineId}/board`)
      .set(auth(token))
      .expect(200);

    expect(board.body.data.columns.length).toBeGreaterThanOrEqual(6);
    const total = board.body.data.columns.reduce(
      (sum: number, column: any) => sum + column.total,
      0,
    );
    const all = await list('?limit=100').expect(200);
    expect(total).toBe(all.body.data.length);
  });
});
