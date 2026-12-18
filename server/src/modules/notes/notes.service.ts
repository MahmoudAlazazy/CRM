import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import { AuthContext } from '../../common/types/auth-context';
import { TenantService } from '../../common/tenant/tenant.service';
import { AuditService } from '../audit/audit.service';

@Injectable()
export class NotesService {
  constructor(
    private readonly tenant: TenantService,
    private readonly audit: AuditService,
  ) {}

  async list(ctx: AuthContext, query: { leadId?: string; contactId?: string; limit: number }) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const rows = await tx.note.findMany({
        where: {
          tenantId: ctx.tenantId,
          deletedAt: null,
          ...(query.leadId ? { leadId: query.leadId } : {}),
          ...(query.contactId ? { contactId: query.contactId } : {}),
          OR: [{ visibility: 'team' }, { authorMembershipId: ctx.membershipId }],
        },
        include: { author: { include: { user: { select: { fullName: true } } } } },
        orderBy: [{ isPinned: 'desc' }, { createdAt: 'desc' }],
        take: query.limit,
      });
      return {
        data: rows.map((row) => this.serialize(row)),
        page: { limit: query.limit, nextCursor: null, hasMore: false },
      };
    });
  }

  async create(
    ctx: AuthContext,
    input: { body: string; leadId?: string; contactId?: string; visibility?: string; isPinned?: boolean },
  ) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      if (input.leadId) {
        const lead = await tx.lead.findFirst({
          where: { id: input.leadId, tenantId: ctx.tenantId, deletedAt: null },
        });
        if (!lead) throw AppError.notFound('الليد غير موجود.');
      }
      const note = await tx.note.create({
        data: {
          tenantId: ctx.tenantId,
          body: input.body,
          visibility: input.visibility ?? 'team',
          isPinned: input.isPinned ?? false,
          authorMembershipId: ctx.membershipId,
          leadId: input.leadId ?? null,
          contactId: input.contactId ?? null,
        },
        include: { author: { include: { user: { select: { fullName: true } } } } },
      });
      await this.audit.record(tx, ctx, { action: 'note.create', entityType: 'note', entityId: note.id });
      return this.serialize(note);
    });
  }

  private serialize(note: {
    id: string;
    body: string;
    visibility: string;
    isPinned: boolean;
    leadId: string | null;
    contactId: string | null;
    createdAt: Date;
    author: { id: string; user: { fullName: string } };
  }) {
    return {
      id: note.id,
      body: note.body,
      visibility: note.visibility,
      isPinned: note.isPinned,
      leadId: note.leadId,
      contactId: note.contactId,
      createdAt: note.createdAt,
      author: { membershipId: note.author.id, fullName: note.author.user.fullName },
    };
  }
}
