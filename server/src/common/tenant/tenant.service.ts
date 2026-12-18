import { Injectable } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service';

export type TenantTx = Prisma.TransactionClient;

/**
 * Runs work inside one transaction with the tenant set for Row Level Security:
 *   BEGIN; SET LOCAL app.tenant_id = '<tenant>'; ... ; COMMIT;
 *
 * `SET LOCAL` dies with the transaction, so a pooled connection can never carry one
 * tenant's context into another tenant's request, and a statement that runs without
 * it sees zero rows instead of every row (the policy fails closed).
 */
@Injectable()
export class TenantService {
  constructor(private readonly prisma: PrismaService) {}

  async run<T>(tenantId: string, work: (tx: TenantTx) => Promise<T>): Promise<T> {
    return this.prisma.$transaction(
      async (tx) => {
        await tx.$executeRaw`SELECT set_config('app.tenant_id', ${tenantId}, true)`;
        return work(tx);
      },
      { timeout: 20000, maxWait: 10000 },
    );
  }

  /**
   * Platform console paths: the one place allowed to read across tenants. The RLS
   * policies open a read-only window when `app.is_platform` is set, and every write
   * still goes through `run(targetTenantId, …)`.
   */
  async runAsPlatform<T>(work: (tx: TenantTx) => Promise<T>): Promise<T> {
    return this.prisma.$transaction(
      async (tx) => {
        await tx.$executeRaw`SELECT set_config('app.is_platform', 'true', true)`;
        return work(tx);
      },
      { timeout: 20000, maxWait: 10000 },
    );
  }

  /**
   * Provisioning a brand-new company (self-serve signup): the tenant row is created
   * in the platform window, then the same transaction switches to that tenant so
   * every following insert passes its RLS check. One transaction means a failure
   * halfway leaves no half-made company behind.
   */
  async runForNewTenant<T>(
    work: (tx: TenantTx, setTenant: (tenantId: string) => Promise<void>) => Promise<T>,
  ): Promise<T> {
    return this.prisma.$transaction(
      async (tx) => {
        await tx.$executeRaw`SELECT set_config('app.is_platform', 'true', true)`;
        const setTenant = async (tenantId: string) => {
          await tx.$executeRaw`SELECT set_config('app.tenant_id', ${tenantId}, true)`;
        };
        return work(tx, setTenant);
      },
      { timeout: 30000, maxWait: 10000 },
    );
  }

  /** Auth paths that run before a tenant is known: a person may read their own memberships. */
  async runAsUser<T>(userId: string, work: (tx: TenantTx) => Promise<T>): Promise<T> {
    return this.prisma.$transaction(
      async (tx) => {
        await tx.$executeRaw`SELECT set_config('app.user_id', ${userId}, true)`;
        return work(tx);
      },
      { timeout: 20000, maxWait: 10000 },
    );
  }
}
