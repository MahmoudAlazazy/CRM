import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { AppError } from '../../common/errors/app-error';
import { AuthContext } from '../../common/types/auth-context';
import { TenantService, TenantTx } from '../../common/tenant/tenant.service';
import { AuditService } from '../audit/audit.service';
import { AuthService } from '../auth/auth.service';
import { TokenService } from '../auth/token.service';
import { env } from '../../config/env';
import { MailService } from '../../common/mail/mail.service';

@Injectable()
export class MembershipsService {
  constructor(
    private readonly tenant: TenantService,
    private readonly audit: AuditService,
    private readonly tokens: TokenService,
    private readonly mail: MailService,
  ) {}

  async list(ctx: AuthContext, query: { roleKey?: string; status?: string; q?: string; limit: number }) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const where: Prisma.MembershipWhereInput = {
        tenantId: ctx.tenantId,
        ...(query.status ? { status: query.status } : {}),
        ...(query.roleKey ? { role: { key: query.roleKey } } : {}),
        ...(query.q
          ? {
              user: {
                OR: [
                  { fullName: { contains: query.q, mode: 'insensitive' } },
                  { email: { contains: query.q, mode: 'insensitive' } },
                ],
              },
            }
          : {}),
      };
      const rows = await tx.membership.findMany({
        where,
        include: { user: true, role: true },
        orderBy: { createdAt: 'asc' },
        take: query.limit,
      });
      const total = await tx.membership.count({ where });
      // People added during signup are invitations until they accept; the team
      // screen shows them as "دعوة مبعوتة" rather than hiding them.
      const pending = await tx.invitation.findMany({
        where: { status: 'pending' },
        orderBy: { createdAt: 'asc' },
        take: query.limit,
      });
      const roleIds = Array.from(new Set(pending.map((row) => row.roleId)));
      const roles = roleIds.length
        ? await tx.role.findMany({ where: { id: { in: roleIds } }, select: { id: true, key: true, name: true } })
        : [];
      const roleById = new Map(roles.map((role) => [role.id, role]));
      const invitations = pending.map((row) => {
        const role = roleById.get(row.roleId);
        return {
          id: row.id,
          status: 'invited',
          jobTitle: null,
          role: { key: role?.key ?? '', name: role?.name ?? '' },
          user: {
            id: row.id,
            fullName: row.fullName ?? row.email,
            email: row.email,
            phone: null,
            status: 'invited',
          },
          createdAt: row.createdAt,
          acceptedAt: null,
          lastSeenAt: null,
        };
      });
      return {
        data: [...rows.map((row) => this.serialize(row)), ...invitations],
        page: {
          limit: query.limit,
          nextCursor: null,
          hasMore: rows.length + invitations.length === query.limit,
          total: total + invitations.length,
        },
      };
    });
  }

  async invite(ctx: AuthContext, input: { email: string; roleKey: string; jobTitle?: string }) {
    const result = await this.tenant.run(ctx.tenantId, async (tx) => {
      const role = await tx.role.findFirst({ where: { tenantId: ctx.tenantId, key: input.roleKey } });
      if (!role) throw AppError.notFound('الدور غير موجود.');
      this.assertCanGrant(ctx, role.key, role.isAssignable);
      if (role.key === 'company_owner') {
        const owners = await tx.membership.count({
          where: { tenantId: ctx.tenantId, role: { key: 'company_owner' }, status: 'active' },
        });
        if (owners > 0) throw AppError.conflict('الشركة لها مالك واحد فقط.');
      }

      const email = input.email.trim().toLowerCase();
      const existing = await tx.membership.findFirst({
        where: { tenantId: ctx.tenantId, user: { email }, status: { not: 'removed' } },
      });
      if (existing) throw AppError.conflict('هذا البريد عضو بالفعل في الشركة.');

      const pending = await tx.invitation.findFirst({
        where: { tenantId: ctx.tenantId, email, status: 'pending' },
      });
      if (pending) throw AppError.conflict('توجد دعوة معلّقة لهذا البريد.');

      const token = AuthService.generateInvitationToken();
      const invitation = await tx.invitation.create({
        data: {
          tenantId: ctx.tenantId,
          email,
          roleId: role.id,
          tokenHash: this.tokens.hashToken(token),
          invitedBy: ctx.membershipId,
          expiresAt: new Date(Date.now() + env.invitationTtlDays * 24 * 60 * 60 * 1000),
        },
      });
      await this.audit.record(tx, ctx, {
        action: 'membership.invite',
        entityType: 'invitation',
        entityId: invitation.id,
        after: { email, roleKey: role.key },
      });
      const tenant = await tx.tenant.findFirstOrThrow({
        where: { id: ctx.tenantId },
        select: { name: true },
      });
      return {
        id: invitation.id,
        email: invitation.email,
        roleKey: role.key,
        status: invitation.status,
        expiresAt: invitation.expiresAt,
        // Mailed to the invitee; also returned once so the owner can hand it over.
        invitationToken: token,
        tenantName: tenant.name,
      };
    });

    const mail = await this.sendInvitationMail(
      result.email,
      result.invitationToken,
      result.roleKey,
      result.tenantName,
    );
    const { tenantName: _tenantName, ...rest } = result;
    return { ...rest, mailSent: mail.sent };
  }

  /** Pending invitations, newest first: who was invited, to what, and until when. */
  async listInvitations(ctx: AuthContext) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const rows = await tx.invitation.findMany({
        where: { tenantId: ctx.tenantId, status: 'pending' },
        orderBy: { createdAt: 'desc' },
      });
      const roles = await tx.role.findMany({ where: { tenantId: ctx.tenantId } });
      const roleKey = new Map(roles.map((role) => [role.id, role.key]));
      const now = Date.now();
      return rows.map((row) => ({
        id: row.id,
        email: row.email,
        roleKey: roleKey.get(row.roleId) ?? null,
        status: row.expiresAt.getTime() <= now ? 'expired' : row.status,
        expiresAt: row.expiresAt,
        createdAt: row.createdAt,
      }));
    });
  }

  /** Cancels a pending invitation: the link stops working immediately. */
  async revokeInvitation(ctx: AuthContext, invitationId: string) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const invitation = await tx.invitation.findFirst({
        where: { id: invitationId, tenantId: ctx.tenantId },
      });
      if (!invitation) throw AppError.notFound('الدعوة غير موجودة.');
      if (invitation.status !== 'pending') {
        throw AppError.conflict('هذه الدعوة لم تعد معلّقة.');
      }
      const updated = await tx.invitation.update({
        where: { id: invitation.id },
        data: { status: 'revoked' },
      });
      await this.audit.record(tx, ctx, {
        action: 'membership.invite.revoke',
        entityType: 'invitation',
        entityId: invitation.id,
        before: { email: invitation.email, status: invitation.status },
        after: { status: 'revoked' },
      });
      return { id: updated.id, email: updated.email, status: updated.status };
    });
  }

  /** Issues a fresh token and seven more days; the previous link stops working. */
  async resendInvitation(ctx: AuthContext, invitationId: string) {
    const result = await this.tenant.run(ctx.tenantId, async (tx) => {
      const invitation = await tx.invitation.findFirst({
        where: { id: invitationId, tenantId: ctx.tenantId },
      });
      if (!invitation) throw AppError.notFound('الدعوة غير موجودة.');
      if (invitation.status === 'accepted') {
        throw AppError.conflict('هذه الدعوة مقبولة بالفعل.');
      }
      const role = await tx.role.findFirst({ where: { tenantId: ctx.tenantId, id: invitation.roleId } });

      const token = AuthService.generateInvitationToken();
      const updated = await tx.invitation.update({
        where: { id: invitation.id },
        data: {
          tokenHash: this.tokens.hashToken(token),
          status: 'pending',
          expiresAt: new Date(Date.now() + env.invitationTtlDays * 24 * 60 * 60 * 1000),
        },
      });
      await this.audit.record(tx, ctx, {
        action: 'membership.invite.resend',
        entityType: 'invitation',
        entityId: invitation.id,
        after: { email: invitation.email },
      });
      const tenant = await tx.tenant.findFirstOrThrow({
        where: { id: ctx.tenantId },
        select: { name: true },
      });
      return {
        id: updated.id,
        email: updated.email,
        roleKey: role?.key ?? null,
        status: updated.status,
        expiresAt: updated.expiresAt,
        invitationToken: token,
        tenantName: tenant.name,
      };
    });

    const mail = await this.sendInvitationMail(
      result.email,
      result.invitationToken,
      result.roleKey,
      result.tenantName,
    );
    const { tenantName: _tenantName, ...rest } = result;
    return { ...rest, mailSent: mail.sent };
  }

  /** The invitation mail: one link that opens the app on the accept screen. */
  private async sendInvitationMail(
    email: string,
    token: string,
    roleKey: string | null,
    tenantName: string,
  ) {
    const link = `${env.appPublicUrl}/invite/${token}`;
    return this.mail.send({
      to: email,
      subject: `دعوة للانضمام إلى ${tenantName} على سكنا`,
      text:
        `أهلاً,

` +
        `تمت دعوتك للانضمام إلى ${tenantName} على سكنا بدور ${roleKey ?? 'عضو'}.
` +
        `افتح الرابط لإنشاء حسابك: ${link}
` +
        `الرابط صالح ${env.invitationTtlDays} أيام.`,
      html:
        '<div dir="rtl" style="font-family:Tahoma,Arial,sans-serif;background:#F4F8FC;padding:32px">' +
        '<div style="max-width:520px;margin:0 auto;background:#ffffff;border-radius:16px;padding:32px">' +
        `<h2 style="margin:0 0 8px;color:#0E2A44">دعوة للانضمام إلى ${tenantName}</h2>` +
        `<p style="margin:0 0 24px;color:#4A6072">تمت دعوتك للانضمام إلى ${tenantName} على سكنا. اضغط الزر لإنشاء حسابك.</p>` +
        `<a href="${link}" style="display:inline-block;background:#1D6FA5;color:#ffffff;text-decoration:none;padding:14px 28px;border-radius:12px;font-weight:700">قبول الدعوة</a>` +
        `<p style="margin:24px 0 0;color:#4A6072">الرابط صالح ${env.invitationTtlDays} أيام. لو مش متوقع الدعوة، تجاهل الرسالة.</p>` +
        '</div></div>',
    });
  }

  async update(ctx: AuthContext, membershipId: string, input: { roleKey?: string; status?: string; jobTitle?: string }) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const target = await tx.membership.findFirst({
        where: { id: membershipId, tenantId: ctx.tenantId },
        include: { role: true, user: true },
      });
      if (!target) throw AppError.notFound('العضو غير موجود.');
      if (target.userId === ctx.userId) throw AppError.conflict('لا يمكنك تغيير دورك أو حالتك بنفسك.');

      let roleId = target.roleId;
      if (input.roleKey && input.roleKey !== target.role.key) {
        const role = await tx.role.findFirst({ where: { tenantId: ctx.tenantId, key: input.roleKey } });
        if (!role) throw AppError.notFound('الدور غير موجود.');
        this.assertCanGrant(ctx, role.key, role.isAssignable);
        roleId = role.id;
      }

      const demotingOwner = target.role.key === 'company_owner' && (input.roleKey && input.roleKey !== 'company_owner' || input.status === 'suspended' || input.status === 'removed');
      if (demotingOwner) {
        const otherOwners = await tx.membership.count({
          where: { tenantId: ctx.tenantId, role: { key: 'company_owner' }, status: 'active', id: { not: target.id } },
        });
        if (otherOwners === 0) throw AppError.conflict('يجب أن يبقى للشركة مالك نشط واحد على الأقل.');
      }

      const updated = await tx.membership.update({
        where: { tenantId_id: { tenantId: ctx.tenantId, id: target.id } },
        data: {
          ...(input.roleKey ? { roleId } : {}),
          ...(input.status ? { status: input.status } : {}),
          ...(input.jobTitle !== undefined ? { jobTitle: input.jobTitle } : {}),
        },
        include: { user: true, role: true },
      });

      if (input.status && input.status !== 'active') {
        await this.tenantRevokeSessions(tx, target.userId, ctx.tenantId);
      }
      await this.audit.record(tx, ctx, {
        action: 'membership.update',
        entityType: 'membership',
        entityId: target.id,
        changedFields: Object.keys(input),
      });
      return this.serialize(updated);
    });
  }

  async remove(ctx: AuthContext, membershipId: string) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const target = await tx.membership.findFirst({
        where: { id: membershipId, tenantId: ctx.tenantId },
        include: { role: true },
      });
      if (!target) throw AppError.notFound('العضو غير موجود.');
      if (target.userId === ctx.userId) throw AppError.conflict('لا يمكنك إزالة نفسك.');
      if (target.role.key === 'company_owner') {
        const otherOwners = await tx.membership.count({
          where: { tenantId: ctx.tenantId, role: { key: 'company_owner' }, status: 'active', id: { not: target.id } },
        });
        if (otherOwners === 0) throw AppError.conflict('يجب أن يبقى للشركة مالك نشط واحد على الأقل.');
      }
      await tx.membership.update({
        where: { tenantId_id: { tenantId: ctx.tenantId, id: target.id } },
        data: { status: 'removed' },
      });
      await this.tenantRevokeSessions(tx, target.userId, ctx.tenantId);
      await this.audit.record(tx, ctx, {
        action: 'membership.remove',
        entityType: 'membership',
        entityId: target.id,
      });
      return null;
    });
  }

  private async tenantRevokeSessions(_tx: TenantTx, userId: string, tenantId: string) {
    // sessions live outside RLS (they are read by token hash before a tenant is known)
    await this.tenant.runAsUser(userId, async (tx) => {
      await tx.session.updateMany({
        where: { userId, tenantId, revokedAt: null },
        data: { revokedAt: new Date(), revokedReason: 'MEMBERSHIP_CHANGED' },
      });
    });
  }

  private assertCanGrant(ctx: AuthContext, roleKey: string, assignable: boolean) {
    if (!assignable) throw AppError.conflict('هذا الدور النظامي لا يمكن تعيينه مباشرة.');
    if (roleKey === 'company_owner' && ctx.roleKey !== 'company_owner') {
      throw AppError.forbidden('صاحب الشركة وحده يمكنه منح دور المالك.');
    }
    if (ctx.roleKey !== 'company_owner' && ['company_owner', 'system_owner'].includes(roleKey)) {
      throw AppError.forbidden('لا يمكنك منح دور أعلى من دورك.');
    }
  }

  private serialize(membership: {
    id: string;
    status: string;
    jobTitle: string | null;
    createdAt: Date;
    acceptedAt: Date | null;
    lastSeenAt: Date | null;
    user: { id: string; fullName: string; email: string; phoneE164: string | null; status: string };
    role: { key: string; name: string };
  }) {
    return {
      id: membership.id,
      status: membership.status,
      jobTitle: membership.jobTitle,
      role: { key: membership.role.key, name: membership.role.name },
      user: {
        id: membership.user.id,
        fullName: membership.user.fullName,
        email: membership.user.email,
        phone: membership.user.phoneE164,
        status: membership.user.status,
      },
      createdAt: membership.createdAt,
      acceptedAt: membership.acceptedAt,
      lastSeenAt: membership.lastSeenAt,
    };
  }
}
