import { Injectable, Logger, OnModuleDestroy, OnModuleInit } from '@nestjs/common';
import { AuthContext } from '../../common/types/auth-context';
import { PrismaService } from '../../prisma/prisma.service';
import { TenantService } from '../../common/tenant/tenant.service';
import { WorkflowsService } from '../workflows/workflows.service';

const HOUR = 60 * 60 * 1000;

/**
 * The hourly sweep: rules that wait on silence (lead.no_reply_days) and the
 * trial reminders. One tick an hour, and every action is written once thanks to
 * a dedupe key, so a restart never doubles a notification.
 */
@Injectable()
export class SchedulerService implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(SchedulerService.name);
  private timer?: NodeJS.Timeout;

  constructor(
    private readonly prisma: PrismaService,
    private readonly tenant: TenantService,
    private readonly workflows: WorkflowsService,
  ) {}

  onModuleInit() {
    if (process.env.SCHEDULER_DISABLED === 'true') return;
    this.timer = setInterval(() => {
      void this.tick();
    }, HOUR);
    // One pass shortly after boot so a restart does not skip an hour.
    setTimeout(() => {
      void this.tick();
    }, 20_000);
  }

  onModuleDestroy() {
    if (this.timer) clearInterval(this.timer);
  }

  private ctxFor(tenantId: string): AuthContext {
    return {
      userId: 'system',
      tenantId,
      membershipId: '',
      roleKey: 'system',
      roleName: 'system',
      permissions: [],
      sessionId: '',
      isPlatformOwner: true,
      requestId: `scheduler-${Date.now()}`,
    } as AuthContext;
  }

  /** One pass over every company that has a rule or a trial to watch. */
  async tick() {
    try {
      // The tenant registry is behind row-level security: the platform window
      // is the only place that sees every company.
      const tenants = await this.tenant.runAsPlatform((tx) =>
        tx.tenant.findMany({
          where: { deletedAt: null },
          select: { id: true, status: true, trialEndsAt: true },
        }),
      );
      for (const company of tenants) {
        await this.runNoReplyRules(company.id);
        await this.remindAboutTrial(company);
      }
    } catch (error) {
      this.logger.warn(`scheduler tick failed: ${error instanceof Error ? error.message : error}`);
    }
  }

  private async runNoReplyRules(tenantId: string) {
    const ctx = this.ctxFor(tenantId);
    const rules = await this.tenant.run(tenantId, (tx) =>
      tx.workflow.findMany({
        where: {
          tenantId,
          triggerType: 'lead.no_reply_days',
          isActive: true,
          deletedAt: null,
        },
      }),
    );
    for (const rule of rules) {
      const config = (rule.triggerConfig ?? {}) as { days?: number };
      const days = config.days && config.days > 0 ? config.days : 3;
      const leads = await this.workflows.runNoReplySweep(ctx, days);
      for (const leadId of leads) {
        await this.workflows.dispatch(ctx, 'lead.no_reply_days', leadId);
      }
    }
  }

  /** A reminder three days before the trial ends, and one a day before. */
  private async remindAboutTrial(company: { id: string; status: string; trialEndsAt: Date | null }) {
    if (company.status !== 'trial' || !company.trialEndsAt) return;
    const daysLeft = Math.ceil(
      (new Date(company.trialEndsAt).getTime() - Date.now()) / (24 * 60 * 60 * 1000),
    );
    const milestone = daysLeft === 3 ? 3 : daysLeft === 1 ? 1 : daysLeft <= 0 ? 0 : null;
    if (milestone === null) return;

    const ctx = this.ctxFor(company.id);
    const owner = await this.tenant.run(company.id, (tx) =>
      tx.membership.findFirst({
        where: { tenantId: company.id, status: 'active', role: { key: 'company_owner' } },
        select: { id: true },
      }),
    );
    if (!owner) return;

    const title =
      milestone === 0
        ? 'التجربة خلصت'
        : milestone === 1
          ? 'فاضل يوم على انتهاء التجربة'
          : 'فاضل ٣ أيام على انتهاء التجربة';
    const body =
      milestone === 0
        ? 'البيانات كلها موجودة وبتتقرأ عادي. اشترك عشان تكمّل إضافة وتعديل.'
        : `تجربتك بتنتهي في ${new Date(company.trialEndsAt).toLocaleDateString('ar-EG')}.`;

    await this.tenant.run(company.id, async (tx) => {
      const dedupeKey = `trial:${milestone}`;
      const existing = await tx.notification.findFirst({
        where: { tenantId: company.id, dedupeKey },
      });
      if (existing) return;
      await tx.notification.create({
        data: {
          tenantId: company.id,
          recipientMembershipId: owner.id,
          type: 'subscription',
          title,
          body,
          channel: 'in_app',
          status: 'unread',
          dedupeKey,
        },
      });
    });
    void ctx;
  }
}
