import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import { AuthContext } from '../../common/types/auth-context';
import { TenantService } from '../../common/tenant/tenant.service';
import { AuditService } from '../audit/audit.service';

export interface ProjectInput {
  name: string;
  city?: string;
  developer?: string;
  description?: string;
  status?: string;
}

export interface UnitInput {
  projectId: string;
  code: string;
  unitType?: string;
  bedrooms?: number;
  bathrooms?: number;
  areaSqm?: number;
  price: number;
  downPayment?: number;
  installmentYears?: number;
  status?: string;
  floor?: string;
  notes?: string;
}

@Injectable()
export class ProjectsService {
  constructor(
    private readonly tenant: TenantService,
    private readonly audit: AuditService,
  ) {}

  private project(row: Record<string, unknown>) {
    return {
      id: row.id,
      name: row.name,
      city: row.city,
      developer: row.developer,
      description: row.description,
      status: row.status,
      createdAt: row.createdAt,
    };
  }

  private unit(row: Record<string, unknown>) {
    return {
      id: row.id,
      projectId: row.projectId,
      code: row.code,
      unitType: row.unitType,
      bedrooms: row.bedrooms,
      bathrooms: row.bathrooms,
      areaSqm: row.areaSqm?.toString() ?? null,
      price: row.price?.toString() ?? '0',
      downPayment: row.downPayment?.toString() ?? null,
      installmentYears: row.installmentYears,
      status: row.status,
      floor: row.floor,
      notes: row.notes,
    };
  }

