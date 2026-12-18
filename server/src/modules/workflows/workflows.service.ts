import { Injectable, Logger } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import { AuthContext } from '../../common/types/auth-context';
import { TenantService } from '../../common/tenant/tenant.service';
import { AuditService } from '../audit/audit.service';

export type WorkflowTrigger =
  | 'lead.created'
  | 'lead.stage_changed'
  | 'lead.no_reply_days'
  | 'unit.booked';

export interface WorkflowConditions {
  stageKey?: string;
  source?: string;
  ownerMembershipId?: string;
  minBudget?: number;
  maxBudget?: number;
}

export type WorkflowAction =
  | { type: 'assign_owner'; membershipId?: string; roleKey?: string }
  | { type: 'create_task'; title: string; dueInDays?: number; assignTo?: string }
  | { type: 'notify'; message: string }
  | { type: 'change_stage'; stageKey?: string; stageName?: string }
  | { type: 'send_reply'; templateId: string };

export interface WorkflowInput {
  name: string;
  enabled?: boolean;
  trigger: WorkflowTrigger;
  triggerConfig?: Record<string, unknown>;
  conditions?: WorkflowConditions;
  actions: WorkflowAction[];
}

@Injectable()
export class WorkflowsService {
  private readonly logger = new Logger(WorkflowsService.name);

  constructor(
    private readonly tenant: TenantService,
    private readonly audit: AuditService,
  ) {}

  private serialize(row: Record<string, any>) {
    return {
      id: row.id,
      name: row.name,
      enabled: row.isActive,
      trigger: row.triggerType,
      triggerConfig: row.triggerConfig ?? {},
      conditions: row.conditions ?? {},
      actions: row.actions ?? [],
      createdAt: row.createdAt,
    };
  }

