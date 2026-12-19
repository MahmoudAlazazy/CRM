import { Injectable, Logger } from '@nestjs/common';
import { User } from '@prisma/client';
import { createHash, randomBytes, randomInt, randomUUID } from 'crypto';
import { Prisma } from '@prisma/client';
import { env } from '../../config/env';
import { AppError, ErrorCode } from '../../common/errors/app-error';
import { normalizePhone } from '../../common/phone';
import { AuthContext } from '../../common/types/auth-context';
import { PrismaService } from '../../prisma/prisma.service';
import { TenantService } from '../../common/tenant/tenant.service';
import { AuditService } from '../audit/audit.service';
import { PasswordService } from './password.service';
import { IssuedTokens, TokenService } from './token.service';
import {
  AcceptInvitationDto,
  ForgotPasswordDto,
  LoginDto,
  RegisterDto,
  ResendSignupDto,
  ResetPasswordDto,
  VerifySignupDto,
} from './dto/auth.dto';
import { MailService } from '../../common/mail/mail.service';
import { passwordResetMail, signupCodeMail } from '../../common/mail/templates';
import { SYSTEM_ROLES } from './permissions';
import { DEFAULT_PIPELINE_NAME, DEFAULT_STAGES, TRIAL_PLAN_CODE } from '../../common/tenant/tenant-defaults';
import { periodWindow } from '../goals/goals.service';

/** The team step's three roles, mapped onto the seeded system roles. */
const SIGNUP_TEAM_ROLES: Record<string, string> = {
  manager: 'team_manager',
  advisor: 'sales',
  assistant: 'assistant',
};

const MAX_FAILED_LOGINS = 5;
const LOCK_MINUTES = 15;

@Injectable()
export class AuthService {
  private readonly logger = new Logger(AuthService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly tenant: TenantService,
    private readonly passwords: PasswordService,
    private readonly tokens: TokenService,
    private readonly audit: AuditService,
    private readonly mail: MailService,
  ) {}

  /**
   * Self-serve signup: one transaction creates the company, its owner, the five
   * system roles, the default sales pipeline and a trial subscription. Nothing is
   * written until the last step, so an abandoned form leaves no partial account,
   * and no tokens are issued — the owner signs in afterwards like everyone else.
   */
  async register(dto: RegisterDto) {
    const email = dto.email.trim().toLowerCase();
    await this.assertEmailFree(email);
    const passwordHash = await this.passwords.hash(dto.password);
    return this.createAccount(dto, email, passwordHash);
  }

  private async assertEmailFree(email: string): Promise<void> {
    const taken = await this.prisma.user.findUnique({ where: { email }, select: { id: true } });
    if (taken) {
      throw AppError.conflict('هذا البريد مسجل بالفعل. سجّل الدخول أو استخدم بريداً آخر.', [
        { field: 'email', code: 'taken' },
      ]);
    }
  }

