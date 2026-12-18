import { Injectable } from '@nestjs/common';
import { AuthContext } from '../../common/types/auth-context';
import { TenantService } from '../../common/tenant/tenant.service';
import { AuditService } from '../audit/audit.service';
import { SetGoalDto } from './dto/goal.dto';

export type GoalPeriod = 'month' | 'quarter' | 'year';

/** The calendar window a goal is measured over, in the company's own calendar. */
export function periodWindow(period: GoalPeriod, now = new Date()): { start: Date; end: Date } {
  const start = new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), 1));
  if (period === 'month') {
    return { start, end: new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth() + 1, 0)) };
  }
  if (period === 'quarter') {
    const quarterStartMonth = Math.floor(now.getUTCMonth() / 3) * 3;
    const qStart = new Date(Date.UTC(now.getUTCFullYear(), quarterStartMonth, 1));
    return { start: qStart, end: new Date(Date.UTC(now.getUTCFullYear(), quarterStartMonth + 3, 0)) };
  }
  return { start: new Date(Date.UTC(now.getUTCFullYear(), 0, 1)), end: new Date(Date.UTC(now.getUTCFullYear(), 11, 31)) };
}

/**
 * The goal number the app shows is computed here, from closed-won deals inside
 * the period — the client never sends a percentage.
 */
@Injectable()
export class GoalsService {
  constructor(
    private readonly tenant: TenantService,
    private readonly audit: AuditService,
  ) {}

  async current(ctx: AuthContext, period: GoalPeriod = 'month') {
    const { start, end } = periodWindow(period);
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const goal = await tx.goal.findFirst({
        where: { tenantId: ctx.tenantId, periodStart: { lte: end }, periodEnd: { gte: start } },
        orderBy: { createdAt: 'desc' },
      });
      const won = await tx.deal.aggregate({
        where: {
          tenantId: ctx.tenantId,
          deletedAt: null,
          status: 'won',
          wonAt: { gte: start, lte: new Date(end.getTime() + 24 * 60 * 60 * 1000 - 1) },
        },
        _sum: { amount: true },
        _count: { _all: true },
      });
      const tenant = await tx.tenant.findFirstOrThrow({
        where: { id: ctx.tenantId },
        select: { defaultCurrency: true },
      });

      const target = goal ? Number(goal.amount) : 0;
      const achieved = Number(won._sum.amount ?? 0);
      const progressPercent = target > 0 ? Math.min(999, Math.round((achieved / target) * 100)) : 0;

      return {
        hasGoal: goal !== null,
        period,
        periodStart: start.toISOString().slice(0, 10),
        periodEnd: end.toISOString().slice(0, 10),
        target,
        achieved,
        remaining: Math.max(0, target - achieved),
        progressPercent,
        currency: goal?.currency ?? tenant.defaultCurrency,
        wonDeals: won._count._all,
        updatedAt: goal?.updatedAt ?? null,
      };
    });
  }

  async set(ctx: AuthContext, dto: SetGoalDto) {
    const period = (dto.period ?? 'month') as GoalPeriod;
    const { start, end } = periodWindow(period);
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const existing = await tx.goal.findFirst({
        where: { tenantId: ctx.tenantId, periodStart: start, periodEnd: end },
        orderBy: { createdAt: 'desc' },
      });
      const tenant = await tx.tenant.findFirstOrThrow({
        where: { id: ctx.tenantId },
        select: { defaultCurrency: true },
      });
      const goal = existing
        ? await tx.goal.update({
            where: { id: existing.id },
            data: { amount: dto.amount, currency: (dto.currency ?? existing.currency).toUpperCase() },
          })
        : await tx.goal.create({
            data: {
              tenantId: ctx.tenantId,
              amount: dto.amount,
              currency: (dto.currency ?? tenant.defaultCurrency).toUpperCase(),
              periodStart: start,
              periodEnd: end,
              createdBy: ctx.userId,
            },
          });

      await this.audit.record(tx, ctx, {
        action: existing ? 'goal.update' : 'goal.create',
        entityType: 'goal',
        entityId: goal.id,
        before: existing ? { amount: existing.amount.toString() } : undefined,
        after: { amount: goal.amount.toString(), periodStart: start.toISOString().slice(0, 10) },
      });

      return this.current(ctx, period);
    });
  }
}
