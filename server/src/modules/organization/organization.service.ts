import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { AuthContext } from '../../common/types/auth-context';
import { TenantService } from '../../common/tenant/tenant.service';
import { AuditService } from '../audit/audit.service';

export interface UpdateOrganizationInput {
  name?: string;
  legalName?: string;
  industryCode?: string;
  countryCode?: string;
  defaultCurrency?: string;
  timezone?: string;
  locale?: string;
  settings?: Record<string, unknown>;
}

@Injectable()
export class OrganizationService {
  constructor(
    private readonly tenant: TenantService,
    private readonly audit: AuditService,
  ) {}

  async get(ctx: AuthContext) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const tenant = await tx.tenant.findUniqueOrThrow({ where: { id: ctx.tenantId } });
      const [members, leads, openTasks] = await Promise.all([
        tx.membership.count({ where: { tenantId: ctx.tenantId, status: 'active' } }),
        tx.lead.count({ where: { tenantId: ctx.tenantId, deletedAt: null } }),
        tx.task.count({
          where: { tenantId: ctx.tenantId, deletedAt: null, status: { in: ['open', 'in_progress'] } },
        }),
      ]);
      return { ...this.serialize(tenant), counts: { members, leads, openTasks } };
    });
  }

  async update(ctx: AuthContext, input: UpdateOrganizationInput) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const tenant = await tx.tenant.update({
        where: { id: ctx.tenantId },
        data: {
          ...(input.name !== undefined ? { name: input.name } : {}),
          ...(input.legalName !== undefined ? { legalName: input.legalName } : {}),
          ...(input.industryCode !== undefined ? { industryCode: input.industryCode } : {}),
          ...(input.countryCode !== undefined ? { countryCode: input.countryCode } : {}),
          ...(input.defaultCurrency !== undefined ? { defaultCurrency: input.defaultCurrency } : {}),
          ...(input.timezone !== undefined ? { timezone: input.timezone } : {}),
          ...(input.locale !== undefined ? { locale: input.locale } : {}),
          ...(input.settings !== undefined ? { settings: input.settings as Prisma.InputJsonValue } : {}),
        },
      });
      await this.audit.record(tx, ctx, {
        action: 'organization.update',
        entityType: 'tenant',
        entityId: tenant.id,
        changedFields: Object.keys(input),
      });
      return this.serialize(tenant);
    });
  }

  private serialize(tenant: {
    id: string;
    name: string;
    slug: string;
    legalName: string | null;
    industryCode: string | null;
    countryCode: string;
    defaultCurrency: string;
    timezone: string;
    locale: string;
    status: string;
    planCode: string | null;
    trialEndsAt: Date | null;
    settings: unknown;
    createdAt: Date;
  }) {
    return {
      id: tenant.id,
      name: tenant.name,
      slug: tenant.slug,
      legalName: tenant.legalName,
      industryCode: tenant.industryCode,
      countryCode: tenant.countryCode,
      defaultCurrency: tenant.defaultCurrency,
      timezone: tenant.timezone,
      locale: tenant.locale,
      status: tenant.status,
      planCode: tenant.planCode,
      trialEndsAt: tenant.trialEndsAt,
      settings: tenant.settings,
      createdAt: tenant.createdAt,
    };
  }
}
