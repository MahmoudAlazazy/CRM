import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { AppError } from '../../common/errors/app-error';
import { AuthContext } from '../../common/types/auth-context';
import { TenantService, TenantTx } from '../../common/tenant/tenant.service';
import {
  decodeCursor,
  encodeCursor,
  PageQueryDto,
  parseSort,
} from '../../common/http/pagination';
import { normalizePhone } from '../../common/phone';
import { AuditService } from '../audit/audit.service';
import { WorkflowsService } from '../workflows/workflows.service';
import { CreateLeadDto, ListLeadsQueryDto, UpdateLeadDto } from './dto/lead.dto';

const LEAD_INCLUDE = {
  stage: true,
  pipeline: true,
  owner: { include: { user: { select: { id: true, fullName: true, email: true } } } },
} satisfies Prisma.LeadInclude;

const SORTABLE = ['createdAt', 'updatedAt', 'lastActivityAt', 'fullName', 'stageEnteredAt', 'budgetAmount'];

@Injectable()
export class LeadsService {
  constructor(
    private readonly tenant: TenantService,
    private readonly audit: AuditService,
    private readonly workflows: WorkflowsService,
  ) {}

  async list(ctx: AuthContext, query: ListLeadsQueryDto) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const { field, direction } = parseSort(query.sort, SORTABLE, '-createdAt');
      const where = await this.buildWhere(tx, ctx, query);

      let scoped: Prisma.LeadWhereInput = where;
      if (query.cursor) {
        const cursor = decodeCursor(query.cursor, field);
        const value = ['createdAt', 'updatedAt', 'lastActivityAt', 'stageEnteredAt'].includes(field)
          ? new Date(String(cursor.v))
          : (cursor.v as string | number);
        const op = direction === 'desc' ? 'lt' : 'gt';
        scoped = {
          AND: [
            where,
            {
              OR: [
                { [field]: { [op]: value } } as Prisma.LeadWhereInput,
                { [field]: value, id: { [op]: cursor.i } } as Prisma.LeadWhereInput,
              ],
            },
          ],
        };
      }

      const rows = await tx.lead.findMany({
        where: scoped,
        include: LEAD_INCLUDE,
        orderBy: [{ [field]: direction } as Prisma.LeadOrderByWithRelationInput, { id: direction }],
        take: query.limit + 1,
      });
      const hasMore = rows.length > query.limit;
      const page = rows.slice(0, query.limit);
      const last = page[page.length - 1];
      const total = query.withCount === 'true' ? await tx.lead.count({ where }) : undefined;