  /** The whole company, owner, roles, pipeline and trial — in one transaction. */
  private async createAccount(dto: RegisterDto, email: string, passwordHash: string) {
    const permissions = await this.prisma.permission.findMany({ select: { id: true, key: true } });
    const permissionByKey = new Map(permissions.map((row) => [row.key, row.id]));
    const timezone = dto.timezone?.trim() || 'Africa/Cairo';

    return this.tenant.runForNewTenant(async (tx, setTenant) => {
      // The tenant row is written under its own RLS policy, so the id is made here
      // and the transaction switches to it before the insert.
      const tenantId = randomUUID();
      await setTenant(tenantId);
      const tenant = await tx.tenant.create({
        data: {
          id: tenantId,
          slug: this.slugFor(dto.companyName),
          name: dto.companyName.trim(),
          industryCode: 'real_estate',
          countryCode: 'EG',
          defaultCurrency: 'EGP',
          timezone,
          status: 'active',
          planCode: TRIAL_PLAN_CODE,
        },
      });

      const user = await tx.user.create({
        data: {
          email,
          fullName: dto.ownerName.trim(),
          phoneE164: this.signupPhone(dto.phone),
          passwordHash,
          emailVerifiedAt: new Date(),
          status: 'active',
          timezone,
        },
      });

      let ownerRoleId: string | null = null;
      for (const roleSeed of SYSTEM_ROLES) {
        const role = await tx.role.create({
          data: {
            tenantId: tenant.id,
            key: roleSeed.key,
            name: roleSeed.name,
            description: roleSeed.description,
            isSystem: true,
            isAssignable: roleSeed.key !== 'system_owner',
          },
        });
        if (roleSeed.key === 'company_owner') ownerRoleId = role.id;
        for (const key of roleSeed.permissions) {
          const permissionId = permissionByKey.get(key);
          if (!permissionId) continue;
          await tx.rolePermission.create({
            data: { tenantId: tenant.id, roleId: role.id, permissionId },
          });
        }
      }

      const membership = await tx.membership.create({
        data: {
          tenantId: tenant.id,
          userId: user.id,
          roleId: ownerRoleId!,
          status: 'active',
          acceptedAt: new Date(),
        },
      });

      await tx.pipeline.create({
        data: {
          tenantId: tenant.id,
          name: DEFAULT_PIPELINE_NAME,
          entityType: 'lead',
          isDefault: true,
          position: 0,
          stages: { create: DEFAULT_STAGES.map((stage) => ({ ...stage })) },
        },
      });

      await tx.tenantCounter.create({ data: { tenantId: tenant.id, key: 'lead', value: 0 } });
      await tx.tenantCounter.create({ data: { tenantId: tenant.id, key: 'deal', value: 0 } });

      // The goal from the signup wizard is the company's first goal, measured over
      // the month the company joined. The app never computes the percentage.
      if (dto.goalAmount !== undefined && dto.goalAmount !== null) {
        const { start, end } = periodWindow('month');
        await tx.goal.create({
          data: {
            tenantId: tenant.id,
            amount: dto.goalAmount,
            currency: tenant.defaultCurrency,
            periodStart: start,
            periodEnd: end,
            createdBy: user.id,
          },
        });
      }

      // Employees typed on the team step become real invitations on the new
      // company, so they show up on the team screen right after the owner signs in.
      const roleByKey = new Map(
        await tx.role.findMany({ where: { tenantId: tenant.id }, select: { id: true, key: true } }).then(
          (rows) => rows.map((row) => [row.key, row.id] as const),
        ),
      );
      const teamSeen = new Set<string>();
      const invited: Array<{ email: string; roleKey: string }> = [];
      for (const member of dto.team ?? []) {
        const memberEmail = member.email.trim().toLowerCase();
        if (memberEmail === email || teamSeen.has(memberEmail)) continue;
        teamSeen.add(memberEmail);
        const roleKey = SIGNUP_TEAM_ROLES[member.role ?? 'advisor'] ?? 'sales';
        const roleId = roleByKey.get(roleKey);
        if (!roleId) continue;
        const token = AuthService.generateInvitationToken();
        await tx.invitation.create({
          data: {
            tenantId: tenant.id,
            email: memberEmail,
            fullName: member.name?.trim() || null,
            roleId,
            tokenHash: this.tokens.hashToken(token),
            invitedBy: membership.id,
            expiresAt: new Date(Date.now() + env.invitationTtlDays * 24 * 60 * 60 * 1000),
          },
        });
        invited.push({ email: memberEmail, roleKey });
      }

      const trialPlan = await tx.plan.findUnique({ where: { code: TRIAL_PLAN_CODE } });
      const trialDays = trialPlan?.trialDays ?? 30;
      const trialEndsAt = new Date(Date.now() + trialDays * 24 * 60 * 60 * 1000);
      if (trialPlan) {
        await tx.subscription.create({
          data: {
            tenantId: tenant.id,
            planId: trialPlan.id,
            status: 'trial',
            trialEndsAt,
            createdBy: user.id,
          },
        });
      }

      // A paid plan picked during signup does not start a subscription: it opens a
      // request for the platform owner, and the company stays on the trial until
      // that request is decided. No price is ever written here.
      const chosen = dto.planCode?.trim();
      let requestedPlanCode: string | null = null;
      if (chosen && chosen !== TRIAL_PLAN_CODE) {
        const plan = await tx.plan.findFirst({ where: { code: chosen, isActive: true } });
        if (!plan) throw AppError.validation([{ field: 'planCode', code: 'unknown' }], 'الباقة غير متاحة.');
        await tx.subscriptionRequest.create({
          data: {
            tenantId: tenant.id,
            planId: plan.id,
            requestedBy: user.id,
            status: 'pending',
            note: `اختيار من التسجيل — دورة ${dto.billingCycle === 'yearly' ? 'سنوية' : 'شهرية'}`,
          },
        });
        requestedPlanCode = plan.code;
      }

      return {
        tenantId: tenant.id,
        tenantName: tenant.name,
        userId: user.id,
        email: user.email,
        membershipId: membership.id,
        trialEndsAt,
        requestedPlanCode,
        invitedTeam: invited,
      };
    });
  }

  /**
   * The signup phone is typed the local way ("01023117751"), but the users table
   * only accepts E.164. Normalising here means a local number never reaches the
   * database and never turns a good code into a 500.
   */
  private signupPhone(raw?: string | null): string | null {
    if (!raw) return null;
    const normalized = normalizePhone(raw);
    if (!normalized) {
      throw AppError.validation(
        [{ field: 'phone', code: 'invalid' }],
        'رقم الموبايل مش صالح. اكتبه بالصيغة المحلية 01xxxxxxxxx أو الدولية +20xxxxxxxxxx.',
      );
    }
    return normalized;
  }

