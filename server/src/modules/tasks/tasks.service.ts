import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { AppError } from '../../common/errors/app-error';
import { AuthContext } from '../../common/types/auth-context';
import { TenantService } from '../../common/tenant/tenant.service';
import { AuditService } from '../audit/audit.service';

export interface CreateTaskInput {
  title: string;
  description?: string;
  type?: string;
  priority?: string;
  dueAt?: string;
  remindAt?: string;
  assignedMembershipId?: string;
  leadId?: string;
  contactId?: string;
  companyId?: string;
  dealId?: string;
}

@Injectable()
export class TasksService {
  constructor(
    private readonly tenant: TenantService,
    private readonly audit: AuditService,
  ) {}

  async list(ctx: AuthContext, query: { scope?: string; status?: string; due?: string; limit: number }) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const now = new Date();
      const endOfToday = new Date(now.getFullYear(), now.getMonth(), now.getDate() + 1);
      const where: Prisma.TaskWhereInput = {
        tenantId: ctx.tenantId,
        deletedAt: null,
        ...(query.scope === 'team' ? {} : { assignedMembershipId: ctx.membershipId }),
        ...(query.status === 'done'
          ? { status: 'done' }
          : query.status === 'all'
            ? {}
            : { status: { in: ['open', 'in_progress'] } }),
        ...(query.due === 'overdue'
          ? { dueAt: { lt: now } }
          : query.due === 'today'
            ? { dueAt: { gte: new Date(now.getFullYear(), now.getMonth(), now.getDate()), lt: endOfToday } }
            : {}),
      };
      const rows = await tx.task.findMany({
        where,
        include: { lead: { select: { id: true, fullName: true, reference: true } } },
        orderBy: [{ dueAt: 'asc' }, { createdAt: 'desc' }],
        take: query.limit,
      });
      const total = await tx.task.count({ where });
      return {
        data: rows.map((row) => this.serialize(row)),
        page: { limit: query.limit, nextCursor: null, hasMore: rows.length === query.limit, total },
      };
    });
  }

  async create(ctx: AuthContext, input: CreateTaskInput) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      if (input.leadId) {
        const lead = await tx.lead.findFirst({
          where: { id: input.leadId, tenantId: ctx.tenantId, deletedAt: null },
        });
        if (!lead) throw AppError.notFound('الليد غير موجود.');
      }
      const task = await tx.task.create({
        data: {
          tenantId: ctx.tenantId,
          title: input.title,
          description: input.description ?? null,
          type: input.type ?? 'task',
          status: 'open',
          priority: input.priority ?? 'normal',
          dueAt: input.dueAt ? new Date(input.dueAt) : null,
          remindAt: input.remindAt ? new Date(input.remindAt) : null,
          assignedMembershipId: input.assignedMembershipId ?? ctx.membershipId,
          createdBy: ctx.membershipId,
          leadId: input.leadId ?? null,
          contactId: input.contactId ?? null,
          companyId: input.companyId ?? null,
          dealId: input.dealId ?? null,
        },
        include: { lead: { select: { id: true, fullName: true, reference: true } } },
      });
      await this.audit.record(tx, ctx, { action: 'task.create', entityType: 'task', entityId: task.id });
      return this.serialize(task);
    });
  }

  async update(ctx: AuthContext, taskId: string, input: Partial<CreateTaskInput> & { status?: string }) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const existing = await tx.task.findFirst({
        where: { id: taskId, tenantId: ctx.tenantId, deletedAt: null },
      });
      if (!existing) throw AppError.notFound('المهمة غير موجودة.');

      const task = await tx.task.update({
        where: { tenantId_id: { tenantId: ctx.tenantId, id: existing.id } },
        data: {
          ...(input.title !== undefined ? { title: input.title } : {}),
          ...(input.description !== undefined ? { description: input.description } : {}),
          ...(input.type !== undefined ? { type: input.type } : {}),
          ...(input.priority !== undefined ? { priority: input.priority } : {}),
          ...(input.dueAt !== undefined ? { dueAt: input.dueAt ? new Date(input.dueAt) : null } : {}),
          ...(input.remindAt !== undefined
            ? { remindAt: input.remindAt ? new Date(input.remindAt) : null }
            : {}),
          ...(input.assignedMembershipId !== undefined
            ? { assignedMembershipId: input.assignedMembershipId }
            : {}),
          ...(input.status !== undefined
            ? { status: input.status, completedAt: input.status === 'done' ? new Date() : null }
            : {}),
        },
        include: { lead: { select: { id: true, fullName: true, reference: true } } },
      });
      await this.audit.record(tx, ctx, {
        action: 'task.update',
        entityType: 'task',
        entityId: task.id,
        changedFields: Object.keys(input),
      });
      return this.serialize(task);
    });
  }

  private serialize(task: {
    id: string;
    title: string;
    description: string | null;
    type: string;
    status: string;
    priority: string;
    dueAt: Date | null;
    remindAt: Date | null;
    completedAt: Date | null;
    assignedMembershipId: string;
    leadId: string | null;
    createdAt: Date;
    lead?: { id: string; fullName: string; reference: string } | null;
  }) {
    return {
      id: task.id,
      title: task.title,
      description: task.description,
      type: task.type,
      status: task.status,
      priority: task.priority,
      dueAt: task.dueAt,
      remindAt: task.remindAt,
      completedAt: task.completedAt,
      assignedMembershipId: task.assignedMembershipId,
      lead: task.lead
        ? { id: task.lead.id, fullName: task.lead.fullName, reference: task.lead.reference }
        : null,
      createdAt: task.createdAt,
    };
  }
}
