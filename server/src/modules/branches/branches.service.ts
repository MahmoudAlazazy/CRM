import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import { AuthContext } from '../../common/types/auth-context';
import { TenantService } from '../../common/tenant/tenant.service';
import { AuditService } from '../audit/audit.service';

export interface BranchInput {
  name: string;
  city?: string;
  address?: string;
  phone?: string;
  isMain?: boolean;
}

@Injectable()
export class BranchesService {
  constructor(
    private readonly tenant: TenantService,
    private readonly audit: AuditService,
  ) {}

  async list(ctx: AuthContext) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const rows = await tx.branch.findMany({
        where: { tenantId: ctx.tenantId, deletedAt: null },
        orderBy: [{ isMain: 'desc' }, { createdAt: 'asc' }],
      });
      return { data: rows.map((row) => this.serialize(row)) };
    });
  }

  async create(ctx: AuthContext, input: BranchInput) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const count = await tx.branch.count({ where: { tenantId: ctx.tenantId, deletedAt: null } });
      const row = await tx.branch.create({
        data: {
          tenantId: ctx.tenantId,
          name: input.name.trim(),
          city: input.city?.trim() || null,
          address: input.address?.trim() || null,
          phone: input.phone?.trim() || null,
          isMain: input.isMain ?? count === 0,
        },
      });
      await this.audit.record(tx, ctx, {
        action: 'branch.create',
        entityType: 'branch',
        entityId: row.id,
        after: { name: row.name },
      });
      return this.serialize(row);
    });
  }

  async update(ctx: AuthContext, id: string, input: Partial<BranchInput>) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const existing = await tx.branch.findFirst({
        where: { id, tenantId: ctx.tenantId, deletedAt: null },
      });
      if (!existing) {
        throw new AppError(404, 'NOT_FOUND', 'الفرع مش موجود.');
      }
      const row = await tx.branch.update({
        where: { id },
        data: {
          ...(input.name !== undefined ? { name: input.name.trim() } : {}),
          ...(input.city !== undefined ? { city: input.city?.trim() || null } : {}),
          ...(input.address !== undefined ? { address: input.address?.trim() || null } : {}),
          ...(input.phone !== undefined ? { phone: input.phone?.trim() || null } : {}),
          ...(input.isMain !== undefined ? { isMain: input.isMain } : {}),
        },
      });
      await this.audit.record(tx, ctx, {
        action: 'branch.update',
        entityType: 'branch',
        entityId: row.id,
      });
      return this.serialize(row);
    });
  }

  async remove(ctx: AuthContext, id: string) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const existing = await tx.branch.findFirst({
        where: { id, tenantId: ctx.tenantId, deletedAt: null },
      });
      if (!existing) {
        throw new AppError(404, 'NOT_FOUND', 'الفرع مش موجود.');
      }
      await tx.branch.update({ where: { id }, data: { deletedAt: new Date() } });
      await this.audit.record(tx, ctx, {
        action: 'branch.delete',
        entityType: 'branch',
        entityId: id,
      });
      return { id, deleted: true };
    });
  }

  private serialize(row: {
    id: string;
    name: string;
    city: string | null;
    address: string | null;
    phone: string | null;
    isMain: boolean;
    createdAt: Date;
  }) {
    return {
      id: row.id,
      name: row.name,
      city: row.city,
      address: row.address,
      phone: row.phone,
      isMain: row.isMain,
      createdAt: row.createdAt,
    };
  }
}