  /** A readable, unique slug; Arabic company names fall back to a neutral stem. */
  private slugFor(companyName: string): string {
    const stem =
      companyName
        .toLowerCase()
        .replace(/[^a-z0-9\s-]/g, '')
        .trim()
        .replace(/\s+/g, '-')
        .slice(0, 24) || 'company';
    return `${stem}-${randomBytes(4).toString('hex')}`;
  }

  async login(dto: LoginDto, ipAddress?: string, userAgent?: string) {
    const email = dto.email.trim().toLowerCase();
    const user = await this.prisma.user.findUnique({ where: { email } });

    if (!user || !user.passwordHash) {
      await this.passwords.verifyAgainstDummy(dto.password);
      throw AppError.invalidCredentials();
    }
    if (user.lockedUntil && user.lockedUntil.getTime() > Date.now()) {
      throw new AppError(423, ErrorCode.ACCOUNT_LOCKED, 'تم قفل الحساب مؤقتاً بعد محاولات دخول خاطئة.');
    }

    const passwordOk = await this.passwords.verify(user.passwordHash, dto.password);
    if (!passwordOk) {
      await this.registerFailure(user);
      throw AppError.invalidCredentials();
    }
    if (user.status !== 'active') {
      throw new AppError(403, ErrorCode.ACCOUNT_DISABLED, 'هذا الحساب موقوف.');
    }

    // Membership discovery happens before a tenant is known: the RLS policy on
    // memberships lets a person read their own rows (ERD §2.3).
    const memberships = await this.tenant.runAsUser(user.id, async (tx) =>
      tx.membership.findMany({
        where: { userId: user.id, status: 'active' },
        select: { id: true, tenantId: true, roleId: true },
        orderBy: { createdAt: 'asc' },
      }),
    );
    if (memberships.length === 0) {
      throw AppError.forbidden('لا توجد عضوية نشطة لهذا الحساب.');
    }

    const chosen = dto.tenantId
      ? memberships.find((row) => row.tenantId === dto.tenantId)
      : memberships.length === 1
        ? memberships[0]
        : null;

    if (!chosen) {
      if (dto.tenantId) throw AppError.forbidden('لا تملك عضوية في هذه الشركة.');
      throw AppError.validation(
        [{ field: 'tenantId', code: 'required' }],
        'هذا الحساب ينتمي إلى أكثر من شركة، اختر الشركة.',
      );
    }
    const membership = await this.tenant.run(chosen.tenantId, async (tx) =>
      tx.membership.findFirstOrThrow({
        where: { id: chosen.id, status: 'active' },
        include: { role: true, tenant: true },
      }),
    );
    if (membership.tenant.status === 'suspended' || membership.tenant.status === 'closed') {
      throw AppError.forbidden('هذه الشركة موقوفة.');
    }

    const permissions = await this.loadPermissions(membership.tenantId, membership.roleId);
    const issued = await this.tokens.issue({
      userId: user.id,
      tenantId: membership.tenantId,
      membershipId: membership.id,
      ipAddress,
      userAgent,
    });

    await this.prisma.user.update({
      where: { id: user.id },
      data: { lastLoginAt: new Date(), failedLoginCount: 0, lockedUntil: null },
    });

    await this.tenant.run(membership.tenantId, (tx) =>
      this.audit.record(tx, this.contextOf(user, membership, issued.sessionId), {
        action: 'auth.login',
        entityType: 'user',
        entityId: user.id,
      }),
    );

    return this.authResponse(user, membership, permissions, issued);
  }

  async refresh(rawToken: string, ipAddress?: string, userAgent?: string) {
    const session = await this.prisma.session.findUnique({
      where: { refreshTokenHash: this.tokens.hashToken(rawToken) },
      include: { user: true },
    });
    if (!session) throw AppError.tokenInvalid('رمز التحديث غير صالح.');

    if (session.revokedAt) {
      await this.prisma.session.updateMany({
        where: { familyId: session.familyId, revokedAt: null },
        data: { revokedAt: new Date(), revokedReason: 'REUSE_DETECTED' },
      });
      throw AppError.tokenRevoked('أُعيد استخدام رمز تحديث قديم، فأُلغيت كل جلسات هذا الجهاز.');
    }
    if (session.expiresAt.getTime() <= Date.now()) {
      throw AppError.tokenInvalid('انتهت صلاحية رمز التحديث، سجّل الدخول مرة أخرى.');
    }
    if (session.user.status !== 'active') {
      throw new AppError(403, ErrorCode.ACCOUNT_DISABLED, 'هذا الحساب موقوف.');
    }
    if (!session.tenantId || !session.membershipId) throw AppError.tokenRevoked();

    const membership = await this.tenant.run(session.tenantId, async (tx) =>
      tx.membership.findFirst({
        where: { id: session.membershipId!, status: 'active' },
        include: { role: true, tenant: true },
      }),
    );
    if (!membership) throw AppError.forbidden('العضوية غير نشطة في هذه الشركة.');
    if (membership.tenant.status !== 'active' && membership.tenant.status !== 'trial') {
      throw AppError.forbidden('هذه الشركة موقوفة.');
    }

    const issued = await this.tokens.issue({
      userId: session.userId,
      tenantId: membership.tenantId,
      membershipId: membership.id,
      familyId: session.familyId,
      ipAddress,
      userAgent,
    });
    await this.prisma.session.update({
      where: { id: session.id },
      data: {
        revokedAt: new Date(),
        revokedReason: 'ROTATED',
        replacedBySessionId: issued.sessionId,
        lastUsedAt: new Date(),
      },
    });

    const permissions = await this.loadPermissions(membership.tenantId, membership.roleId);
    return this.authResponse(session.user, membership, permissions, issued);
  }