  async list(ctx: AuthContext) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const rows = await tx.workflow.findMany({
        where: { tenantId: ctx.tenantId, deletedAt: null },
        orderBy: { createdAt: 'asc' },
      });
      return rows.map((row) => this.serialize(row));
    });
  }

  async create(ctx: AuthContext, input: WorkflowInput) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const row = await tx.workflow.create({
        data: {
          tenantId: ctx.tenantId,
          name: input.name.trim(),
          entityType: 'lead',
          triggerType: input.trigger,
          triggerConfig: (input.triggerConfig ?? {}) as object,
          isActive: input.enabled ?? true,
          conditions: (input.conditions ?? {}) as object,
          actions: input.actions as unknown as object,
          createdBy: ctx.membershipId,
        },
      });
      await this.audit.record(tx, ctx, {
        action: 'workflow.create',
        entityType: 'workflow',
        entityId: row.id,
        after: { name: row.name, trigger: row.triggerType },
      });
      return this.serialize(row);
    });
  }

  async update(ctx: AuthContext, id: string, input: Partial<WorkflowInput>) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const existing = await tx.workflow.findFirst({
        where: { id, tenantId: ctx.tenantId, deletedAt: null },
      });
      if (!existing) throw AppError.notFound('القاعدة غير موجودة.');
      const row = await tx.workflow.update({
        where: { id },
        data: {
          ...(input.name ? { name: input.name.trim() } : {}),
          ...(input.enabled !== undefined ? { isActive: input.enabled } : {}),
          ...(input.trigger ? { triggerType: input.trigger } : {}),
          ...(input.triggerConfig !== undefined
            ? { triggerConfig: input.triggerConfig as object }
            : {}),
          ...(input.conditions !== undefined
            ? { conditions: input.conditions as object }
            : {}),
          ...(input.actions !== undefined
            ? { actions: input.actions as unknown as object }
            : {}),
        },
      });
      return this.serialize(row);
    });
  }

  async remove(ctx: AuthContext, id: string) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const existing = await tx.workflow.findFirst({
        where: { id, tenantId: ctx.tenantId, deletedAt: null },
      });
      if (!existing) throw AppError.notFound('القاعدة غير موجودة.');
      await tx.workflow.update({ where: { id }, data: { deletedAt: new Date() } });
      return { id };
    });
  }

  async runs(ctx: AuthContext, workflowId?: string, limit = 50) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const rows = await tx.workflowRun.findMany({
        where: {
          tenantId: ctx.tenantId,
          ...(workflowId ? { workflowId } : {}),
        },
        orderBy: { createdAt: 'desc' },
        take: Math.min(limit, 200),
      });
      const names = await tx.workflow.findMany({
        where: { id: { in: rows.map((row) => row.workflowId) } },
        select: { id: true, name: true },
      });
      return rows.map((row) => ({
        id: row.id,
        workflowId: row.workflowId,
        workflowName: names.find((name) => name.id === row.workflowId)?.name ?? '',
        trigger: row.triggerEventKey?.split(':')[0] ?? '',
        entityType: row.entityType,
        entityId: row.entityId,
        status: row.status,
        result: row.snapshot ?? {},
        error: row.errorMessage,
        ranAt: row.finishedAt ?? row.createdAt,
      }));
    });
  }

  private matches(conditions: WorkflowConditions, lead: Record<string, any>, stageKey?: string) {
    if (conditions.stageKey && conditions.stageKey !== stageKey) return false;
    if (conditions.source && conditions.source !== lead.source) return false;
    if (conditions.ownerMembershipId && conditions.ownerMembershipId !== lead.ownerMembershipId) {
      return false;
    }
    const budget = lead.budgetAmount ? Number(lead.budgetAmount.toString()) : null;
    if (conditions.minBudget !== undefined && (budget ?? 0) < conditions.minBudget) return false;
    if (conditions.maxBudget !== undefined && budget !== null && budget > conditions.maxBudget) {
      return false;
    }
    return true;
  }

  /**
   * Runs every enabled rule for one event. Each rule is recorded in the run log
   * with what it did or why it failed, so the console can show it.
   */
  async dispatch(
    ctx: AuthContext,
    trigger: WorkflowTrigger,
    leadId: string,
    extra: { stageKey?: string } = {},
  ) {
    try {
      await this.tenant.run(ctx.tenantId, async (tx) => {
        const lead = await tx.lead.findFirst({
          where: { id: leadId, tenantId: ctx.tenantId, deletedAt: null },
          include: { stage: true },
        });
        if (!lead) return;

        const rules = await tx.workflow.findMany({
          where: {
            tenantId: ctx.tenantId,
            triggerType: trigger,
            isActive: true,
            deletedAt: null,
          },
          orderBy: { createdAt: 'asc' },
        });

        for (const rule of rules) {
          const conditions = (rule.conditions ?? {}) as WorkflowConditions;
          if (!this.matches(conditions, lead, extra.stageKey ?? lead.stage?.key)) {
            continue;
          }
          const done: Record<string, unknown>[] = [];
          try {
            for (const action of (rule.actions ?? []) as unknown as WorkflowAction[]) {
              done.push(await this.apply(tx, ctx, action, lead));
            }
            await tx.workflowRun.create({
              data: {
                tenantId: ctx.tenantId,
                workflowId: rule.id,
                entityType: 'lead',
                entityId: lead.id,
                status: 'succeeded',
                triggerEventKey: `${trigger}:${lead.id}`,
                snapshot: { actions: done } as object,
                startedAt: new Date(),
                finishedAt: new Date(),
              },
            });
          } catch (error) {
            const message = error instanceof Error ? error.message : 'خطأ غير معروف';
            await tx.workflowRun.create({
              data: {
                tenantId: ctx.tenantId,
                workflowId: rule.id,
                entityType: 'lead',
                entityId: lead.id,
                status: 'failed',
                triggerEventKey: `${trigger}:${lead.id}:${Date.now()}`,
                snapshot: { actions: done } as object,
                errorMessage: message,
                startedAt: new Date(),
                finishedAt: new Date(),
              },
            });
            this.logger.warn(`workflow ${rule.id} failed: ${message}`);
          }
        }
      });
    } catch (error) {
      this.logger.warn(`workflow dispatch failed: ${error instanceof Error ? error.message : error}`);
    }
  }

  private async apply(tx: any, ctx: AuthContext, action: WorkflowAction, lead: Record<string, any>) {
    switch (action.type) {
      case 'assign_owner': {
        const membershipId =
          action.membershipId ??
          (action.roleKey
            ? (
                await tx.membership.findFirst({
                  where: {
                    tenantId: ctx.tenantId,
                    status: 'active',
                    role: { key: action.roleKey },
                  },
                  orderBy: { createdAt: 'asc' },
                })
              )?.id
            : undefined);
        if (!membershipId) throw new Error('مفيش موظف مطابق للتعيين.');
        await tx.lead.update({
          where: { id: lead.id },
          data: { ownerMembershipId: membershipId },
        });
        return { type: action.type, membershipId };
      }
      case 'create_task': {
        const dueAt = new Date(Date.now() + (action.dueInDays ?? 1) * 24 * 60 * 60 * 1000);
        // The lead's owner, then the rule's target, then the company owner:
        // a task always has someone responsible for it.
        const owner = await tx.membership.findFirst({
          where: {
            tenantId: ctx.tenantId,
            status: 'active',
            role: { key: 'company_owner' },
          },
          select: { id: true },
        });
        const assignee =
          lead.ownerMembershipId || action.assignTo || owner?.id;
        if (!assignee) throw new Error('مفيش موظف مسؤول عن الليد.');
        const task = await tx.task.create({
          data: {
            tenantId: ctx.tenantId,
            title: action.title,
            type: 'follow_up',
            status: 'open',
            dueAt,
            assignedMembershipId: assignee,
            createdBy: ctx.membershipId || null,
            leadId: lead.id,
          },
        });
        return { type: action.type, taskId: task.id, dueAt };
      }
      case 'notify': {
        const activity = await tx.activity.create({
          data: {
            tenantId: ctx.tenantId,
            type: 'note',
            subject: action.message,
            occurredAt: new Date(),
            leadId: lead.id,
            ownerMembershipId: ctx.membershipId,
            createdBy: ctx.membershipId,
            source: 'workflow',
          },
        });
        return { type: action.type, activityId: activity.id };
      }
      case 'change_stage': {
        const stage = await tx.pipelineStage.findFirst({
          where: {
            tenantId: ctx.tenantId,
            pipelineId: lead.pipelineId,
            ...(action.stageKey ? { key: action.stageKey } : { name: action.stageName }),
          },
        });
        if (!stage) throw new Error('المرحلة المطلوبة مش موجودة.');
        await tx.lead.update({
          where: { id: lead.id },
          data: { stageId: stage.id, stageEnteredAt: new Date() },
        });
        return { type: action.type, stageId: stage.id };
      }
      case 'send_reply': {
        const template = await tx.replyTemplate.findFirst({
          where: { id: action.templateId, tenantId: ctx.tenantId },
        });
        if (!template) throw new Error('الرد الجاهز مش موجود.');
        const conversation = await tx.conversation.findFirst({
          where: { tenantId: ctx.tenantId, phoneE164: lead.phoneE164 },
        });
        const thread =
          conversation ??
          (await tx.conversation.create({
            data: {
              tenantId: ctx.tenantId,
              phoneE164: lead.phoneE164,
              contactName: lead.fullName,
              leadId: lead.id,
            },
          }));
        const message = await tx.message.create({
          data: {
            tenantId: ctx.tenantId,
            conversationId: thread.id,
            direction: 'out',
            body: template.body,
            status: 'sent',
          },
        });
        await tx.conversation.update({
          where: { id: thread.id },
          data: { lastMessageAt: message.sentAt },
        });
        return { type: action.type, messageId: message.id };
      }
      default:
        throw new Error('إجراء غير معروف.');
    }
  }

  /**
   * The hourly sweep: leads whose last contact is older than the rule's days
   * run once, and a run row is what stops it running again.
   */
  async runNoReplySweep(ctx: AuthContext, days: number) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const cutoff = new Date(Date.now() - days * 24 * 60 * 60 * 1000);
      const leads = await tx.lead.findMany({
        where: {
          tenantId: ctx.tenantId,
          deletedAt: null,
          status: 'open',
          stageEnteredAt: { lte: cutoff },
        },
        take: 200,
      });
      const already = await tx.workflowRun.findMany({
        where: { tenantId: ctx.tenantId, triggerEventKey: { startsWith: 'lead.no_reply_days:' } },
        select: { entityId: true },
      });
      const done = new Set(already.map((row) => row.entityId));
      return leads.filter((lead) => !done.has(lead.id)).map((lead) => lead.id);
    });
  }
}
