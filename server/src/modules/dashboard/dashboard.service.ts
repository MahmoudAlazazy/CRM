import { Injectable } from '@nestjs/common';
import { AuthContext } from '../../common/types/auth-context';
import { TenantService } from '../../common/tenant/tenant.service';

/** Midnight-to-midnight of the company's day, in server time. */
function dayBounds(now = new Date()): { start: Date; end: Date } {
  const start = new Date(now);
  start.setHours(0, 0, 0, 0);
  const end = new Date(start);
  end.setDate(end.getDate() + 1);
  return { start, end };
}

/**
 * Everything the home screen shows, counted on the server for this company
 * only. No number here comes from the client or from demo data.
 */
@Injectable()
export class DashboardService {
  constructor(private readonly tenant: TenantService) {}

  async summary(ctx: AuthContext) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const now = new Date();
      const { start: todayStart, end: todayEnd } = dayBounds(now);
      const weekAgo = new Date(todayStart.getTime() - 6 * 24 * 60 * 60 * 1000);

      const [newLeads, dueTasks, todayViewings, openDeals, activities] = await Promise.all([
        tx.lead.count({
          where: { tenantId: ctx.tenantId, deletedAt: null, createdAt: { gte: weekAgo } },
        }),
        tx.task.count({
          where: {
            tenantId: ctx.tenantId,
            deletedAt: null,
            status: 'open',
            dueAt: { lt: todayEnd },
          },
        }),
        tx.appointment.count({
          where: {
            tenantId: ctx.tenantId,
            deletedAt: null,
            startsAt: { gte: todayStart, lt: todayEnd },
          },
        }),
        tx.deal.count({ where: { tenantId: ctx.tenantId, deletedAt: null, status: 'open' } }),
        tx.activity.findMany({
          where: { tenantId: ctx.tenantId },
          orderBy: { occurredAt: 'desc' },
          take: 5,
          include: { lead: { select: { fullName: true } } },
        }),
      ]);

      return {
        stats: {
          newLeads,
          dueTasks,
          todayViewings,
          openDeals,
        },
        recentActivity: activities.map((row) => ({
          id: row.id,
          type: row.type,
          title: row.subject ?? '',
          detail: row.body ?? '',
          leadName: row.lead?.fullName ?? null,
          occurredAt: row.occurredAt,
        })),
      };
    });
  }
}
