import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import { AuthContext } from '../../common/types/auth-context';
import { TenantService } from '../../common/tenant/tenant.service';

@Injectable()
export class PipelinesService {
  constructor(private readonly tenant: TenantService) {}

  /** Adds a stage at the end of the board. */
  async createStage(
    ctx: AuthContext,
    pipelineId: string,
    input: { name: string; category?: string; probability?: number },
  ) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const pipeline = await tx.pipeline.findFirst({
        where: { id: pipelineId, tenantId: ctx.tenantId, deletedAt: null },
      });
      if (!pipeline) {
        throw new AppError(404, 'NOT_FOUND', 'المسار مش موجود.');
      }
      const last = await tx.pipelineStage.findFirst({
        where: { tenantId: ctx.tenantId, pipelineId },
        orderBy: { position: 'desc' },
      });
      const stage = await tx.pipelineStage.create({
        data: {
          tenantId: ctx.tenantId,
          pipelineId,
          key: `stage_${Date.now().toString(36)}`,
          name: input.name.trim(),
          position: (last?.position ?? -1) + 1,
          category: input.category ?? 'open',
          probability: input.probability ?? 0,
        },
      });
      return { id: stage.id, key: stage.key, name: stage.name, position: stage.position };
    });
  }

  /** Renames or re-categorises a stage. */
  async updateStage(
    ctx: AuthContext,
    pipelineId: string,
    stageId: string,
    input: { name?: string; category?: string; probability?: number },
  ) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const stage = await tx.pipelineStage.findFirst({
        where: { id: stageId, pipelineId, tenantId: ctx.tenantId },
      });
      if (!stage) {
        throw new AppError(404, 'NOT_FOUND', 'المرحلة مش موجودة.');
      }
      const updated = await tx.pipelineStage.update({
        where: { id: stageId },
        data: {
          ...(input.name !== undefined ? { name: input.name.trim() } : {}),
          ...(input.category !== undefined ? { category: input.category } : {}),
          ...(input.probability !== undefined ? { probability: input.probability } : {}),
        },
      });
      return { id: updated.id, name: updated.name, position: updated.position };
    });
  }

  /** Takes a stage off the board. Leads on it keep their history, so the row is
   * only switched off, never deleted. */
  async removeStage(ctx: AuthContext, pipelineId: string, stageId: string) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const stage = await tx.pipelineStage.findFirst({
        where: { id: stageId, pipelineId, tenantId: ctx.tenantId },
      });
      if (!stage) {
        throw new AppError(404, 'NOT_FOUND', 'المرحلة مش موجودة.');
      }
      await tx.pipelineStage.update({ where: { id: stageId }, data: { isActive: false } });
      return { id: stageId, deleted: true };
    });
  }

  async list(ctx: AuthContext) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const pipelines = await tx.pipeline.findMany({
        where: { tenantId: ctx.tenantId, deletedAt: null },
        include: { stages: { where: { isActive: true }, orderBy: { position: 'asc' } } },
        orderBy: [{ isDefault: 'desc' }, { position: 'asc' }],
      });
      const counts = await tx.lead.groupBy({
        by: ['stageId'],
        where: { tenantId: ctx.tenantId, deletedAt: null },
        _count: { _all: true },
      });
      const byStage = new Map(counts.map((row) => [row.stageId, row._count._all]));
      return pipelines.map((pipeline) => ({
        id: pipeline.id,
        name: pipeline.name,
        entityType: pipeline.entityType,
        isDefault: pipeline.isDefault,
        stages: pipeline.stages.map((stage) => ({
          id: stage.id,
          key: stage.key,
          name: stage.name,
          position: stage.position,
          category: stage.category,
          probability: stage.probability,
          slaHours: stage.slaHours,
          leadCount: byStage.get(stage.id) ?? 0,
        })),
      }));
    });
  }

  async board(ctx: AuthContext, pipelineId: string, perColumn = 20) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const pipeline = await tx.pipeline.findFirst({
        where: { id: pipelineId, tenantId: ctx.tenantId, deletedAt: null },
        include: { stages: { where: { isActive: true }, orderBy: { position: 'asc' } } },
      });
      if (!pipeline) throw AppError.notFound('المسار غير موجود.');

      const columns = [];
      for (const stage of pipeline.stages) {
        const leads = await tx.lead.findMany({
          where: { tenantId: ctx.tenantId, stageId: stage.id, deletedAt: null },
          orderBy: { stageEnteredAt: 'desc' },
          take: perColumn,
          include: {
            owner: { include: { user: { select: { fullName: true } } } },
          },
        });
        const total = await tx.lead.count({
          where: { tenantId: ctx.tenantId, stageId: stage.id, deletedAt: null },
        });
        columns.push({
          stage: { id: stage.id, key: stage.key, name: stage.name, category: stage.category, probability: stage.probability },
          total,
          cards: leads.map((lead) => ({
            id: lead.id,
            reference: lead.reference,
            fullName: lead.fullName,
            phone: lead.phoneE164,
            budget: { amount: lead.budgetAmount?.toString() ?? null, currency: lead.budgetCurrency },
            owner: lead.owner ? { membershipId: lead.owner.id, fullName: lead.owner.user.fullName } : null,
            stageEnteredAt: lead.stageEnteredAt,
            lastActivityAt: lead.lastActivityAt,
          })),
        });
      }
      return { id: pipeline.id, name: pipeline.name, columns };
    });
  }
}