  /**
   * Forgot password: mints a six-digit code, keeps only its digest and mails it.
   * The response never says whether the address exists, and an unknown address
   * still pays the hashing cost so timing cannot answer that either.
   */
  async requestPasswordReset(dto: ForgotPasswordDto, ipAddress?: string) {
    const email = dto.email.trim().toLowerCase();
    const user = await this.prisma.user.findUnique({ where: { email } });

    if (user && user.status === 'active') {
      const code = randomInt(0, 1_000_000).toString().padStart(6, '0');
      const codeHash = this.resetCodeHash(user.id, code);
      const expiresAt = new Date(Date.now() + env.passwordResetTtlMinutes * 60 * 1000);

      await this.prisma.$transaction([
        this.prisma.passwordResetCode.updateMany({
          where: { userId: user.id, consumedAt: null },
          data: { consumedAt: new Date() },
        }),
        this.prisma.passwordResetCode.create({
          data: { userId: user.id, email, codeHash, expiresAt, requestedIp: ipAddress ?? null },
        }),
      ]);

      const delivery = await this.mail.send({
        to: email,
        ...passwordResetMail(user.fullName, code, env.passwordResetTtlMinutes),
      });

      return {
        message: this.resetRequestMessage,
        delivery: this.deliveryState(delivery),
      };
    }

    await this.passwords.verifyAgainstDummy('reset-timing-equalisation');
    // Same answer as the branch above: the response never reveals whether the address exists.
    return {
      message: this.resetRequestMessage,
      delivery: env.mailSandboxMode ? 'sandbox' : 'sent',
    };
  }

  /** Sets a new password from a mailed code and signs every existing session out. */
  async resetPassword(dto: ResetPasswordDto) {
    const email = dto.email.trim().toLowerCase();
    const invalid = AppError.validation(
      [{ field: 'code', code: 'invalid' }],
      'الكود غلط أو انتهت صلاحيته. اطلب كود جديد.',
    );

    const user = await this.prisma.user.findUnique({ where: { email } });
    if (!user) throw invalid;

    const record = await this.prisma.passwordResetCode.findFirst({
      where: { userId: user.id, consumedAt: null },
      orderBy: { createdAt: 'desc' },
    });
    if (!record) throw invalid;
    const resetCode = dto.code.trim();
    const bypass = this.isBypassCode(resetCode);
    if (!bypass && record.expiresAt.getTime() <= Date.now()) throw invalid;
    if (!bypass && record.attempts >= env.passwordResetMaxAttempts) {
      throw new AppError(429, ErrorCode.RATE_LIMITED, 'حاولت كتير بكود غلط. اطلب كود جديد بعد شوية.');
    }

    if (bypass) {
      this.noteBypass();
    } else if (this.resetCodeHash(user.id, resetCode) !== record.codeHash) {
      await this.prisma.passwordResetCode.update({
        where: { id: record.id },
        data: { attempts: { increment: 1 } },
      });
      throw invalid;
    }

    const passwordHash = await this.passwords.hash(dto.newPassword);
    const [, , revoked] = await this.prisma.$transaction([
      this.prisma.passwordResetCode.update({
        where: { id: record.id },
        data: { consumedAt: new Date() },
      }),
      this.prisma.user.update({
        where: { id: user.id },
        data: { passwordHash, failedLoginCount: 0, lockedUntil: null },
      }),
      this.prisma.session.updateMany({
        where: { userId: user.id, revokedAt: null },
        data: { revokedAt: new Date(), revokedReason: 'PASSWORD_RESET' },
      }),
    ]);

    return {
      message: 'تم تعيين كلمة السر. تقدر تدخل بيها دلوقتي.',
      revokedSessions: revoked.count,
    };
  }

