import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { AppError } from '../../common/errors/app-error';
import { AuthContext } from '../../common/types/auth-context';
import { PrismaService } from '../../prisma/prisma.service';
import { TenantService } from '../../common/tenant/tenant.service';
import { AuditService } from '../audit/audit.service';
import { AssignSubscriptionDto, CreatePlanDto, UpdatePlanDto } from './dto/billing.dto';

const PLAN_INCLUDE = { limits: { orderBy: { key: 'asc' } } } as const;

/**
 * Plans, their limits and each company's subscription.
 *
 * Prices are rows (user decision, 2026-12-18): nothing here holds a price constant.
 * The catalogue is read by every signed-in company; only the platform owner writes it.
 */
@Injectable()
export class BillingService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly tenant: TenantService,
    private readonly audit: AuditService,
  ) {}

  /** The tenant's own subscription, its plan, the usage counters and the public catalogue. */
  async mine(ctx: AuthContext) {
    const [subscription, plans, usage] = await Promise.all([
      this.tenant.run(ctx.tenantId, async (tx) => {
        const row = await tx.subscription.findFirst({
          where: { tenantId: ctx.tenantId, status: { in: ['trial', 'active', 'past_due'] } },
          include: { plan: { include: PLAN_INCLUDE } },
          orderBy: { createdAt: 'desc' },
        });
        if (row) return row;

        // A tenant seeded before billing existed: fall back to its plan_code.
        const tenantRow = await tx.tenant.findUniqueOrThrow({ where: { id: ctx.tenantId } });
        if (!tenantRow.planCode) return null;
        const plan = await tx.plan.findUnique({
          where: { code: tenantRow.planCode },
          include: PLAN_INCLUDE,
        });
        if (!plan) return null;
        return {
          id: 'legacy',
          tenantId: ctx.tenantId,
          planId: plan.id,
          status: tenantRow.status === 'trial' ? 'trial' : 'active',
          startedAt: tenantRow.createdAt,
          trialEndsAt: tenantRow.trialEndsAt,
          currentPeriodEnd: null,
          discountPercent: new Prisma.Decimal(0),
          priceOverride: null,
          note: null,
          createdBy: null,
          createdAt: tenantRow.createdAt,
          updatedAt: tenantRow.updatedAt,
          plan,
        };
      }),
      this.prisma.plan.findMany({
        where: { isPublic: true, isActive: true },
        include: PLAN_INCLUDE,
        orderBy: { position: 'asc' },
      }),
      this.usage(ctx),
    ]);

    return {
      subscription: subscription
        ? {
            id: subscription.id,
            status: subscription.status,
            startedAt: subscription.startedAt,
            trialEndsAt: subscription.trialEndsAt,
            currentPeriodEnd: subscription.currentPeriodEnd,
            daysLeft: this.daysLeft(
              subscription.status === 'trial' ? subscription.trialEndsAt : subscription.currentPeriodEnd,
            ),
            discountPercent: subscription.discountPercent.toString(),
            priceOverride: subscription.priceOverride?.toString() ?? null,
            note: subscription.note,
          }
        : null,
      plan: subscription ? this.serializePlan(subscription.plan) : null,
      plans: plans.map((plan) => this.serializePlan(plan)),
      usage,
    };
  }

  /** Counters the limits are measured against. Messages have no table yet. */
  private async usage(ctx: AuthContext) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const [users, leads] = await Promise.all([
        tx.membership.count({ where: { tenantId: ctx.tenantId, status: { in: ['active', 'invited'] } } }),
        tx.lead.count({ where: { tenantId: ctx.tenantId, deletedAt: null } }),
      ]);
      return { users, leads, messages: null };
    });
  }

  async catalogue() {
    const plans = await this.prisma.plan.findMany({
      where: { isPublic: true, isActive: true },
      include: PLAN_INCLUDE,
      orderBy: { position: 'asc' },
    });
    return plans.map((plan) => this.serializePlan(plan));
  }

  /** Platform: every plan, including the ones switched off. */
  async adminPlans() {
    const plans = await this.prisma.plan.findMany({
      include: { ...PLAN_INCLUDE, _count: { select: { subscriptions: true } } },
      orderBy: { position: 'asc' },
    });
    return plans.map((plan) => ({
      ...this.serializePlan(plan),
      subscriberCount: (plan as unknown as { _count: { subscriptions: number } })._count.subscriptions,
    }));
  }

  async createPlan(ctx: AuthContext, dto: CreatePlanDto) {
    const exists = await this.prisma.plan.findUnique({ where: { code: dto.code } });
    if (exists) throw AppError.conflict('فيه باقة بنفس الكود.', [{ field: 'code', code: 'taken' }]);

    const plan = await this.prisma.plan.create({
      data: {
        code: dto.code,
        name: dto.name,
        tagline: dto.tagline ?? null,
        priceMonthly: new Prisma.Decimal(dto.priceMonthly),
        priceYearly: new Prisma.Decimal(dto.priceYearly ?? dto.priceMonthly * 10),
        currency: dto.currency ?? 'EGP',
        trialDays: dto.trialDays ?? 0,
        features: (dto.features ?? []) as Prisma.InputJsonValue,
        isActive: dto.isActive ?? true,
        isPublic: dto.isPublic ?? true,
        position: dto.position ?? 0,
        limits: {
          create: (dto.limits ?? []).map((limit) => ({
            key: limit.key,
            limitValue: limit.limitValue ?? null,
            period: limit.period ?? 'total',
          })),
        },
      },
      include: PLAN_INCLUDE,
    });
    await this.recordPlatform(ctx, 'plan.create', plan.id, { code: plan.code });
    return this.serializePlan(plan);
  }

  async updatePlan(ctx: AuthContext, planId: string, dto: UpdatePlanDto) {
    const existing = await this.prisma.plan.findUnique({ where: { id: planId } });
    if (!existing) throw AppError.notFound('الباقة غير موجودة.');

    const plan = await this.prisma.plan.update({
      where: { id: planId },
      data: {
        ...(dto.name !== undefined ? { name: dto.name } : {}),
        ...(dto.tagline !== undefined ? { tagline: dto.tagline } : {}),
        ...(dto.priceMonthly !== undefined ? { priceMonthly: new Prisma.Decimal(dto.priceMonthly) } : {}),
        ...(dto.priceYearly !== undefined ? { priceYearly: new Prisma.Decimal(dto.priceYearly) } : {}),
        ...(dto.trialDays !== undefined ? { trialDays: dto.trialDays } : {}),
        ...(dto.features !== undefined ? { features: dto.features as Prisma.InputJsonValue } : {}),
        ...(dto.isActive !== undefined ? { isActive: dto.isActive } : {}),
        ...(dto.isPublic !== undefined ? { isPublic: dto.isPublic } : {}),
        ...(dto.position !== undefined ? { position: dto.position } : {}),
      },
      include: PLAN_INCLUDE,
    });

    if (dto.limits) {
      await this.prisma.$transaction([
        this.prisma.planLimit.deleteMany({ where: { planId } }),
        this.prisma.planLimit.createMany({
          data: dto.limits.map((limit) => ({
            planId,
            key: limit.key,
            limitValue: limit.limitValue ?? null,
            period: limit.period ?? 'total',
          })),
        }),
      ]);
    }

    await this.recordPlatform(ctx, 'plan.update', planId, { fields: Object.keys(dto) });
    const fresh = await this.prisma.plan.findUniqueOrThrow({ where: { id: planId }, include: PLAN_INCLUDE });
    return this.serializePlan(fresh);
  }

  /** Platform: every company with its plan and trial state, for the console. */
  async tenants(ctx: AuthContext, query: { limit?: number; status?: string }) {
    const rows = await this.tenant.runAsPlatform(async (tx) => {
      const tenants = await tx.tenant.findMany({
        where: { deletedAt: null, ...(query.status ? { status: query.status } : {}) },
        orderBy: { createdAt: 'desc' },
        take: Math.min(query.limit ?? 50, 100),
      });
      const subscriptions = await tx.subscription.findMany({
        where: { tenantId: { in: tenants.map((tenant) => tenant.id) } },
        include: { plan: true },
        orderBy: { createdAt: 'desc' },
      });
      const counts = await tx.membership.groupBy({
        by: ['tenantId'],
        where: { tenantId: { in: tenants.map((tenant) => tenant.id) }, status: 'active' },
        _count: { _all: true },
      });

      return tenants.map((tenant) => {
        const subscription = subscriptions.find((row) => row.tenantId === tenant.id) ?? null;
        const members = counts.find((row) => row.tenantId === tenant.id)?._count._all ?? 0;
        return {
          id: tenant.id,
          name: tenant.name,
          slug: tenant.slug,
          status: tenant.status,
          planCode: subscription?.plan.code ?? tenant.planCode ?? null,
          planName: subscription?.plan.name ?? null,
          subscriptionStatus: subscription?.status ?? null,
          trialEndsAt: subscription?.trialEndsAt ?? tenant.trialEndsAt,
          currentPeriodEnd: subscription?.currentPeriodEnd ?? null,
          discountPercent: subscription?.discountPercent.toString() ?? '0',
          priceOverride: subscription?.priceOverride?.toString() ?? null,
          price: subscription?.plan.priceMonthly.toString() ?? null,
          members,
          createdAt: tenant.createdAt,
        };
      });
    });
    void ctx;
    return rows;
  }

  /** Platform: put a company on a plan, with an optional just-for-them discount. */
  /** Pushes the trial end out by whole days, and records it. */
  async extendTrial(ctx: AuthContext, tenantId: string, days: number) {
    return this.tenant.runAsPlatform(async (tx) => {
      const tenant = await tx.tenant.findUnique({ where: { id: tenantId } });
      if (!tenant) {
        throw new AppError(404, 'NOT_FOUND', 'الشركة مش موجودة.');
      }
      const from = tenant.trialEndsAt ?? new Date();
      const until = new Date(from.getTime() + days * 24 * 60 * 60 * 1000);
      const updated = await tx.tenant.update({
        where: { id: tenantId },
        data: { trialEndsAt: until },
      });
      return { id: updated.id, trialEndsAt: updated.trialEndsAt };
    });
  }

  /** Stops a company from working, or lets it back in. */
  async setTenantStatus(ctx: AuthContext, tenantId: string, status: string, reason?: string) {
    return this.tenant.runAsPlatform(async (tx) => {
      const tenant = await tx.tenant.findUnique({ where: { id: tenantId } });
      if (!tenant) {
        throw new AppError(404, 'NOT_FOUND', 'الشركة مش موجودة.');
      }
      const settings = (tenant.settings ?? {}) as Record<string, unknown>;
      const updated = await tx.tenant.update({
        where: { id: tenantId },
        data: {
          status,
          settings: (reason ? { ...settings, statusReason: reason } : settings) as object,
        },
      });
      return { id: updated.id, status: updated.status };
    });
  }

  async assignSubscription(ctx: AuthContext, tenantId: string, dto: AssignSubscriptionDto) {
    const plan = dto.planId
      ? await this.prisma.plan.findUnique({ where: { id: dto.planId } })
      : dto.planCode
        ? await this.prisma.plan.findUnique({ where: { code: dto.planCode } })
        : null;
    if (!plan) throw AppError.validation([{ field: 'planId', code: 'required' }], 'اختر باقة.');

    const status = dto.status ?? 'active';
    const now = new Date();
    const trialEndsAt = dto.trialEndsAt
      ? new Date(dto.trialEndsAt)
      : status === 'trial'
        ? new Date(now.getTime() + (plan.trialDays || 30) * 86400_000)
        : null;
    const currentPeriodEnd = dto.currentPeriodEnd
      ? new Date(dto.currentPeriodEnd)
      : status === 'active'
        ? new Date(now.getTime() + 30 * 86400_000)
        : null;

    const result = await this.tenant.run(tenantId, async (tx) => {
      const tenant = await tx.tenant.findUnique({ where: { id: tenantId } });
      if (!tenant) throw AppError.notFound('الشركة غير موجودة.');

      const previous = await tx.subscription.findFirst({
        where: { tenantId, status: { in: ['trial', 'active', 'past_due'] } },
        orderBy: { createdAt: 'desc' },
      });

      const data = {
        tenantId,
        planId: plan.id,
        status,
        trialEndsAt,
        currentPeriodEnd,
        discountPercent: new Prisma.Decimal(dto.discountPercent ?? 0),
        priceOverride: dto.priceOverride !== undefined ? new Prisma.Decimal(dto.priceOverride) : null,
        note: dto.note ?? null,
        createdBy: ctx.userId,
      };

      const subscription = previous
        ? await tx.subscription.update({ where: { id: previous.id }, data })
        : await tx.subscription.create({ data });

      await tx.tenant.update({
        where: { id: tenantId },
        data: {
          planCode: plan.code,
          status: status === 'trial' ? 'trial' : status === 'canceled' ? 'canceled' : 'active',
          trialEndsAt,
        },
      });

      return subscription;
    });

    await this.recordPlatform(ctx, 'subscription.assign', result.id, {
      tenantId,
      planCode: plan.code,
      status,
      discountPercent: dto.discountPercent ?? 0,
    });

    return {
      id: result.id,
      tenantId: result.tenantId,
      planCode: plan.code,
      planName: plan.name,
      status: result.status,
      trialEndsAt: result.trialEndsAt,
      currentPeriodEnd: result.currentPeriodEnd,
      discountPercent: result.discountPercent.toString(),
      priceOverride: result.priceOverride?.toString() ?? null,
      note: result.note,
    };
  }

  /** A company asks for a plan; nothing changes until the platform approves. */
  async requestPlan(
    ctx: AuthContext,
    dto: { planId?: string; planCode?: string; note?: string; billingCycle?: string },
  ) {
    const plan = dto.planId
      ? await this.prisma.plan.findUnique({ where: { id: dto.planId } })
      : dto.planCode
        ? await this.prisma.plan.findUnique({ where: { code: dto.planCode } })
        : null;
    if (!plan || !plan.isActive) {
      throw AppError.validation([{ field: 'planId', code: 'not_found' }], 'الباقة غير متاحة.');
    }

    return this.tenant.run(ctx.tenantId, async (tx) => {
      const pending = await tx.subscriptionRequest.findFirst({
        where: { tenantId: ctx.tenantId, status: 'pending' },
      });
      if (pending) {
        throw AppError.conflict('فيه طلب اشتراك مفتوح بالفعل.', [{ field: 'status', code: 'pending' }]);
      }
      const request = await tx.subscriptionRequest.create({
        data: {
          tenantId: ctx.tenantId,
          planId: plan.id,
          requestedBy: ctx.userId,
          status: 'pending',
          note:
            dto.note ??
            (dto.billingCycle
              ? `طلب من التطبيق — دورة ${dto.billingCycle === 'yearly' ? 'سنوية' : 'شهرية'}`
              : null),
        },
      });
      await this.audit.record(tx, ctx, {
        action: 'subscription.request',
        entityType: 'subscription_request',
        entityId: request.id,
        after: { planCode: plan.code },
      });
      return {
        id: request.id,
        status: request.status,
        planCode: plan.code,
        planName: plan.name,
        priceMonthly: plan.priceMonthly.toString(),
        createdAt: request.createdAt,
      };
    });
  }

  /** The platform's queue of requests, with the company and plan names. */
  async platformRequests(ctx: AuthContext, status = 'pending') {
    const rows = await this.tenant.runAsPlatform(async (tx) => {
      const requests = await tx.subscriptionRequest.findMany({
        where: { status },
        orderBy: { createdAt: 'asc' },
        take: 100,
      });
      const tenants = await tx.tenant.findMany({
        where: { id: { in: requests.map((row) => row.tenantId) } },
        select: { id: true, name: true },
      });
      const plans = await tx.plan.findMany({
        where: { id: { in: requests.map((row) => row.planId) } },
        select: { id: true, code: true, name: true, priceMonthly: true },
      });
      return requests.map((row) => ({
        id: row.id,
        status: row.status,
        note: row.note,
        createdAt: row.createdAt,
        tenantId: row.tenantId,
        tenantName: tenants.find((tenant) => tenant.id === row.tenantId)?.name ?? null,
        planCode: plans.find((plan) => plan.id === row.planId)?.code ?? null,
        planName: plans.find((plan) => plan.id === row.planId)?.name ?? null,
        priceMonthly: plans.find((plan) => plan.id === row.planId)?.priceMonthly.toString() ?? null,
      }));
    });
    void ctx;
    return rows;
  }

  /** Approve or reject; approval moves the subscription in the same request. */
  async decideRequest(ctx: AuthContext, requestId: string, dto: { approve: boolean; note?: string }) {
    // Read through the platform window, then write inside the tenant's own context.
    const request = await this.tenant.runAsPlatform((tx) =>
      tx.subscriptionRequest.findUnique({ where: { id: requestId } }),
    );
    if (!request) throw AppError.notFound('الطلب غير موجود.');
    if (request.status !== 'pending') throw AppError.conflict('تم الرد على هذا الطلب بالفعل.');

    if (dto.approve) {
      const plan = await this.prisma.plan.findUniqueOrThrow({ where: { id: request.planId } });
      await this.assignSubscription(ctx, request.tenantId, { planCode: plan.code, status: 'active' });
    }

    const updated = await this.tenant.run(request.tenantId, (tx) =>
      tx.subscriptionRequest.update({
        where: { id: requestId },
        data: {
          status: dto.approve ? 'approved' : 'rejected',
          decidedBy: ctx.userId,
          decidedAt: new Date(),
          decisionNote: dto.note ?? null,
        },
      }),
    );

    // The company sees the decision in its own trail (the platform keeps its
    // own copy through the subscription.assign record made above).
    await this.tenant.run(request.tenantId, (tx) =>
      this.audit.record(tx, ctx, {
        action: dto.approve ? 'subscription.approved' : 'subscription.rejected',
        tenantId: request.tenantId,
        entityType: 'subscription_request',
        entityId: requestId,
        after: { status: updated.status },
      }),
    );

    return { id: updated.id, status: updated.status, decidedAt: updated.decidedAt };
  }

  private serializePlan(plan: {
    id: string;
    code: string;
    name: string;
    tagline: string | null;
    priceMonthly: Prisma.Decimal;
    priceYearly: Prisma.Decimal | null;
    currency: string;
    trialDays: number;
    features: Prisma.JsonValue;
    isActive: boolean;
    isPublic: boolean;
    position: number;
    limits: Array<{ key: string; limitValue: number | null; period: string }>;
  }) {
    return {
      id: plan.id,
      code: plan.code,
      name: plan.name,
      tagline: plan.tagline,
      priceMonthly: plan.priceMonthly.toString(),
      priceYearly: plan.priceYearly?.toString() ?? null,
      currency: plan.currency,
      trialDays: plan.trialDays,
      features: plan.features,
      isActive: plan.isActive,
      isPublic: plan.isPublic,
      position: plan.position,
      limits: plan.limits.map((limit) => ({
        key: limit.key,
        limitValue: limit.limitValue,
        period: limit.period,
      })),
    };
  }

  private daysLeft(date: Date | null): number | null {
    if (!date) return null;
    const diff = date.getTime() - Date.now();
    return Math.max(0, Math.ceil(diff / 86400_000));
  }

  /** The platform's own audit trail: recorded against the platform tenant. */
  private async recordPlatform(
    ctx: AuthContext,
    action: string,
    entityId: string,
    after: Record<string, unknown>,
  ): Promise<void> {
    await this.tenant.run(ctx.tenantId, (tx) =>
      this.audit.record(tx, ctx, { action, entityType: 'plan', entityId, after }),
    );
  }
}