  async listProjects(ctx: AuthContext) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const rows = await tx.project.findMany({
        where: { tenantId: ctx.tenantId, deletedAt: null },
        orderBy: { createdAt: 'asc' },
      });
      const counts = await tx.unit.groupBy({
        by: ['projectId'],
        where: { tenantId: ctx.tenantId, deletedAt: null },
        _count: { _all: true },
      });
      return rows.map((row) => ({
        ...this.project(row),
        units: counts.find((c) => c.projectId === row.id)?._count._all ?? 0,
      }));
    });
  }

  async createProject(ctx: AuthContext, input: ProjectInput) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const row = await tx.project.create({
        data: {
          tenantId: ctx.tenantId,
          name: input.name.trim(),
          city: input.city?.trim() || null,
          developer: input.developer?.trim() || null,
          description: input.description?.trim() || null,
          status: input.status ?? 'active',
        },
      });
      await this.audit.record(tx, ctx, {
        action: 'project.create',
        entityType: 'project',
        entityId: row.id,
        after: { name: row.name },
      });
      return this.project(row);
    });
  }

  async updateProject(ctx: AuthContext, id: string, input: Partial<ProjectInput>) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const existing = await tx.project.findFirst({
        where: { id, tenantId: ctx.tenantId, deletedAt: null },
      });
      if (!existing) throw AppError.notFound('المشروع غير موجود.');
      const row = await tx.project.update({
        where: { id },
        data: {
          ...(input.name ? { name: input.name.trim() } : {}),
          ...(input.city !== undefined ? { city: input.city?.trim() || null } : {}),
          ...(input.developer !== undefined ? { developer: input.developer?.trim() || null } : {}),
          ...(input.description !== undefined ? { description: input.description?.trim() || null } : {}),
          ...(input.status ? { status: input.status } : {}),
        },
      });
      return this.project(row);
    });
  }

  async removeProject(ctx: AuthContext, id: string) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const existing = await tx.project.findFirst({
        where: { id, tenantId: ctx.tenantId, deletedAt: null },
      });
      if (!existing) throw AppError.notFound('المشروع غير موجود.');
      await tx.project.update({ where: { id }, data: { deletedAt: new Date() } });
      await this.audit.record(tx, ctx, {
        action: 'project.delete',
        entityType: 'project',
        entityId: id,
      });
      return { id };
    });
  }

  async listUnits(ctx: AuthContext, projectId?: string) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const rows = await tx.unit.findMany({
        where: {
          tenantId: ctx.tenantId,
          deletedAt: null,
          ...(projectId ? { projectId } : {}),
        },
        orderBy: { createdAt: 'asc' },
      });
      return rows.map((row) => this.unit(row));
    });
  }

  async createUnit(ctx: AuthContext, input: UnitInput) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const project = await tx.project.findFirst({
        where: { id: input.projectId, tenantId: ctx.tenantId, deletedAt: null },
      });
      if (!project) throw AppError.notFound('المشروع غير موجود.');
      const row = await tx.unit.create({
        data: {
          tenantId: ctx.tenantId,
          projectId: input.projectId,
          code: input.code.trim(),
          unitType: input.unitType ?? null,
          bedrooms: input.bedrooms ?? null,
          bathrooms: input.bathrooms ?? null,
          areaSqm: input.areaSqm ?? null,
          price: input.price,
          downPayment: input.downPayment ?? null,
          installmentYears: input.installmentYears ?? null,
          status: input.status ?? 'available',
          floor: input.floor?.trim() || null,
          notes: input.notes?.trim() || null,
        },
      });
      await this.audit.record(tx, ctx, {
        action: 'unit.create',
        entityType: 'unit',
        entityId: row.id,
        after: { code: row.code, price: row.price.toString() },
      });
      return this.unit(row);
    });
  }

  async updateUnit(ctx: AuthContext, id: string, input: Partial<UnitInput>) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const existing = await tx.unit.findFirst({
        where: { id, tenantId: ctx.tenantId, deletedAt: null },
      });
      if (!existing) throw AppError.notFound('الوحدة غير موجودة.');
      const row = await tx.unit.update({
        where: { id },
        data: {
          ...(input.code ? { code: input.code.trim() } : {}),
          ...(input.unitType !== undefined ? { unitType: input.unitType } : {}),
          ...(input.bedrooms !== undefined ? { bedrooms: input.bedrooms } : {}),
          ...(input.bathrooms !== undefined ? { bathrooms: input.bathrooms } : {}),
          ...(input.areaSqm !== undefined ? { areaSqm: input.areaSqm } : {}),
          ...(input.price !== undefined ? { price: input.price } : {}),
          ...(input.downPayment !== undefined ? { downPayment: input.downPayment } : {}),
          ...(input.installmentYears !== undefined
            ? { installmentYears: input.installmentYears }
            : {}),
          ...(input.status ? { status: input.status } : {}),
          ...(input.floor !== undefined ? { floor: input.floor?.trim() || null } : {}),
          ...(input.notes !== undefined ? { notes: input.notes?.trim() || null } : {}),
        },
      });
      return this.unit(row);
    });
  }

  async removeUnit(ctx: AuthContext, id: string) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const existing = await tx.unit.findFirst({
        where: { id, tenantId: ctx.tenantId, deletedAt: null },
      });
      if (!existing) throw AppError.notFound('الوحدة غير موجودة.');
      await tx.unit.update({ where: { id }, data: { deletedAt: new Date() } });
      return { id };
    });
  }

  /**
   * Units that fit a lead: same unit type when the lead named one, inside the
   * lead's budget, and in the project the lead asked about when it named one.
   * Available units only, cheapest first.
   */
  async matchForLead(ctx: AuthContext, leadId: string) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const lead = await tx.lead.findFirst({
        where: { id: leadId, tenantId: ctx.tenantId, deletedAt: null },
      });
      if (!lead) throw AppError.notFound('الليد غير موجود.');

      const budget = lead.budgetAmount ? Number(lead.budgetAmount.toString()) : null;
      const rows = await tx.unit.findMany({
        where: {
          tenantId: ctx.tenantId,
          deletedAt: null,
          status: 'available',
          ...(lead.unitType ? { unitType: lead.unitType } : {}),
          ...(budget ? { price: { lte: budget * 1.1 } } : {}),
        },
        include: { project: { select: { name: true, city: true } } },
        orderBy: { price: 'asc' },
        take: 20,
      });

      const wanted = (lead.projectName ?? '').trim();
      const ranked = rows
        .map((row) => ({
          ...this.unit(row),
          projectName: row.project.name,
          city: row.project.city,
          score:
            (wanted && row.project.name.includes(wanted) ? 2 : 0) +
            (lead.unitType && row.unitType === lead.unitType ? 2 : 0) +
            (budget && Number(row.price.toString()) <= budget ? 1 : 0),
        }))
        .sort((a, b) => b.score - a.score || Number(a.price) - Number(b.price));

      return ranked;
    });
  }
}