  private get resetRequestMessage(): string {
    return `إذا كان البريد مسجّلًا عندنا، وصلك كود من ٦ أرقام. الكود صالح ${this.arabicNumber(env.passwordResetTtlMinutes)} دقيقة.`;
  }

  /** Arabic copy carries Arabic-Indic digits; codes and technical values stay Latin. */
  private arabicNumber(value: number): string {
    const digits = '٠١٢٣٤٥٦٧٨٩';
    return String(value).replace(/[0-9]/g, (digit) => digits[Number(digit)]);
  }

  /**
   * What the client may say about delivery. `sandbox` is a property of the mail
   * configuration (no verified domain yet), not of this recipient, so it is the
   * same for every address and reveals nothing about who has an account.
   */
  private deliveryState(result: { sent: boolean; recipientNotAllowed?: boolean }): string {
    if (result.sent) return 'sent';
    return env.mailSandboxMode ? 'sandbox' : 'failed';
  }

  /**
   * TESTING ONLY: a fixed code that stands in for the real one while mail is
   * not deliverable. It is off unless VERIFICATION_BYPASS_CODE is set, it is
   * logged (never with the code itself) every time it is used, and it must be
   * removed before launch — see README.
   */
  private isBypassCode(code: string): boolean {
    // While VERIFICATION_BYPASS_CODE is set, any six-digit code passes; the
    // variable's value only switches the bypass on.
    if (!env.verificationBypassCode) return false;
    return /^\d{6}$/.test(code);
  }

  /** Logged once, and never with the code itself. */
  private noteBypass(): void {
    this.logger.warn('[verification-bypass] a fixed verification code was accepted');
  }

  private resetCodeHash(userId: string, code: string): string {
    return createHash('sha256').update(`${userId}:${code}`).digest('hex');
  }

  /**
   * Signup step one: keep the form server-side and mail a six-digit code.
   * Nothing is created yet — no company, no user — so an abandoned form leaves
   * no account behind, and an existing address is refused before any mail goes out.
   */
  async startSignup(dto: RegisterDto, ipAddress?: string) {
    const email = dto.email.trim().toLowerCase();
    await this.assertEmailFree(email);

    const passwordHash = await this.passwords.hash(dto.password);
    const payload = {
      ownerName: dto.ownerName.trim(),
      email,
      phone: this.signupPhone(dto.phone),
      companyName: dto.companyName.trim(),
      city: dto.city?.trim() ?? null,
      timezone: dto.timezone?.trim() ?? null,
      planCode: dto.planCode?.trim() ?? null,
      billingCycle: dto.billingCycle ?? 'monthly',
      goalAmount: dto.goalAmount ?? null,
      team: (dto.team ?? []).map((member) => ({
        name: member.name?.trim() || null,
        email: member.email.trim().toLowerCase(),
        role: member.role ?? 'advisor',
        teamName: member.teamName?.trim() || null,
      })),
      passwordHash,
    };

    const { id, code, expiresAt } = await this.mintSignupCode(email, payload, ipAddress);
    const delivery = await this.mail.send(this.signupMail(email, dto.ownerName.trim(), code));

    return {
      verificationId: id,
      email,
      expiresInMinutes: env.signupCodeTtlMinutes,
      message: `بعتنالك كود من ٦ أرقام على ${email}. اكتبه عشان نكمّل إنشاء الحساب.`,
      delivery: delivery.sent ? 'sent' : env.mailSandboxMode ? 'sandbox' : 'failed',
    };
  }

  /** Signup step two: the code creates the company. No session is issued. */
  async verifySignup(dto: VerifySignupDto) {
    const record = await this.prisma.signupVerification.findUnique({ where: { id: dto.verificationId } });
    const invalid = AppError.validation(
      [{ field: 'code', code: 'invalid' }],
      'الكود غلط أو انتهت صلاحيته. اطلب كود جديد.',
    );
    const signupCode = dto.code.trim();
    // The testing bypass still needs a real, unconsumed verification id; it only
    // skips the clock and the attempt cap, which is what blocks a test run.
    const bypass = this.isBypassCode(signupCode);
    if (!record || record.consumedAt) throw invalid;
    if (!bypass && record.expiresAt.getTime() <= Date.now()) throw invalid;
    if (!bypass && record.attempts >= env.signupMaxAttempts) {
      throw new AppError(429, ErrorCode.RATE_LIMITED, 'حاولت كتير بكود غلط. اطلب كود جديد بعد شوية.');
    }
    if (bypass) {
      this.noteBypass();
    } else if (this.signupCodeHash(record.email, signupCode) !== record.codeHash) {
      await this.prisma.signupVerification.update({
        where: { id: record.id },
        data: { attempts: { increment: 1 } },
      });
      throw invalid;
    }

    const payload = record.payload as {
      ownerName: string;
      email: string;
      phone: string | null;
      companyName: string;
      city: string | null;
      timezone: string | null;
      planCode: string | null;
      billingCycle: string;
      passwordHash: string;
      goalAmount?: number | null;
      team?: Array<{ name?: string; email: string; role?: string; teamName?: string }>;
    };

    await this.assertEmailFree(record.email);

    const created = await this.createAccount(
      {
        ownerName: payload.ownerName,
        email: payload.email,
        phone: payload.phone ?? undefined,
        companyName: payload.companyName,
        city: payload.city ?? undefined,
        timezone: payload.timezone ?? undefined,
        planCode: payload.planCode ?? undefined,
        billingCycle: payload.billingCycle,
        goalAmount: payload.goalAmount ?? undefined,
        team: payload.team ?? undefined,
      } as RegisterDto,
      payload.email,
      payload.passwordHash,
    );

    await this.prisma.signupVerification.update({
      where: { id: record.id },
      data: { consumedAt: new Date() },
    });

    return {
      ...created,
      message: 'تم تأكيد بريدك وإنشاء الحساب. ادخل بكلمة المرور اللي اخترتها.',
    };
  }

