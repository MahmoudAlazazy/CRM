import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import { AuthContext } from '../../common/types/auth-context';
import { TenantService } from '../../common/tenant/tenant.service';

@Injectable()
export class PipelinesService {
  constructor(private readonly tenant: TenantService) {}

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
