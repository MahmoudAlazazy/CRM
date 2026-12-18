import { Injectable } from '@nestjs/common';
import { User } from '@prisma/client';
import { randomBytes } from 'crypto';
import { env } from '../../config/env';
import { AppError, ErrorCode } from '../../common/errors/app-error';
import { AuthContext } from '../../common/types/auth-context';
import { PrismaService } from '../../prisma/prisma.service';
import { TenantService } from '../../common/tenant/tenant.service';
import { AuditService } from '../audit/audit.service';
import { PasswordService } from './password.service';
import { IssuedTokens, TokenService } from './token.service';
import { AcceptInvitationDto, LoginDto } from './dto/auth.dto';

const MAX_FAILED_LOGINS = 5;
const LOCK_MINUTES = 15;

@Injectable()
export class AuthService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly tenant: TenantService,
    private readonly passwords: PasswordService,
    private readonly tokens: TokenService,
    private readonly audit: AuditService,
  ) {}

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