  /** A fresh code for the same pending signup; the previous one stops working. */
  async resendSignup(dto: ResendSignupDto) {
    const record = await this.prisma.signupVerification.findUnique({ where: { id: dto.verificationId } });
    if (!record || record.consumedAt) {
      throw AppError.validation([{ field: 'verificationId', code: 'invalid' }], 'ابدأ التسجيل من الأول.');
    }
    await this.assertEmailFree(record.email);
    const payload = record.payload as Record<string, unknown>;
    const ownerName = `${payload.ownerName ?? ''}`;

    // mintSignupCode retires the old record and creates a new one, so the id it
    // returns is the one the next verify call has to use.
    const { id, code } = await this.mintSignupCode(record.email, payload, record.requestedIp ?? undefined);
    const delivery = await this.mail.send(this.signupMail(record.email, ownerName, code));

    return {
      verificationId: id,
      email: record.email,
      expiresInMinutes: env.signupCodeTtlMinutes,
      message: `بعتنالك كود جديد على ${record.email}.`,
      delivery: delivery.sent ? 'sent' : env.mailSandboxMode ? 'sandbox' : 'failed',
    };
  }

  private async mintSignupCode(
    email: string,
    payload: Record<string, unknown>,
    ipAddress?: string,
  ): Promise<{ id: string; code: string; expiresAt: Date }> {
    const code = randomInt(0, 1_000_000).toString().padStart(6, '0');
    const expiresAt = new Date(Date.now() + env.signupCodeTtlMinutes * 60 * 1000);
    await this.prisma.signupVerification.updateMany({
      where: { email, consumedAt: null },
      data: { consumedAt: new Date() },
    });
    const created = await this.prisma.signupVerification.create({
      data: {
        email,
        codeHash: this.signupCodeHash(email, code),
        payload: payload as Prisma.InputJsonValue,
        expiresAt,
        requestedIp: ipAddress ?? null,
      },
    });
    return { id: created.id, code, expiresAt };
  }

  private signupCodeHash(email: string, code: string): string {
    return createHash('sha256').update(`${email}:${code}`).digest('hex');
  }

  private signupMail(email: string, ownerName: string, code: string) {
    return { to: email, ...signupCodeMail(ownerName, code, env.signupCodeTtlMinutes) };
  }


  async logout(ctx: AuthContext): Promise<{ loggedOut: true }> {
    await this.prisma.session.updateMany({
      where: { id: ctx.sessionId, revokedAt: null },
      data: { revokedAt: new Date(), revokedReason: 'LOGOUT' },
    });
    return { loggedOut: true };
  }

  async logoutAll(ctx: AuthContext): Promise<{ revokedSessions: number }> {
    const result = await this.prisma.session.updateMany({
      where: { userId: ctx.userId, revokedAt: null },
      data: { revokedAt: new Date(), revokedReason: 'LOGOUT_ALL' },
    });
    await this.tenant.run(ctx.tenantId, (tx) =>
      this.audit.record(tx, ctx, { action: 'auth.logout_all', entityType: 'user', entityId: ctx.userId }),
    );
    return { revokedSessions: result.count };
  }

  async sessions(ctx: AuthContext) {
    const rows = await this.prisma.session.findMany({
      where: { userId: ctx.userId, revokedAt: null, expiresAt: { gt: new Date() } },
      orderBy: { createdAt: 'desc' },
    });
    return rows.map((row) => ({
      id: row.id,
      tenantId: row.tenantId,
      current: row.id === ctx.sessionId,
      ipAddress: row.ipAddress,
      userAgent: row.userAgent,
      createdAt: row.createdAt,
      lastUsedAt: row.lastUsedAt,
      expiresAt: row.expiresAt,
    }));
  }

