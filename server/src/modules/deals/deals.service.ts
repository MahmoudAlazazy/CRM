import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { AppError } from '../../common/errors/app-error';
import { AuthContext } from '../../common/types/auth-context';
import { TenantService, TenantTx } from '../../common/tenant/tenant.service';
import { AuditService } from '../audit/audit.service';
import { CloseDealDto, CreateDealDto, ListDealsQueryDto, UpdateDealDto } from './dto/deal.dto';

const DEAL_INCLUDE = {
  stage: true,
  pipeline: true,
} satisfies Prisma.DealInclude;

/**
 * Deals are the sales the board tracks, and the only source of "achieved" for a
 * company goal: a deal counts once it is closed won, at its amount and won date.
 */
@Injectable()
export class DealsService {
  constructor(
    private readonly tenant: TenantService,
    private readonly audit: AuditService,
  ) {}

  async list(ctx: AuthContext, query: ListDealsQueryDto) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const limit = query.limit ?? 50;
      const where: Prisma.DealWhereInput = {
        tenantId: ctx.tenantId,
        deletedAt: null,
        ...(query.status ? { status: query.status } : {}),
        ...(query.pipelineId ? { pipelineId: query.pipelineId } : {}),
        ...(query.q ? { title: { contains: query.q, mode: 'insensitive' } } : {}),
      };
      const rows = await tx.deal.findMany({
        where,
        include: DEAL_INCLUDE,
        orderBy: [{ createdAt: 'desc' }],
        take: limit,
      });
      const total = await tx.deal.count({ where });
      return {
        data: rows.map((row) => this.serialize(row)),
        page: { limit, nextCursor: null, hasMore: rows.length === limit, total },
      };
    });
  }

  async get(ctx: AuthContext, dealId: string) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const deal = await tx.deal.findFirst({
        where: { id: dealId, tenantId: ctx.tenantId, deletedAt: null },
        include: DEAL_INCLUDE,
      });
      if (!deal) throw AppError.notFound('الصفقة غير موجودة.');
      return this.serialize(deal);
    });
  }

  async create(ctx: AuthContext, dto: CreateDealDto) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const pipeline = dto.pipelineId
        ? await tx.pipeline.findFirst({ where: { id: dto.pipelineId, tenantId: ctx.tenantId, deletedAt: null } })
        : await tx.pipeline.findFirst({
            where: { tenantId: ctx.tenantId, deletedAt: null, isActive: true },
            orderBy: [{ isDefault: 'desc' }, { position: 'asc' }],
          });
      if (!pipeline) throw AppError.validation([{ field: 'pipelineId', code: 'missing' }], 'مفيش بورد متاح.');

      const stage = dto.stageId
        ? await tx.pipelineStage.findFirst({
            where: { id: dto.stageId, tenantId: ctx.tenantId, pipelineId: pipeline.id },
          })
        : await tx.pipelineStage.findFirst({
            where: { tenantId: ctx.tenantId, pipelineId: pipeline.id, category: 'open', isActive: true },
            orderBy: { position: 'asc' },
          });
      if (!stage) throw AppError.validation([{ field: 'stageId', code: 'missing' }], 'مفيش مرحلة متاحة على البورد.');

      if (dto.ownerMembershipId) {
        const owner = await tx.membership.findFirst({
          where: { id: dto.ownerMembershipId, tenantId: ctx.tenantId, status: { not: 'removed' } },
          select: { id: true },
        });
        if (!owner) throw AppError.validation([{ field: 'ownerMembershipId', code: 'unknown' }], 'الموظف غير موجود.');
      }

      const counter = await tx.tenantCounter.upsert({
        where: { tenantId_key: { tenantId: ctx.tenantId, key: 'deal' } },
        create: { tenantId: ctx.tenantId, key: 'deal', value: 1 },
        update: { value: { increment: 1 } },
      });
      const reference = `D-${2000 + counter.value}`;
      const tenant = await tx.tenant.findFirstOrThrow({ where: { id: ctx.tenantId }, select: { defaultCurrency: true } });

      const deal = await tx.deal.create({
        data: {
          tenantId: ctx.tenantId,
          reference,
          title: dto.title,
          pipelineId: pipeline.id,
          stageId: stage.id,
          stageEnteredAt: new Date(),
          amount: dto.amount ?? null,
          currency: (dto.currency ?? tenant.defaultCurrency).toUpperCase(),
          probability: stage.probability,
          expectedCloseDate: dto.expectedCloseDate ? new Date(dto.expectedCloseDate) : null,
          status: 'open',
          ownerMembershipId: dto.ownerMembershipId ?? null,
          leadId: dto.leadId ?? null,
          createdBy: ctx.membershipId,
        },
        include: DEAL_INCLUDE,
      });

      await this.audit.record(tx, ctx, {
        action: 'deal.create',
        entityType: 'deal',
        entityId: deal.id,
        after: { reference: deal.reference, amount: deal.amount?.toString() ?? null },
      });

      return this.serialize(deal);
    });
  }

  async update(ctx: AuthContext, dealId: string, dto: UpdateDealDto) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const deal = await tx.deal.findFirst({ where: { id: dealId, tenantId: ctx.tenantId, deletedAt: null } });
      if (!deal) throw AppError.notFound('الصفقة غير موجودة.');
      if (deal.status !== 'open') throw AppError.conflict('الصفقة مقفولة. افتحها الأول لو محتاج تعدّل.');

      let probability: number | undefined = dto.probability;
      if (dto.stageId) {
        const stage = await tx.pipelineStage.findFirst({
          where: { id: dto.stageId, tenantId: ctx.tenantId, pipelineId: deal.pipelineId },
        });
        if (!stage) throw AppError.validation([{ field: 'stageId', code: 'unknown' }], 'المرحلة غير موجودة.');
        if (stage.category !== 'open') {
          throw AppError.validation([{ field: 'stageId', code: 'closed' }], 'اقفل الصفقة من زر الإغلاق مش بالمرحلة.');
        }
        probability = probability ?? stage.probability;
      }

      const updated = await tx.deal.update({
        where: { id: deal.id },
        data: {
          ...(dto.title !== undefined ? { title: dto.title } : {}),
          ...(dto.amount !== undefined ? { amount: dto.amount } : {}),
          ...(dto.currency !== undefined ? { currency: dto.currency.toUpperCase() } : {}),
          ...(dto.stageId !== undefined
            ? { stageId: dto.stageId, stageEnteredAt: new Date(), probability: probability ?? deal.probability }
            : {}),
          ...(probability !== undefined ? { probability } : {}),
          ...(dto.expectedCloseDate !== undefined ? { expectedCloseDate: new Date(dto.expectedCloseDate) } : {}),
          ...(dto.ownerMembershipId !== undefined ? { ownerMembershipId: dto.ownerMembershipId } : {}),
        },
        include: DEAL_INCLUDE,
      });

      await this.audit.record(tx, ctx, {
        action: 'deal.update',
        entityType: 'deal',
        entityId: deal.id,
        before: { amount: deal.amount?.toString() ?? null, stageId: deal.stageId },
        after: { amount: updated.amount?.toString() ?? null, stageId: updated.stageId },
      });

      return this.serialize(updated);
    });
  }

  /** Closing a deal is what moves the goal: it stamps won_at / lost_at and closed_at. */
  async close(ctx: AuthContext, dealId: string, dto: CloseDealDto) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const deal = await tx.deal.findFirst({ where: { id: dealId, tenantId: ctx.tenantId, deletedAt: null } });
      if (!deal) throw AppError.notFound('الصفقة غير موجودة.');
      if (deal.status !== 'open') throw AppError.conflict('الصفقة مقفولة بالفعل.');

      const now = new Date();
      const targetCategory = dto.outcome === 'won' ? 'won' : 'lost';
      const closedStage = await tx.pipelineStage.findFirst({
        where: { tenantId: ctx.tenantId, pipelineId: deal.pipelineId, category: targetCategory },
        orderBy: { position: 'asc' },
      });

      const updated = await tx.deal.update({
        where: { id: deal.id },
        data: {
          status: dto.outcome,
          closedAt: now,
          ...(dto.outcome === 'won' ? { wonAt: now, probability: 100 } : { lostAt: now, lostReason: dto.lostReason ?? null }),
          ...(dto.amount !== undefined ? { amount: dto.amount } : {}),
          ...(closedStage ? { stageId: closedStage.id, stageEnteredAt: now } : {}),
        },
        include: DEAL_INCLUDE,
      });

      await this.audit.record(tx, ctx, {
        action: `deal.close_${dto.outcome}`,
        entityType: 'deal',
        entityId: deal.id,
        before: { status: deal.status, amount: deal.amount?.toString() ?? null },
        after: { status: updated.status, amount: updated.amount?.toString() ?? null, closedAt: now.toISOString() },
      });

      return this.serialize(updated);
    });
  }

  private serialize(deal: Prisma.DealGetPayload<{ include: typeof DEAL_INCLUDE }>) {
    return {
      id: deal.id,
      reference: deal.reference,
      title: deal.title,
      status: deal.status,
      amount: deal.amount === null ? null : Number(deal.amount),
      currency: deal.currency,
      probability: deal.probability,
      expectedCloseDate: deal.expectedCloseDate,
      wonAt: deal.wonAt,
      lostAt: deal.lostAt,
      closedAt: deal.closedAt,
      lostReason: deal.lostReason,
      stage: deal.stage ? { id: deal.stage.id, key: deal.stage.key, name: deal.stage.name, category: deal.stage.category } : null,
      pipeline: deal.pipeline ? { id: deal.pipeline.id, name: deal.pipeline.name } : null,
      ownerMembershipId: deal.ownerMembershipId,
      createdAt: deal.createdAt,
      updatedAt: deal.updatedAt,
    };
  }
}
