import request from 'supertest';
import { ACCOUNTS, Harness, Session, auth, createHarness, signIn } from './helpers/harness';

/**
 * Team invitations: an invite is a seven-day token bound to one email and one
 * role, it can be cancelled or resent, and only a live one lets a person in.
 */
describe('invitations', () => {
  let harness: Harness;
  let owner: Session;
  const stamp = Date.now().toString(36);
  const emails: string[] = [];

  const mail = (suffix: string) => {
    const email = `invitee-${stamp}-${suffix}@example.com`;
    emails.push(email);
    return email;
  };

  beforeAll(async () => {
    harness = await createHarness();
    owner = await signIn(harness.http, ACCOUNTS.owner);
  });

  afterAll(async () => {
    for (const email of emails) {
      const user = await harness.prisma.user.findUnique({ where: { email } });
      if (user) {
        await harness.prisma.membership.deleteMany({ where: { userId: user.id } });
        await harness.prisma.session.deleteMany({ where: { userId: user.id } });
        await harness.prisma.user.delete({ where: { id: user.id } });
      }
      await harness.prisma.invitation.deleteMany({ where: { email } });
    }
    await harness.close();
  });

  const invite = (email: string, roleKey = 'sales') =>
    request(harness.http)
      .post('/api/v1/memberships/invite')
      .set(auth(owner.accessToken))
      .send({ email, roleKey });

  const accept = (token: string, body: Record<string, string>) =>
    request(harness.http).post('/api/v1/auth/accept-invitation').send({ token, ...body });

  it('creates a seven-day invitation that shows up as pending', async () => {
    const email = mail('a');
    const response = await invite(email).expect(201);
    const data = response.body.data;

    expect(data.invitationToken).toBeTruthy();
    expect(data.status).toBe('pending');
    const days = Math.round((new Date(data.expiresAt).getTime() - Date.now()) / 86_400_000);
    expect(days).toBeGreaterThanOrEqual(6);

    const list = await request(harness.http)
      .get('/api/v1/memberships/invitations')
      .set(auth(owner.accessToken))
      .expect(200);
    const row = list.body.data.find((item: any) => item.email === email);
    expect(row).toBeTruthy();
    expect(row.roleKey).toBe('sales');
  });

  it('refuses a second pending invitation for the same email', async () => {
    const email = mail('b');
    await invite(email).expect(201);
    const again = await invite(email).expect(409);
    expect(again.body.error.code).toBe('CONFLICT');
  });

  it('accepting creates the member with the invited role and lets them sign in', async () => {
    const email = mail('c');
    const created = await invite(email, 'assistant').expect(201);

    const accepted = await accept(created.body.data.invitationToken, {
      fullName: 'ندى سمير',
      password: 'Nile2026pass1',
    }).expect(200);
    expect(accepted.body.data.membership.roleKey).toBe('assistant');
    expect(accepted.body.data.accessToken).toBeTruthy();

    const session = await signIn(harness.http, email, 'Nile2026pass1');
    expect(session.roleKey).toBe('assistant');
    expect(session.tenantId).toBe(owner.tenantId);

    const reused = await accept(created.body.data.invitationToken, {
      fullName: 'ندى سمير',
      password: 'Nile2026pass1',
    }).expect(422);
    expect(reused.body.error.code).toBe('INVITATION_INVALID');
  });

  it('a revoked invitation stops working and leaves the pending list', async () => {
    const email = mail('d');
    const created = await invite(email).expect(201);
    const id = created.body.data.id;

    await request(harness.http)
      .delete(`/api/v1/memberships/invitations/${id}`)
      .set(auth(owner.accessToken))
      .expect(200);

    const list = await request(harness.http)
      .get('/api/v1/memberships/invitations')
      .set(auth(owner.accessToken))
      .expect(200);
    expect(list.body.data.some((item: any) => item.id === id)).toBe(false);

    const refused = await accept(created.body.data.invitationToken, {
      fullName: 'محمد',
      password: 'Nile2026pass1',
    }).expect(422);
    expect(refused.body.error.code).toBe('INVITATION_INVALID');

    const user = await harness.prisma.user.findUnique({ where: { email } });
    expect(user).toBeNull();
  });

  it('resending issues a new token and kills the old link', async () => {
    const email = mail('e');
    const created = await invite(email).expect(201);

    const resent = await request(harness.http)
      .post(`/api/v1/memberships/invitations/${created.body.data.id}/resend`)
      .set(auth(owner.accessToken))
      .expect(200);
    const fresh = resent.body.data.invitationToken;
    expect(fresh).toBeTruthy();
    expect(fresh).not.toBe(created.body.data.invitationToken);

    await accept(created.body.data.invitationToken, {
      fullName: 'سامي',
      password: 'Nile2026pass1',
    }).expect(422);

    const accepted = await accept(fresh, {
      fullName: 'سامي',
      password: 'Nile2026pass1',
    }).expect(200);
    expect(accepted.body.data.membership.roleKey).toBe('sales');
  });

  it('an expired invitation is refused and marked expired', async () => {
    const email = mail('f');
    const created = await invite(email).expect(201);

    await harness.prisma.invitation.update({
      where: { id: created.body.data.id },
      data: { expiresAt: new Date(Date.now() - 60_000) },
    });

    const refused = await accept(created.body.data.invitationToken, {
      fullName: 'هشام',
      password: 'Nile2026pass1',
    }).expect(422);
    expect(refused.body.error.code).toBe('INVITATION_INVALID');

    const row = await harness.prisma.invitation.findUniqueOrThrow({ where: { id: created.body.data.id } });
    expect(row.status).toBe('expired');

    const list = await request(harness.http)
      .get('/api/v1/memberships/invitations')
      .set(auth(owner.accessToken))
      .expect(200);
    expect(list.body.data.some((item: any) => item.email === email)).toBe(false);
  });
});
