import { Injectable, Logger } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { AuthContext } from '../../common/types/auth-context';
import { TenantTx } from '../../common/tenant/tenant.service';

export interface AuditInput {
  action: string;
  /** Set when the actor writes into another company's trail (platform actions). */
  tenantId?: string;
  entityType?: string;
  entityId?: string | null;
  before?: Record<string, unknown> | null;
  after?: Record<string, unknown> | null;
  changedFields?: string[];
}

/**
 * Append-only audit trail (ERD §4.22). Written inside the caller's transaction, so the
 * record of an action and the action itself commit or roll back together.
 */
@Injectable()
export class AuditService {
  private readonly logger = new Logger(AuditService.name);

  async record(tx: TenantTx, ctx: AuthContext, input: AuditInput): Promise<void> {
    try {
      await tx.auditEvent.create({
        data: {
          tenantId: input.tenantId ?? ctx.tenantId,
          actorUserId: ctx.userId,
          actorMembershipId: ctx.membershipId,
          actorKind: 'user',
          action: input.action,
          entityType: input.entityType ?? null,
          entityId: input.entityId ?? null,
          before: (input.before ?? undefined) as Prisma.InputJsonValue | undefined,
          after: (input.after ?? undefined) as Prisma.InputJsonValue | undefined,
          changedFields: input.changedFields ?? [],
          requestId: ctx.requestId,
        },
      });
    } catch (error) {
      // Never fail the user's request because the trail could not be written.
      this.logger.warn(`Audit write failed for ${input.action}: ${(error as Error).message}`);
    }
  }
}
