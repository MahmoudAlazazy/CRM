import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { AppError } from '../../common/errors/app-error';
import { AuthContext } from '../../common/types/auth-context';
import { TenantService } from '../../common/tenant/tenant.service';
import { AuditService } from '../audit/audit.service';
import { CreateActivityDto } from '../leads/dto/lead.dto';

@Injectable()
export class ActivitiesService {
  constructor(
    private readonly tenant: TenantService,
    private readonly audit: AuditService,
  ) {}

  async listForLead(ctx: AuthContext, leadId: string, limit = 25) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const rows = await tx.activity.findMany({
        where: { tenantId: ctx.tenantId, leadId },
        include: { owner: { include: { user: { select: { fullName: true } } } } },
        orderBy: { occurredAt: 'desc' },
        take: limit,
      });
      return {
        data: rows.map((row) => this.serialize(row)),
        page: { limit, nextCursor: null, hasMore: false },
      };
    });
  }

  /** Records the interaction, refreshes the lead's last-activity stamp and can create a
   *  follow-up task — all inside the caller's single transaction (contract §8.2). */
  async createForLead(ctx: AuthContext, leadId: string, dto: CreateActivityDto) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const lead = await tx.lead.findFirst({ where: { id: leadId, tenantId: ctx.tenantId, deletedAt: null } });
      if (!lead) throw AppError.notFound('الليد غير موجود أو لا تملك صلاحية الوصول إليه.');

      const occurredAt = dto.occurredAt ? new Date(dto.occurredAt) : new Date();
      const activity = await tx.activity.create({
        data: {
          tenantId: ctx.tenantId,
          type: dto.type,
          subject: dto.subject ?? null,
          body: dto.body ?? null,
          direction: dto.direction ?? null,
          outcome: dto.outcome ?? null,
          durationSeconds: dto.durationSeconds ?? null,
          occurredAt,
          leadId: lead.id,
          ownerMembershipId: ctx.membershipId,
          createdBy: ctx.membershipId,
          source: 'manual',
        },
        include: { owner: { include: { user: { select: { fullName: true } } } } },
      });

      await tx.lead.update({
        where: { tenantId_id: { tenantId: ctx.tenantId, id: lead.id } },
        data: { lastActivityAt: occurredAt },
      });

      let task = null;
      if (dto.nextTask) {
        task = await tx.task.create({
          data: {
            tenantId: ctx.tenantId,
            title: dto.nextTask.title ?? 'متابعة',
            type: dto.nextTask.type ?? 'follow_up',
            status: 'open',
            priority: 'normal',
            dueAt: dto.nextTask.dueAt ? new Date(dto.nextTask.dueAt) : null,
            assignedMembershipId: ctx.membershipId,
            createdBy: ctx.membershipId,
            leadId: lead.id,
          },
        });
      }

      await this.audit.record(tx, ctx, {
        action: 'activity.create',
        entityType: 'lead',
        entityId: lead.id,
        after: { type: activity.type, outcome: activity.outcome, taskId: task?.id },
      });

      return { activity: this.serialize(activity), task: task ? this.serializeTask(task) : null };
    });
  }

  private serialize(activity: {
    id: string;
    type: string;
    subject: string | null;
    body: string | null;
    direction: string | null;
    outcome: string | null;
    durationSeconds: number | null;
    occurredAt: Date;
    source: string;
    createdAt: Date;
    owner?: { id: string; user: { fullName: string } } | null;
  }) {
    return {
      id: activity.id,
      type: activity.type,
      subject: activity.subject,
      body: activity.body,
      direction: activity.direction,
      outcome: activity.outcome,
      durationSeconds: activity.durationSeconds,
      occurredAt: activity.occurredAt,
      source: activity.source,
      createdAt: activity.createdAt,
      owner: activity.owner ? { membershipId: activity.owner.id, fullName: activity.owner.user.fullName } : null,
    };
  }

  private serializeTask(task: {
    id: string;
    title: string;
    type: string;
    status: string;
    priority: string;
    dueAt: Date | null;
    completedAt: Date | null;
    leadId: string | null;
  }) {
    return {
      id: task.id,
      title: task.title,
      type: task.type,
      status: task.status,
      priority: task.priority,
      dueAt: task.dueAt,
      completedAt: task.completedAt,
      leadId: task.leadId,
    };
  }
}
