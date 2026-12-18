import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import { AuthContext } from '../../common/types/auth-context';
import { TenantService } from '../../common/tenant/tenant.service';
import { AuditService } from '../audit/audit.service';

export interface AppointmentInput {
  title: string;
  leadName: string;
  ownerName: string;
  type?: string;
  startsAt: string;
  durationMinutes?: number;
  place: string;
  notes?: string;
  remindCustomer?: boolean;
  remindEmployee?: boolean;
  leadId?: string;
  unitId?: string;
  assignedMembershipId?: string;
}

export interface AppointmentResultInput {
  outcome?: string;
  interest?: string;
}

/** The agenda: what the team booked, when, where and with whom. */
@Injectable()
export class AppointmentsService {
  constructor(
    private readonly tenant: TenantService,
    private readonly audit: AuditService,
  ) {}

  private serialize(row: Record<string, any>) {
    return {
      id: row.id,
      title: row.title,
      leadName: row.leadName,
      ownerName: row.ownerName,
      type: row.type,
      startsAt: row.startsAt,
      durationMinutes: row.durationMinutes,
      place: row.place,
      confirmationSent: row.confirmationSent,
      remindCustomer: row.remindCustomer,
      remindEmployee: row.remindEmployee,
      outcome: row.outcome,
      interest: row.interest,
      notes: row.notes,
      leadId: row.leadId,
      unitId: row.unitId,
      assignedMembershipId: row.assignedMembershipId,
    };
  }

  /** Everything in a window, oldest first; the app shows it as a week. */
  async list(ctx: AuthContext, from?: string, to?: string) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const rows = await tx.appointment.findMany({
        where: {
          tenantId: ctx.tenantId,
          deletedAt: null,
          ...(from || to
            ? {
                startsAt: {
                  ...(from ? { gte: new Date(from) } : {}),
                  ...(to ? { lte: new Date(to) } : {}),
                },
              }
            : {}),
        },
        orderBy: { startsAt: 'asc' },
        take: 300,
      });
      return rows.map((row) => this.serialize(row));
    });
  }

  async create(ctx: AuthContext, input: AppointmentInput) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const row = await tx.appointment.create({
        data: {
          tenantId: ctx.tenantId,
          title: input.title.trim(),
          leadName: input.leadName.trim(),
          ownerName: input.ownerName.trim(),
          type: input.type ?? 'viewing',
          startsAt: new Date(input.startsAt),
          durationMinutes: input.durationMinutes ?? 30,
          place: input.place.trim(),
          notes: input.notes?.trim() || null,
          remindCustomer: input.remindCustomer ?? false,
          remindEmployee: input.remindEmployee ?? false,
          leadId: input.leadId ?? null,
          unitId: input.unitId ?? null,
          assignedMembershipId: input.assignedMembershipId ?? ctx.membershipId ?? null,
          createdBy: ctx.membershipId || null,
        },
      });
      await this.audit.record(tx, ctx, {
        action: 'appointment.create',
        entityType: 'appointment',
        entityId: row.id,
        after: { title: row.title, startsAt: row.startsAt.toISOString() },
      });
      return this.serialize(row);
    });
  }

  async update(
    ctx: AuthContext,
    id: string,
    input: Partial<AppointmentInput> & AppointmentResultInput,
  ) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const existing = await tx.appointment.findFirst({
        where: { id, tenantId: ctx.tenantId, deletedAt: null },
      });
      if (!existing) throw AppError.notFound('الموعد مش موجود.');
      const row = await tx.appointment.update({
        where: { id },
        data: {
          ...(input.title ? { title: input.title.trim() } : {}),
          ...(input.leadName ? { leadName: input.leadName.trim() } : {}),
          ...(input.ownerName ? { ownerName: input.ownerName.trim() } : {}),
          ...(input.type ? { type: input.type } : {}),
          ...(input.startsAt ? { startsAt: new Date(input.startsAt) } : {}),
          ...(input.durationMinutes !== undefined
            ? { durationMinutes: input.durationMinutes }
            : {}),
          ...(input.place ? { place: input.place.trim() } : {}),
          ...(input.notes !== undefined ? { notes: input.notes?.trim() || null } : {}),
          ...(input.outcome !== undefined ? { outcome: input.outcome } : {}),
          ...(input.interest !== undefined ? { interest: input.interest } : {}),
          ...(input.remindCustomer !== undefined
            ? { remindCustomer: input.remindCustomer }
            : {}),
          ...(input.remindEmployee !== undefined
            ? { remindEmployee: input.remindEmployee }
            : {}),
          ...(input.leadId !== undefined ? { leadId: input.leadId } : {}),
          ...(input.unitId !== undefined ? { unitId: input.unitId } : {}),
        },
      });
      await this.audit.record(tx, ctx, {
        action: 'appointment.update',
        entityType: 'appointment',
        entityId: row.id,
        after: { outcome: row.outcome, interest: row.interest },
      });
      return this.serialize(row);
    });
  }

  async remove(ctx: AuthContext, id: string) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const existing = await tx.appointment.findFirst({
        where: { id, tenantId: ctx.tenantId, deletedAt: null },
      });
      if (!existing) throw AppError.notFound('الموعد مش موجود.');
      await tx.appointment.update({ where: { id }, data: { deletedAt: new Date() } });
      return { id };
    });
  }
}
