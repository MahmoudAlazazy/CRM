import { Injectable } from '@nestjs/common';
import { AppError } from '../../common/errors/app-error';
import { AuthContext } from '../../common/types/auth-context';
import { TenantService } from '../../common/tenant/tenant.service';
import { AuditService } from '../audit/audit.service';

export interface ArticleInput {
  title: string;
  body: string;
  tags?: string[];
}

/** The articles a company teaches the assistant, and the search over them. */
@Injectable()
export class KnowledgeService {
  constructor(
    private readonly tenant: TenantService,
    private readonly audit: AuditService,
  ) {}

  private serialize(row: Record<string, any>) {
    return {
      id: row.id,
      title: row.title,
      body: row.body,
      tags: row.tags ?? [],
      createdAt: row.createdAt,
    };
  }

  async list(ctx: AuthContext, q?: string) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const rows = await tx.knowledgeArticle.findMany({
        where: {
          tenantId: ctx.tenantId,
          deletedAt: null,
          ...(q
            ? {
                OR: [
                  { title: { contains: q, mode: 'insensitive' as const } },
                  { body: { contains: q, mode: 'insensitive' as const } },
                ],
              }
            : {}),
        },
        orderBy: { createdAt: 'desc' },
        take: 200,
      });
      return rows.map((row) => this.serialize(row));
    });
  }

  async create(ctx: AuthContext, input: ArticleInput) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const row = await tx.knowledgeArticle.create({
        data: {
          tenantId: ctx.tenantId,
          title: input.title.trim(),
          body: input.body.trim(),
          tags: input.tags ?? [],
          createdBy: ctx.membershipId || null,
        },
      });
      await this.audit.record(tx, ctx, {
        action: 'knowledge.create',
        entityType: 'knowledge_article',
        entityId: row.id,
        after: { title: row.title },
      });
      return this.serialize(row);
    });
  }

  async update(ctx: AuthContext, id: string, input: Partial<ArticleInput>) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const existing = await tx.knowledgeArticle.findFirst({
        where: { id, tenantId: ctx.tenantId, deletedAt: null },
      });
      if (!existing) throw AppError.notFound('المقال مش موجود.');
      const row = await tx.knowledgeArticle.update({
        where: { id },
        data: {
          ...(input.title ? { title: input.title.trim() } : {}),
          ...(input.body ? { body: input.body.trim() } : {}),
          ...(input.tags ? { tags: input.tags } : {}),
        },
      });
      return this.serialize(row);
    });
  }

  async remove(ctx: AuthContext, id: string) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const existing = await tx.knowledgeArticle.findFirst({
        where: { id, tenantId: ctx.tenantId, deletedAt: null },
      });
      if (!existing) throw AppError.notFound('المقال مش موجود.');
      await tx.knowledgeArticle.update({ where: { id }, data: { deletedAt: new Date() } });
      return { id };
    });
  }
}
