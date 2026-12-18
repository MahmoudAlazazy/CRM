import { createHash } from 'crypto';
import request from 'supertest';
import { MailService } from '../src/common/mail/mail.service';
import { Harness, auth, createHarness, signIn } from './helpers/harness';

/**
 * Forgot / reset password. What these tests protect: the request never says
 * whether an address exists, only a digest of the code is stored, a code works
 * once and expires, wrong guesses are counted, and a reset signs out every
 * session that was open before it.
 */
describe('password reset', () => {
  let harness: Harness;
  let mail: MailService;
  const stamp = Date.now().toString(36);
  const email = `reset-${stamp}@example.com`;
  const originalPassword = 'Reset1234!';
  const newPassword = 'Second1234!';

  const codeOf = (index: number): string => {
    const message = mail.outbox[index];
    const match = message.text.match(/[0-9]{6}/);
    if (!match) throw new Error('the reset mail carries no six-digit code');
    return match[0];
  };

  const lastCode = (): string => codeOf(mail.outbox.length - 1);

  beforeAll(async () => {
    harness = await createHarness();
    mail = harness.app.get(MailService);

    await request(harness.http)
      .post('/api/v1/auth/register')
      .send({
        ownerName: 'صاحب الإعادة',
        email,
        password: originalPassword,
        companyName: `شركة الإعادة ${stamp}`,
      })
      .expect(201);
  });

  afterAll(async () => {
    const user = await harness.prisma.user.findUnique({ where: { email } });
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
      await harness.prisma.passwordResetCode.deleteMany({ where: { userId: user.id } });
      await harness.prisma.session.deleteMany({ where: { userId: user.id } });
      await harness.prisma.user.deleteMany({ where: { id: user.id } });
    }
    await harness.close();
  });

  it('answers an unknown address exactly like a known one and mails nothing', async () => {
    const before = mail.outbox.length;
    const unknown = await request(harness.http)
      .post('/api/v1/auth/forgot-password')
      .send({ email: `nobody-${stamp}@example.com` })
      .expect(200);

    const known = await request(harness.http)
      .post('/api/v1/auth/forgot-password')
      .send({ email })
      .expect(200);

    expect(unknown.body.data.message).toEqual(known.body.data.message);
    expect(mail.outbox.length).toBe(before + 1);
    expect(mail.outbox[mail.outbox.length - 1].to).toBe(email);
  });

  it('mails six digits and keeps only their digest', async () => {
    const user = await harness.prisma.user.findUniqueOrThrow({ where: { email } });
    const code = lastCode();
    expect(code).toMatch(/^[0-9]{6}$/);

    const record = await harness.prisma.passwordResetCode.findFirstOrThrow({
      where: { userId: user.id, consumedAt: null },
      orderBy: { createdAt: 'desc' },
    });
    expect(record.codeHash).toBe(
      createHash('sha256').update(`${user.id}:${code}`).digest('hex'),
    );
    expect(record.codeHash).not.toContain(code);
    const minutes = (record.expiresAt.getTime() - Date.now()) / 60000;
    expect(minutes).toBeGreaterThan(28);
    expect(minutes).toBeLessThanOrEqual(30);
  });

  it('refuses a wrong code and counts the attempt', async () => {
    const user = await harness.prisma.user.findUniqueOrThrow({ where: { email } });
    const wrong = lastCode() === '000000' ? '111111' : '000000';

    await request(harness.http)
      .post('/api/v1/auth/reset-password')
      .send({ email, code: wrong, newPassword })
      .expect(422);

    const record = await harness.prisma.passwordResetCode.findFirstOrThrow({
      where: { userId: user.id, consumedAt: null },
      orderBy: { createdAt: 'desc' },
    });
    expect(record.attempts).toBe(1);
  });

  it('refuses an expired code', async () => {
    const user = await harness.prisma.user.findUniqueOrThrow({ where: { email } });
    const code = '246810';
    await harness.prisma.passwordResetCode.updateMany({
      where: { userId: user.id, consumedAt: null },
      data: { consumedAt: new Date() },
    });
    await harness.prisma.passwordResetCode.create({
      data: {
        userId: user.id,
        email,
        codeHash: createHash('sha256').update(`${user.id}:${code}`).digest('hex'),
        expiresAt: new Date(Date.now() - 60_000),
      },
    });

    await request(harness.http)
      .post('/api/v1/auth/reset-password')
      .send({ email, code, newPassword })
      .expect(422);
  });

  it('locks the code after too many wrong guesses', async () => {
    await request(harness.http).post('/api/v1/auth/forgot-password').send({ email }).expect(200);
    const user = await harness.prisma.user.findUniqueOrThrow({ where: { email } });
    await harness.prisma.passwordResetCode.updateMany({
      where: { userId: user.id, consumedAt: null },
      data: { attempts: 5 },
    });
    const code = lastCode();

    const response = await request(harness.http)
      .post('/api/v1/auth/reset-password')
      .send({ email, code, newPassword })
      .expect(429);
    expect(response.body.error.code).toBe('RATE_LIMITED');
  });

  it('sets the new password from the mailed code and signs every session out', async () => {
    const session = await signIn(harness.http, email, originalPassword);

    await request(harness.http).post('/api/v1/auth/forgot-password').send({ email }).expect(200);
    const code = lastCode();

    const response = await request(harness.http)
      .post('/api/v1/auth/reset-password')
      .send({ email, code, newPassword })
      .expect(200);
    expect(response.body.data.revokedSessions).toBeGreaterThanOrEqual(1);

    await request(harness.http)
      .post('/api/v1/auth/login')
      .send({ email, password: originalPassword })
      .expect(401);

    const fresh = await signIn(harness.http, email, newPassword);
    expect(fresh.accessToken).toEqual(expect.any(String));

    await request(harness.http)
      .post('/api/v1/auth/refresh')
      .send({ refreshToken: session.refreshToken })
      .expect(401);

    await request(harness.http)
      .get('/api/v1/auth/sessions')
      .set(auth(session.accessToken))
      .expect(401);
  });

  it('will not accept the same code twice', async () => {
    await request(harness.http).post('/api/v1/auth/forgot-password').send({ email }).expect(200);
    const code = lastCode();
    const thirdPassword = 'Third1234!';

    await request(harness.http)
      .post('/api/v1/auth/reset-password')
      .send({ email, code, newPassword: thirdPassword })
      .expect(200);

    await request(harness.http)
      .post('/api/v1/auth/reset-password')
      .send({ email, code, newPassword })
      .expect(422);
  });

  it('rejects a code that is not six digits', async () => {
    const response = await request(harness.http)
      .post('/api/v1/auth/reset-password')
      .send({ email, code: '12ab', newPassword })
      .expect(422);
    expect(response.body.error.code).toBe('VALIDATION_FAILED');
  });
});