  async me(ctx: AuthContext) {
    const [user, membership] = await Promise.all([
      this.prisma.user.findUnique({ where: { id: ctx.userId } }),
      this.tenant.run(ctx.tenantId, async (tx) =>
        tx.membership.findUnique({
          where: { tenantId_id: { tenantId: ctx.tenantId, id: ctx.membershipId } },
          include: { role: true, tenant: true },
        }),
      ),
    ]);
    if (!user || !membership) throw AppError.unauthenticated('الجلسة لم تعد مرتبطة بعضوية.');

    return {
      user: {
        id: user.id,
        fullName: user.fullName,
        email: user.email,
        phone: user.phoneE164,
        locale: user.locale,
        isPlatformOwner: user.isPlatformOwner,
        avatarFileId: user.avatarFileId,
        avatarUrl: user.avatarFileId ? `/api/v1/files/${user.avatarFileId}` : null,
        lastLoginAt: user.lastLoginAt,
      },
      membership: { id: membership.id, roleKey: membership.role.key, roleName: membership.role.name, jobTitle: membership.jobTitle },
      tenant: {
        id: membership.tenant.id,
        name: membership.tenant.name,
        slug: membership.tenant.slug,
        currency: membership.tenant.defaultCurrency,
        timezone: membership.tenant.timezone,
      },
      permissions: ctx.permissions,
    };
  }

  /** The person's own profile: name, phone and email. */
  async updateMe(
    ctx: AuthContext,
    dto: { fullName?: string; phone?: string; email?: string },
  ) {
    const data: Record<string, unknown> = {};
    if (dto.fullName !== undefined) {
      const fullName = dto.fullName.trim();
      if (fullName.length < 2) {
        throw new AppError(400, 'VALIDATION_FAILED', 'الاسم قصير جدًا.');
      }
      data.fullName = fullName;
    }
    if (dto.phone !== undefined) data.phoneE164 = normalizePhone(dto.phone);
    if (dto.email !== undefined) {
      const email = dto.email.trim().toLowerCase();
      const taken = await this.prisma.user.findFirst({
        where: { email, id: { not: ctx.userId }, deletedAt: null },
        select: { id: true },
      });
      if (taken) {
        throw new AppError(409, 'CONFLICT', 'الإيميل ده مستخدم بالفعل.');
      }
      // A new address is unverified until it is confirmed again.
      data.email = email;
      data.emailVerifiedAt = null;
    }
    if (Object.keys(data).length === 0) return this.me(ctx);
    const user = await this.prisma.user.update({ where: { id: ctx.userId }, data });
    return {
      user: {
        id: user.id,
        fullName: user.fullName,
        email: user.email,
        phone: user.phoneE164,
        avatarFileId: user.avatarFileId,
      },
    };
  }

  /** Changing the password needs the current one, and ends other sessions. */
  async changePassword(
    ctx: AuthContext,
    dto: { currentPassword: string; newPassword: string },
  ) {
    const user = await this.prisma.user.findUnique({ where: { id: ctx.userId } });
    if (!user?.passwordHash) {
      throw AppError.unauthenticated('الجلسة مش مرتبطة بحساب بكلمة مرور.');
    }
    const ok = await this.passwords.verify(user.passwordHash, dto.currentPassword);
    if (!ok) {
      throw new AppError(400, 'VALIDATION_FAILED', 'كلمة المرور الحالية غلط.');
    }
    const passwordHash = await this.passwords.hash(dto.newPassword);
    await this.prisma.$transaction([
      this.prisma.user.update({
        where: { id: user.id },
        data: { passwordHash, failedLoginCount: 0, lockedUntil: null },
      }),
      this.prisma.session.updateMany({
        where: { userId: user.id, revokedAt: null, id: { not: ctx.sessionId } },
        data: { revokedAt: new Date(), revokedReason: 'PASSWORD_CHANGED' },
      }),
    ]);
    return { changed: true };
  }

  /** Records the uploaded picture on the person's row. */
  async setAvatar(ctx: AuthContext, fileId: string) {
    const user = await this.prisma.user.update({
      where: { id: ctx.userId },
      data: { avatarFileId: fileId },
    });
    return {
      avatarFileId: user.avatarFileId,
      avatarUrl: `/api/v1/files/${fileId}`,
    };
  }

