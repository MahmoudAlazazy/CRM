import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import { AuthContext } from '../../common/types/auth-context';
import { TenantService } from '../../common/tenant/tenant.service';
import { AuditService } from '../audit/audit.service';

@Injectable()
export class ConversationsService {
  constructor(
    private readonly tenant: TenantService,
    private readonly audit: AuditService,
  ) {}

  private threadJson(row: Record<string, any>) {
    return {
      id: row.id,
      leadId: row.leadId,
      channel: row.channel,
      phoneE164: row.phoneE164,
      contactName: row.contactName,
      status: row.status,
      unreadCount: row.unreadCount,
      lastMessageAt: row.lastMessageAt,
      lastMessage: row.messages?.[0]?.body ?? null,
    };
  }

  private message(row: Record<string, any>) {
    return {
      id: row.id,
      conversationId: row.conversationId,
      direction: row.direction,
      body: row.body,
      status: row.status,
      sentAt: row.sentAt,
    };
  }

  /** Threads, newest activity first, with a preview of the last message. */
  async list(ctx: AuthContext, query: { status?: string; q?: string }) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const rows = await tx.conversation.findMany({
        where: {
          tenantId: ctx.tenantId,
          deletedAt: null,
          ...(query.status ? { status: query.status } : {}),
          ...(query.q
            ? {
                OR: [
                  { contactName: { contains: query.q, mode: 'insensitive' as const } },
                  { phoneE164: { contains: query.q } },
                ],
              }
            : {}),
        },
        include: { messages: { orderBy: { sentAt: 'desc' }, take: 1 } },
        orderBy: [{ lastMessageAt: 'desc' }, { createdAt: 'desc' }],
        take: 100,
      });
      return rows.map((row) => this.threadJson(row));
    });
  }

  async thread(ctx: AuthContext, id: string) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const row = await tx.conversation.findFirst({
        where: { id, tenantId: ctx.tenantId, deletedAt: null },
        include: { messages: { orderBy: { sentAt: 'asc' } } },
      });
      if (!row) throw AppError.notFound('المحادثة غير موجودة.');
      return {
        ...this.threadJson({ ...row, messages: [] }),
        messages: row.messages.map((message) => this.message(message)),
      };
    });
  }

  /** Opens a thread for a phone number, or returns the one that exists. */
  async open(ctx: AuthContext, input: { phoneE164: string; contactName?: string; leadId?: string }) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const existing = await tx.conversation.findFirst({
        where: { tenantId: ctx.tenantId, phoneE164: input.phoneE164 },
      });
      if (existing) {
        return this.threadJson(existing);
      }
      const row = await tx.conversation.create({
        data: {
          tenantId: ctx.tenantId,
          phoneE164: input.phoneE164,
          contactName: input.contactName?.trim() || null,
          leadId: input.leadId ?? null,
        },
      });
      return this.threadJson(row);
    });
  }

  /** A reply the team sends from the app. */
  async reply(ctx: AuthContext, id: string, body: string) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const conversation = await tx.conversation.findFirst({
        where: { id, tenantId: ctx.tenantId, deletedAt: null },
      });
      if (!conversation) throw AppError.notFound('المحادثة غير موجودة.');
      const message = await tx.message.create({
        data: {
          tenantId: ctx.tenantId,
          conversationId: id,
          direction: 'out',
          body: body.trim(),
          status: 'sent',
          authorMembershipId: ctx.membershipId ?? null,
        },
      });
      await tx.conversation.update({
        where: { id },
        data: { lastMessageAt: message.sentAt, unreadCount: 0 },
      });
      await this.audit.record(tx, ctx, {
        action: 'conversation.reply',
        entityType: 'conversation',
        entityId: id,
      });
      return this.message(message);
    });
  }

  async setStatus(ctx: AuthContext, id: string, status: string) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const conversation = await tx.conversation.findFirst({
        where: { id, tenantId: ctx.tenantId, deletedAt: null },
      });
      if (!conversation) throw AppError.notFound('المحادثة غير موجودة.');
      const row = await tx.conversation.update({ where: { id }, data: { status } });
      return { id: row.id, status: row.status };
    });
  }
}