      return {
        data: page.map((row) => this.serialize(row)),
        page: {
          limit: query.limit,
          nextCursor:
            hasMore && last
              ? encodeCursor({ f: field, v: this.sortValue(last, field), i: last.id })
              : null,
          hasMore,
          ...(total !== undefined ? { total } : {}),
        },
      };
    });
  }

  async get(ctx: AuthContext, leadId: string) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const lead = await tx.lead.findFirst({
        where: { id: leadId, tenantId: ctx.tenantId, deletedAt: null },
        include: LEAD_INCLUDE,
      });
      if (!lead) throw AppError.notFound('الليد غير موجود أو لا تملك صلاحية الوصول إليه.');

      const [activities, openTasks, notes] = await Promise.all([
        tx.activity.count({ where: { tenantId: ctx.tenantId, leadId } }),
        tx.task.count({ where: { tenantId: ctx.tenantId, leadId, status: { in: ['open', 'in_progress'] }, deletedAt: null } }),
        tx.note.count({ where: { tenantId: ctx.tenantId, leadId, deletedAt: null } }),
      ]);
      return { ...this.serialize(lead), counts: { activities, openTasks, notes } };
    });
  }

  async create(ctx: AuthContext, dto: CreateLeadDto) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const phoneE164 = normalizePhone(dto.phone);
      if (!phoneE164) {
        throw AppError.validation([{ field: 'phone', code: 'invalid' }], 'رقم الهاتف غير صالح.');
      }

      const pipeline = await this.resolvePipeline(tx, ctx, dto.pipelineId);
      const stage = dto.stageId
        ? await this.resolveStage(tx, ctx, dto.stageId)
        : await this.firstOpenStage(tx, ctx, pipeline.id);

      if (dto.ownerMembershipId) await this.assertMembership(tx, ctx, dto.ownerMembershipId);

      const duplicates = await this.findDuplicates(tx, ctx, phoneE164, dto.fullName);
      const reference = await this.nextReference(tx, ctx.tenantId, 'lead');

      const lead = await tx.lead.create({
        data: {
          tenantId: ctx.tenantId,
          reference,
          fullName: dto.fullName.trim(),
          phoneE164,
          phoneRaw: dto.phone.trim(),
          phoneSecondaryE164: dto.phoneSecondary ? normalizePhone(dto.phoneSecondary) : null,
          email: dto.email?.trim().toLowerCase() ?? null,
          source: dto.source ?? 'manual',
          sourceDetail: dto.sourceDetail ?? null,
          ownerMembershipId: dto.ownerMembershipId ?? null,
          pipelineId: pipeline.id,
          stageId: stage.id,
          stageEnteredAt: new Date(),
          status: 'open',
          score: dto.score ?? null,
          budgetAmount: dto.budgetAmount ?? null,
          budgetCurrency: dto.budgetAmount !== undefined ? (dto.budgetCurrency ?? pipeline.tenantCurrency) : null,
          requirement: dto.requirement ?? null,
          unitType: dto.unitType ?? null,
          projectName: dto.projectName ?? null,
          createdBy: ctx.membershipId,
        },
        include: LEAD_INCLUDE,
      });

      await this.audit.record(tx, ctx, {
        action: 'lead.create',
        entityType: 'lead',
        entityId: lead.id,
        after: { reference: lead.reference, stageId: lead.stageId },
      });

      return { ...this.serialize(lead), duplicateCandidates: duplicates };
    }).then(async (created) => {
      await this.workflows.dispatch(ctx, 'lead.created', created.id);
      return created;
    });
  }

  async update(ctx: AuthContext, leadId: string, dto: UpdateLeadDto) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const existing = await this.findLead(tx, ctx, leadId);
      if (dto.stageId) await this.resolveStage(tx, ctx, dto.stageId);
      if (dto.ownerMembershipId) await this.assertMembership(tx, ctx, dto.ownerMembershipId);

      const lead = await tx.lead.update({
        where: { tenantId_id: { tenantId: ctx.tenantId, id: existing.id } },
        data: {
          ...(dto.fullName !== undefined ? { fullName: dto.fullName.trim() } : {}),
          ...(dto.phone !== undefined
            ? { phoneE164: normalizePhone(dto.phone), phoneRaw: dto.phone.trim() }
            : {}),
          ...(dto.phoneSecondary !== undefined
            ? { phoneSecondaryE164: dto.phoneSecondary ? normalizePhone(dto.phoneSecondary) : null }
            : {}),
          ...(dto.email !== undefined ? { email: dto.email?.trim().toLowerCase() ?? null } : {}),
          ...(dto.source !== undefined ? { source: dto.source } : {}),
          ...(dto.sourceDetail !== undefined ? { sourceDetail: dto.sourceDetail } : {}),
          ...(dto.ownerMembershipId !== undefined ? { ownerMembershipId: dto.ownerMembershipId } : {}),
          ...(dto.stageId !== undefined ? { stageId: dto.stageId, stageEnteredAt: new Date() } : {}),
          ...(dto.budgetAmount !== undefined
            ? { budgetAmount: dto.budgetAmount, budgetCurrency: dto.budgetCurrency ?? existing.budgetCurrency ?? 'EGP' }
            : dto.budgetCurrency !== undefined
              ? { budgetCurrency: dto.budgetCurrency }
              : {}),
          ...(dto.requirement !== undefined ? { requirement: dto.requirement } : {}),
          ...(dto.unitType !== undefined ? { unitType: dto.unitType } : {}),
          ...(dto.projectName !== undefined ? { projectName: dto.projectName } : {}),
          ...(dto.score !== undefined ? { score: dto.score } : {}),
        },
        include: LEAD_INCLUDE,
      });

      await this.audit.record(tx, ctx, {
        action: 'lead.update',
        entityType: 'lead',
        entityId: lead.id,
        changedFields: Object.keys(dto),
      });
      return this.serialize(lead);
    });
  }

  async remove(ctx: AuthContext, leadId: string) {
    await this.tenant.run(ctx.tenantId, async (tx) => {
      const lead = await this.findLead(tx, ctx, leadId);
      await tx.lead.update({
        where: { tenantId_id: { tenantId: ctx.tenantId, id: lead.id } },
        data: { deletedAt: new Date() },
      });
      await this.audit.record(tx, ctx, { action: 'lead.delete', entityType: 'lead', entityId: lead.id });
    });
    return null;
  }

  async assign(ctx: AuthContext, leadId: string, ownerMembershipId?: string | null) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const lead = await this.findLead(tx, ctx, leadId);
      if (ownerMembershipId) await this.assertMembership(tx, ctx, ownerMembershipId);

      const updated = await tx.lead.update({
        where: { tenantId_id: { tenantId: ctx.tenantId, id: lead.id } },
        data: { ownerMembershipId: ownerMembershipId ?? null },
        include: LEAD_INCLUDE,
      });
      await this.audit.record(tx, ctx, {
        action: 'lead.assign',
        entityType: 'lead',
        entityId: lead.id,
        before: { ownerMembershipId: lead.ownerMembershipId },
        after: { ownerMembershipId: ownerMembershipId ?? null },
      });
      return this.serialize(updated);
    });
  }

  async moveStage(ctx: AuthContext, leadId: string, stageId: string) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const lead = await this.findLead(tx, ctx, leadId);
      const stage = await this.resolveStage(tx, ctx, stageId);
      if (lead.stageId === stage.id) {
        return {
          serialized: this.serialize(
            await tx.lead.findUniqueOrThrow({ where: { id: lead.id }, include: LEAD_INCLUDE }),
          ),
          stageKey: stage.key,
          unchanged: true,
        };
      }

      const updated = await tx.lead.update({
        where: { tenantId_id: { tenantId: ctx.tenantId, id: lead.id } },
        data: { stageId: stage.id, stageEnteredAt: new Date() },
        include: LEAD_INCLUDE,
      });
      await tx.activity.create({
        data: {
          tenantId: ctx.tenantId,
          type: 'stage_change',
          subject: `انتقل إلى ${stage.name}`,
          occurredAt: new Date(),
          leadId: lead.id,
          ownerMembershipId: ctx.membershipId,
          createdBy: ctx.membershipId,
          source: 'manual',
        },
      });
      await this.audit.record(tx, ctx, {
        action: 'lead.stage_change',
        entityType: 'lead',
        entityId: lead.id,
        before: { stageId: lead.stageId },
        after: { stageId: stage.id },
      });
      return { serialized: this.serialize(updated), stageKey: stage.key, unchanged: false };
    }).then(async (result) => {
      if (!result.unchanged) {
        await this.workflows.dispatch(ctx, 'lead.stage_changed', result.serialized.id, {
          stageKey: result.stageKey,
        });
      }
      return result.serialized;
    });
  }

  async lose(ctx: AuthContext, leadId: string, reason: string) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const lead = await this.findLead(tx, ctx, leadId);
      const lostStage = await tx.pipelineStage.findFirst({
        where: { tenantId: ctx.tenantId, pipelineId: lead.pipelineId, category: 'lost', isActive: true },
        orderBy: { position: 'asc' },
      });
      const updated = await tx.lead.update({
        where: { tenantId_id: { tenantId: ctx.tenantId, id: lead.id } },
        data: {
          status: 'lost',
          lostReason: reason,
          ...(lostStage ? { stageId: lostStage.id, stageEnteredAt: new Date() } : {}),
        },
        include: LEAD_INCLUDE,
      });
      await this.audit.record(tx, ctx, {
        action: 'lead.lose',
        entityType: 'lead',
        entityId: lead.id,
        after: { reason },
      });
      return this.serialize(updated);
    });
  }

  async duplicates(ctx: AuthContext, phone?: string, name?: string) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      if (!phone && !name) {
        throw AppError.validation([{ field: 'phone', code: 'required' }], 'أرسل رقماً أو اسماً للبحث.');
      }
      const phoneE164 = phone ? normalizePhone(phone) : null;
      const rows = await tx.lead.findMany({
        where: {
          tenantId: ctx.tenantId,
          deletedAt: null,
          OR: [
            ...(phoneE164 ? [{ phoneE164 }, { phoneSecondaryE164: phoneE164 }] : []),
            ...(name ? [{ fullName: { contains: name, mode: 'insensitive' as const } }] : []),
          ],
        },
        include: LEAD_INCLUDE,
        take: 10,
      });
      return rows.map((row) => ({
        ...this.serialize(row),
        matchReason: phoneE164 && (row.phoneE164 === phoneE164 || row.phoneSecondaryE164 === phoneE164) ? 'phone' : 'name',
      }));
    });
  }

  async findLead(tx: TenantTx, ctx: AuthContext, leadId: string) {
    const lead = await tx.lead.findFirst({
      where: { id: leadId, tenantId: ctx.tenantId, deletedAt: null },
    });
    if (!lead) throw AppError.notFound('الليد غير موجود أو لا تملك صلاحية الوصول إليه.');
    return lead;
  }

  private async buildWhere(tx: TenantTx, ctx: AuthContext, query: ListLeadsQueryDto) {
    const where: Prisma.LeadWhereInput = {
      tenantId: ctx.tenantId,
      deletedAt: null,
      ...(query.status ? { status: query.status } : {}),
      ...(query.source ? { source: query.source } : {}),
      ...(query.projectName ? { projectName: { contains: query.projectName, mode: 'insensitive' } } : {}),
      ...(query.q
        ? {
            OR: [
              { fullName: { contains: query.q, mode: 'insensitive' } },
              { phoneE164: { contains: query.q } },
              { phoneRaw: { contains: query.q } },
              { requirement: { contains: query.q, mode: 'insensitive' } },
            ],
          }
        : {}),
    };

    if (query.stage) {
      const stage = await tx.pipelineStage.findFirst({
        where: { tenantId: ctx.tenantId, OR: [{ id: this.asUuid(query.stage) }, { key: query.stage }] },
      });
      where.stageId = stage ? stage.id : '00000000-0000-0000-0000-000000000000';
    }
    if (query.owner) {
      if (query.owner === 'me') where.ownerMembershipId = ctx.membershipId;
      else if (query.owner === 'unassigned') where.ownerMembershipId = null;
      else where.ownerMembershipId = query.owner;
    }
    return where;
  }

  private async resolvePipeline(tx: TenantTx, ctx: AuthContext, pipelineId?: string) {
    const pipeline = pipelineId
      ? await tx.pipeline.findFirst({ where: { id: pipelineId, tenantId: ctx.tenantId, deletedAt: null } })
      : await tx.pipeline.findFirst({
          where: { tenantId: ctx.tenantId, entityType: 'lead', deletedAt: null },
          orderBy: [{ isDefault: 'desc' }, { position: 'asc' }],
        });
    if (!pipeline) throw AppError.conflict('لا يوجد مسار بيع مُهيّأ لهذه الشركة.');
    const tenantRow = await tx.tenant.findUnique({ where: { id: ctx.tenantId }, select: { defaultCurrency: true } });
    return { ...pipeline, tenantCurrency: tenantRow?.defaultCurrency ?? 'EGP' };
  }

  private async resolveStage(tx: TenantTx, ctx: AuthContext, stageId: string) {
    const stage = await tx.pipelineStage.findFirst({
      where: { tenantId: ctx.tenantId, OR: [{ id: this.asUuid(stageId) }, { key: stageId }] },
    });
    if (!stage) throw AppError.notFound('المرحلة غير موجودة.');
    return stage;
  }

  private async firstOpenStage(tx: TenantTx, ctx: AuthContext, pipelineId: string) {
    const stage = await tx.pipelineStage.findFirst({
      where: { tenantId: ctx.tenantId, pipelineId, category: 'open', isActive: true },
      orderBy: { position: 'asc' },
    });
    if (!stage) throw AppError.conflict('لا توجد مرحلة مفتوحة في مسار البيع.');
    return stage;
  }

  private async assertMembership(tx: TenantTx, ctx: AuthContext, membershipId: string) {
    const membership = await tx.membership.findFirst({
      where: { id: membershipId, tenantId: ctx.tenantId, status: 'active' },
    });
    if (!membership) throw AppError.notFound('الموظف غير موجود في شركتك.');
    return membership;
  }

  private async findDuplicates(tx: TenantTx, ctx: AuthContext, phoneE164: string, fullName: string) {
    const rows = await tx.lead.findMany({
      where: {
        tenantId: ctx.tenantId,
        deletedAt: null,
        OR: [{ phoneE164 }, { phoneSecondaryE164: phoneE164 }, { fullName: { equals: fullName.trim(), mode: 'insensitive' } }],
      },
      select: { id: true, fullName: true, reference: true, phoneE164: true },
      take: 5,
    });
    return rows.map((row) => ({
      id: row.id,
      reference: row.reference,
      fullName: row.fullName,
      matchReason: row.phoneE164 === phoneE164 ? 'phone' : 'name',
    }));
  }

  private async nextReference(tx: TenantTx, tenantId: string, key: string): Promise<string> {
    const counter = await tx.tenantCounter.upsert({
      where: { tenantId_key: { tenantId, key } },
      create: { tenantId, key, value: 1 },
      update: { value: { increment: 1 } },
    });
    return key === 'lead' ? `L-${1000 + counter.value}` : `D-${2000 + counter.value}`;
  }

  private asUuid(value: string): string {
    return /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i.test(value)
      ? value
      : '00000000-0000-0000-0000-000000000000';
  }

  private sortValue(lead: Record<string, unknown>, field: string): unknown {
    const value = lead[field];
    return value instanceof Date ? value.toISOString() : value;
  }

  serialize(lead: {
    id: string;
    reference: string;
    fullName: string;
    phoneE164: string | null;
    phoneRaw: string | null;
    phoneSecondaryE164: string | null;
    email: string | null;
    source: string;
    sourceDetail: string | null;
    status: string;
    score: number | null;
    budgetAmount: Prisma.Decimal | null;
    budgetCurrency: string | null;
    requirement: string | null;
    unitType: string | null;
    projectName: string | null;
    lostReason: string | null;
    stageEnteredAt: Date;
    lastActivityAt: Date | null;
    convertedContactId: string | null;
    convertedDealId: string | null;
    createdAt: Date;
    updatedAt: Date;
    ownerMembershipId: string | null;
    stage?: { id: string; key: string; name: string; category: string; position: number } | null;
    pipeline?: { id: string; name: string } | null;
    owner?: { id: string; user: { id: string; fullName: string } } | null;
  }) {
    return {
      id: lead.id,
      reference: lead.reference,
      fullName: lead.fullName,
      phone: lead.phoneE164,
      phoneRaw: lead.phoneRaw,
      phoneSecondary: lead.phoneSecondaryE164,
      email: lead.email,
      source: lead.source,
      sourceDetail: lead.sourceDetail,
      status: lead.status,
      score: lead.score,
      budget: {
        amount: lead.budgetAmount ? lead.budgetAmount.toString() : null,
        currency: lead.budgetCurrency,
      },
      requirement: lead.requirement,
      unitType: lead.unitType,
      projectName: lead.projectName,
      lostReason: lead.lostReason,
      stage: lead.stage
        ? { id: lead.stage.id, key: lead.stage.key, name: lead.stage.name, category: lead.stage.category, position: lead.stage.position }
        : null,
      pipeline: lead.pipeline ? { id: lead.pipeline.id, name: lead.pipeline.name } : null,
      owner: lead.owner
        ? { membershipId: lead.owner.id, fullName: lead.owner.user.fullName, userId: lead.owner.user.id }
        : null,
      stageEnteredAt: lead.stageEnteredAt,
      lastActivityAt: lead.lastActivityAt,
      convertedContactId: lead.convertedContactId,
      convertedDealId: lead.convertedDealId,
      createdAt: lead.createdAt,
      updatedAt: lead.updatedAt,
    };
  }
}
