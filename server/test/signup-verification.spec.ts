import request from 'supertest';
import { MailService } from '../src/common/mail/mail.service';
import { Harness, createHarness, signIn } from './helpers/harness';

/**
 * Signup with an emailed code: nothing exists until the code comes back, the
 * form is kept server-side with the password already hashed, the code expires,
 * works once, is limited to a handful of guesses, and a fresh code replaces the
 * previous one.
 */
describe('signup verification', () => {
  let harness: Harness;
  let mail: MailService;
  const stamp = Date.now().toString(36);
  const email = `signup-${stamp}@example.com`;
  const password = 'Signup1234!';

  const payload = (address: string, company: string) => ({
    ownerName: 'صاحب التسجيل',
    email: address,
    password,
    companyName: company,
  });

  const codeOf = (index: number): string => {
    const match = mail.outbox[index].text.match(/[0-9]{6}/);
    if (!match) throw new Error('the signup mail carries no six-digit code');
    return match[0];
  };

  const cleanup = async (address: string) => {
    const user = await harness.prisma.user.findUnique({ where: { email: address } });
    if (user) {
      const memberships = await harness.prisma.membership.findMany({ where: { userId: user.id } });
      for (const membership of memberships) {
        await harness.prisma.auditEvent.deleteMany({ where: { tenantId: membership.tenantId } });
        await harness.prisma.subscriptionRequest.deleteMany({ where: { tenantId: membership.tenantId } });
        await harness.prisma.subscription.deleteMany({ where: { tenantId: membership.tenantId } });
        await harness.prisma.rolePermission.deleteMany({ where: { tenantId: membership.tenantId } });
        await harness.prisma.membership.delete({ where: { id: membership.id } });
        await harness.prisma.pipeline.deleteMany({ where: { tenantId: membership.tenantId } });
        await harness.prisma.tenantCounter.deleteMany({ where: { tenantId: membership.tenantId } });
        await harness.prisma.role.deleteMany({ where: { tenantId: membership.tenantId } });
        await harness.prisma.tenant.deleteMany({ where: { id: membership.tenantId } });
      }
      await harness.prisma.session.deleteMany({ where: { userId: user.id } });
      await harness.prisma.user.deleteMany({ where: { id: user.id } });
    }
    await harness.prisma.signupVerification.deleteMany({ where: { email: address } });
  };

  beforeAll(async () => {
    harness = await createHarness();
    mail = harness.app.get(MailService);
  });

  afterAll(async () => {
    await cleanup(email);
    await cleanup(`taken-${stamp}@example.com`);
    await harness.close();
  });

  it('mails a code and creates nothing yet', async () => {
    const response = await request(harness.http)
      .post('/api/v1/auth/register/start')
      .send(payload(email, `شركة الكود ${stamp}`))
      .expect(201);

    const body = response.body.data;
    expect(body.verificationId).toEqual(expect.any(String));
    expect(body.expiresInMinutes).toBe(10);
    expect(body.delivery).toEqual(expect.any(String));

    const user = await harness.prisma.user.findUnique({ where: { email } });
    expect(user).toBeNull();

    const record = await harness.prisma.signupVerification.findUniqueOrThrow({
      where: { id: body.verificationId },
    });
    const stored = record.payload as Record<string, unknown>;
    expect(JSON.stringify(stored)).not.toContain(password);
    expect(stored.passwordHash).toEqual(expect.any(String));
    expect(mail.outbox[mail.outbox.length - 1].to).toBe(email);
  });

  it('refuses an address that already has an account and mails nothing', async () => {
    const before = mail.outbox.length;
    await request(harness.http)
      .post('/api/v1/auth/register/start')
      .send(payload('sales@sakna.dev', `شركة مكررة ${stamp}`))
      .expect(409);
    expect(mail.outbox.length).toBe(before);
  });

  it('refuses a wrong code and counts the attempt', async () => {
    const started = await request(harness.http)
      .post('/api/v1/auth/register/start')
      .send(payload(email, `شركة الكود ${stamp}`))
      .expect(201);
    const id = started.body.data.verificationId as string;
    const real = codeOf(mail.outbox.length - 1);
    const wrong = real === '000000' ? '111111' : '000000';

    await request(harness.http)
      .post('/api/v1/auth/register/verify')
      .send({ verificationId: id, code: wrong })
      .expect(422);

    const record = await harness.prisma.signupVerification.findUniqueOrThrow({ where: { id } });
    expect(record.attempts).toBe(1);
  });

  it('creates the account from the code, then signs in without a session', async () => {
    const started = await request(harness.http)
      .post('/api/v1/auth/register/start')
      .send(payload(email, `شركة الكود ${stamp}`))
      .expect(201);
    const id = started.body.data.verificationId as string;
    const code = codeOf(mail.outbox.length - 1);

    const verified = await request(harness.http)
      .post('/api/v1/auth/register/verify')
      .send({ verificationId: id, code })
      .expect(200);

    expect(verified.body.data.email).toBe(email);
    expect(verified.body.data.accessToken).toBeUndefined();
    expect(verified.body.data.refreshToken).toBeUndefined();

    const user = await harness.prisma.user.findUniqueOrThrow({ where: { email } });
    expect(user.emailVerifiedAt).not.toBeNull();

    const session = await signIn(harness.http, email, password);
    expect(session.roleKey).toBe('company_owner');

    await request(harness.http)
      .post('/api/v1/auth/register/verify')
      .send({ verificationId: id, code })
      .expect(422);
  });

  it('refuses an expired code', async () => {
    const other = `expired-${stamp}@example.com`;
    const started = await request(harness.http)
      .post('/api/v1/auth/register/start')
      .send(payload(other, `شركة منتهية ${stamp}`))
      .expect(201);
    const id = started.body.data.verificationId as string;
    await harness.prisma.signupVerification.update({
      where: { id },
      data: { expiresAt: new Date(Date.now() - 60_000) },
    });

    await request(harness.http)
      .post('/api/v1/auth/register/verify')
      .send({ verificationId: id, code: codeOf(mail.outbox.length - 1) })
      .expect(422);

    await harness.prisma.signupVerification.deleteMany({ where: { email: other } });
  });

  it('replaces the previous code when a new one is asked for', async () => {
    const other = `resend-${stamp}@example.com`;
    const started = await request(harness.http)
      .post('/api/v1/auth/register/start')
      .send(payload(other, `شركة إعادة ${stamp}`))
      .expect(201);
    const id = started.body.data.verificationId as string;
    const firstCode = codeOf(mail.outbox.length - 1);

    await request(harness.http)
      .post('/api/v1/auth/register/resend')
      .send({ verificationId: id })
      .expect(200);
    const secondCode = codeOf(mail.outbox.length - 1);
    expect(secondCode).toEqual(expect.any(String));

    await request(harness.http)
      .post('/api/v1/auth/register/verify')
      .send({ verificationId: id, code: firstCode })
      .expect(422);

    await harness.prisma.signupVerification.deleteMany({ where: { email: other } });
  });

  it('locks the code after too many wrong guesses', async () => {
    const other = `locked-${stamp}@example.com`;
    const started = await request(harness.http)
      .post('/api/v1/auth/register/start')
      .send(payload(other, `شركة مقفولة ${stamp}`))
      .expect(201);
    const id = started.body.data.verificationId as string;
    await harness.prisma.signupVerification.update({
      where: { id },
      data: { attempts: 5 },
    });

    const response = await request(harness.http)
      .post('/api/v1/auth/register/verify')
      .send({ verificationId: id, code: codeOf(mail.outbox.length - 1) })
      .expect(429);
    expect(response.body.error.code).toBe('RATE_LIMITED');

    await harness.prisma.signupVerification.deleteMany({ where: { email: other } });
  });
});
