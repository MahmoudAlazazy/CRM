import { Injectable } from '@nestjs/common';
import { AuthContext } from '../../common/types/auth-context';
import { TenantService, TenantTx } from '../../common/tenant/tenant.service';

/** Midnight of the company's day, in server time. */
function todayStart(now = new Date()): Date {
  return new Date(now.getFullYear(), now.getMonth(), now.getDate());
}

function monthStart(now = new Date()): Date {
  return new Date(now.getFullYear(), now.getMonth(), 1);
}

/**
 * Everything «شغل النهارده» shows, counted on the server for the person who is
 * signed in. Every number is computed from rows; nothing is invented, and a
 * person with no work yet sees zeros.
 */
@Injectable()
export class TodayService {
  constructor(private readonly tenant: TenantService) {}

  async work(ctx: AuthContext) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const now = new Date();
      const dayStart = todayStart(now);
      const dayEnd = new Date(dayStart.getTime() + 24 * 60 * 60 * 1000);
      const monthFrom = monthStart(now);

      const tasks = await tx.task.findMany({
        where: {
          tenantId: ctx.tenantId,
          deletedAt: null,
          assignedMembershipId: ctx.membershipId,
          OR: [
            // Still open: due today, overdue, or with no date at all.
            { status: { in: ['open', 'in_progress'] }, dueAt: { lt: dayEnd } },
            { status: { in: ['open', 'in_progress'] }, dueAt: null },
            // Finished today: stays on the list, ticked, until tomorrow.
            { status: 'done', completedAt: { gte: dayStart, lt: dayEnd } },
          ],
        },
        include: { lead: { select: { id: true, fullName: true, reference: true } } },
        orderBy: [{ dueAt: 'asc' }, { createdAt: 'desc' }],
        take: 100,
      });

      const myLeads = await tx.lead.findMany({
        where: {
          tenantId: ctx.tenantId,
          deletedAt: null,
          ownerMembershipId: ctx.membershipId,
        },
        select: { id: true },
      });

      const [
        monthLeads,
        monthDeals,
        teamSize,
        leadsPerMember,
        conversations,
        me,
      ] = await Promise.all([
        tx.lead.count({
          where: {
            tenantId: ctx.tenantId,
            deletedAt: null,
            ownerMembershipId: ctx.membershipId,
            createdAt: { gte: monthFrom },
          },
        }),
        tx.deal.count({
          where: {
            tenantId: ctx.tenantId,
            deletedAt: null,
            status: 'won',
            ownerMembershipId: ctx.membershipId,
            wonAt: { gte: monthFrom },
          },
        }),
        tx.membership.count({
          where: { tenantId: ctx.tenantId, status: 'active' },
        }),
        tx.lead.groupBy({
          by: ['ownerMembershipId'],
          where: {
            tenantId: ctx.tenantId,
            deletedAt: null,
            createdAt: { gte: monthFrom },
            ownerMembershipId: { not: null },
          },
          _count: { id: true },
        }),
        tx.conversation.findMany({
          where: {
            tenantId: ctx.tenantId,
            deletedAt: null,
            leadId: { in: myLeads.map((lead) => lead.id) },
          },
          orderBy: { lastMessageAt: 'desc' },
          take: 50,
          select: { id: true },
        }),
        tx.membership.findFirst({
          where: { id: ctx.membershipId, tenantId: ctx.tenantId },
          select: { managerMembershipId: true },
        }),
      ]);

      const mine =
        leadsPerMember.find((row) => row.ownerMembershipId === ctx.membershipId)
          ?._count.id ?? 0;
      const ahead = leadsPerMember.filter(
        (row) =>
          row.ownerMembershipId !== ctx.membershipId && row._count.id > mine,
      ).length;

      const replySeconds = await this.averageFirstReplySeconds(
        tx,
        ctx.tenantId,
        conversations.map((row) => row.id),
        monthFrom,
      );

      const manager = me?.managerMembershipId
        ? await tx.membership.findFirst({
            where: { id: me.managerMembershipId, tenantId: ctx.tenantId },
            select: { jobTitle: true, user: { select: { fullName: true } } },
          })
        : null;

      return {
        stats: {
          monthLeads,
          monthDeals,
          replySeconds,
          // 1-based: whoever brought the most leads this month is rank 1.
          teamRank: ahead + 1,
          teamSize,
        },
        // No stored note exists yet, so there is nothing honest to show here.
        manager: manager
          ? {
              name: manager.user?.fullName ?? '',
              jobTitle: manager.jobTitle ?? '',
              message: null as string | null,
            }
          : null,
        tasks: tasks.map((task) => ({
          id: task.id,
          title: task.title,
          description: task.description,
          type: task.type,
          status: task.status,
          priority: task.priority,
          dueAt: task.dueAt,
          completedAt: task.completedAt,
          lead: task.lead
            ? {
                id: task.lead.id,
                fullName: task.lead.fullName,
                reference: task.lead.reference,
              }
            : null,
        })),
      };
    });
  }

  /**
   * How long the company takes to answer, in seconds: for each conversation the
   * gap between the customer's first message and our first reply after it.
   * Returns 0 when nothing has been answered yet.
   */
  private async averageFirstReplySeconds(
    tx: TenantTx,
    tenantId: string,
    conversationIds: string[],
    from: Date,
  ): Promise<number> {
    if (conversationIds.length === 0) return 0;
    const messages = await tx.message.findMany({
      where: {
        tenantId,
        conversationId: { in: conversationIds },
        sentAt: { gte: from },
      },
      orderBy: [{ conversationId: 'asc' }, { sentAt: 'asc' }],
      select: { conversationId: true, direction: true, sentAt: true },
    });
    const firstInbound = new Map<string, Date>();
    const gaps: number[] = [];
    for (const message of messages) {
      if (message.direction === 'inbound') {
        if (!firstInbound.has(message.conversationId)) {
          firstInbound.set(message.conversationId, message.sentAt);
        }
        continue;
      }
      const asked = firstInbound.get(message.conversationId);
      if (!asked) continue;
      gaps.push((message.sentAt.getTime() - asked.getTime()) / 1000);
      firstInbound.delete(message.conversationId);
    }
    if (gaps.length === 0) return 0;
    const total = gaps.reduce((sum, gap) => sum + gap, 0);
    return Math.round(total / gaps.length);
  }
}