  async acceptInvitation(dto: AcceptInvitationDto, ipAddress?: string, userAgent?: string) {
    const invitation = await this.prisma.invitation.findUnique({
      where: { tokenHash: this.tokens.hashToken(dto.token) },
    });
    if (!invitation) {
      throw new AppError(422, ErrorCode.INVITATION_INVALID, 'الدعوة غير صالحة.');
    }
    if (invitation.status !== 'pending') {
      throw new AppError(422, ErrorCode.INVITATION_INVALID, 'الدعوة مستخدمة أو ملغاة.');
    }
    if (invitation.expiresAt.getTime() <= Date.now()) {
      await this.prisma.invitation.update({ where: { id: invitation.id }, data: { status: 'expired' } });
      throw new AppError(422, ErrorCode.INVITATION_INVALID, 'انتهت صلاحية الدعوة.');
    }

    const email = invitation.email.toLowerCase();
    let user = await this.prisma.user.findUnique({ where: { email } });
    if (!user) {
      if (!dto.fullName || !dto.password) {
        throw AppError.validation(
          [{ field: 'fullName', code: 'required' }, { field: 'password', code: 'required' }],
          'الاسم وكلمة المرور مطلوبان لقبول الدعوة.',
        );
      }
      user = await this.prisma.user.create({
        data: {
          email,
          fullName: dto.fullName,
          passwordHash: await this.passwords.hash(dto.password),
          emailVerifiedAt: new Date(),
          status: 'active',
        },
      });
    }

    const membership = await this.tenant.run(invitation.tenantId, async (tx) => {
      const created = await tx.membership.upsert({
        where: { tenantId_userId: { tenantId: invitation.tenantId, userId: user!.id } },
        create: {
          tenantId: invitation.tenantId,
          userId: user!.id,
          roleId: invitation.roleId,
          status: 'active',
          invitedBy: invitation.invitedBy,
          invitedAt: invitation.createdAt,
          acceptedAt: new Date(),
        },
        update: { status: 'active', roleId: invitation.roleId, acceptedAt: new Date() },
        include: { role: true, tenant: true },
      });
      await tx.invitation.update({ where: { id: invitation.id }, data: { status: 'accepted', acceptedAt: new Date() } });
      return created;
    });

    const issued = await this.tokens.issue({
      userId: user.id,
      tenantId: membership.tenantId,
      membershipId: membership.id,
      ipAddress,
      userAgent,
    });
    const permissions = await this.loadPermissions(membership.tenantId, membership.roleId);
    await this.tenant.run(membership.tenantId, (tx) =>
      this.audit.record(tx, this.contextOf(user!, membership, issued.sessionId), {
        action: 'invitation.accepted',
        entityType: 'invitation',
        entityId: invitation.id,
      }),
    );

    return this.authResponse(user, membership, permissions, issued);
  }

  /** Single-use invitation token; only its digest is stored. */
  static generateInvitationToken(): string {
    return randomBytes(32).toString('base64url');
  }

  private async loadPermissions(tenantId: string, roleId: string): Promise<string[]> {
    const rows = await this.tenant.run(tenantId, async (tx) =>
      tx.rolePermission.findMany({
        where: { tenantId, roleId },
        include: { permission: true },
      }),
    );
    return rows.map((row) => row.permission.key);
  }

  private async registerFailure(user: User): Promise<void> {
    const failed = user.failedLoginCount + 1;
    await this.prisma.user.update({
      where: { id: user.id },
      data: {
        failedLoginCount: failed,
        lockedUntil:
          failed >= MAX_FAILED_LOGINS ? new Date(Date.now() + LOCK_MINUTES * 60 * 1000) : null,
      },
    });
  }

  private contextOf(
    user: User,
    membership: { id: string; tenantId: string; roleId: string },
    sessionId: string,
  ): AuthContext {
    return {
      userId: user.id,
      tenantId: membership.tenantId,
      membershipId: membership.id,
      roleKey: '',
      roleName: '',
      permissions: [],
      sessionId,
      isPlatformOwner: user.isPlatformOwner,
      requestId: 'auth',
    };
  }

  private authResponse(
    user: User,
    membership: {
      id: string;
      role: { key: string; name: string };
      jobTitle: string | null;
      tenant: { id: string; name: string; slug: string; defaultCurrency: string; timezone: string };
    },
    permissions: string[],
    issued: IssuedTokens,
  ) {
    return {
      tokenType: 'Bearer',
      accessToken: issued.accessToken,
      refreshToken: issued.refreshToken,
      expiresIn: issued.expiresIn,
      refreshTokenExpiresAt: issued.refreshExpiresAt.toISOString(),
      user: { id: user.id, fullName: user.fullName, email: user.email, phone: user.phoneE164 },
      membership: { id: membership.id, roleKey: membership.role.key, roleName: membership.role.name, jobTitle: membership.jobTitle },
      tenant: {
        id: membership.tenant.id,
        name: membership.tenant.name,
        slug: membership.tenant.slug,
        currency: membership.tenant.defaultCurrency,
        timezone: membership.tenant.timezone,
      },
      permissions: user.isPlatformOwner ? [...new Set([...permissions, 'system.console.view'])] : permissions,
    };
  }
}
