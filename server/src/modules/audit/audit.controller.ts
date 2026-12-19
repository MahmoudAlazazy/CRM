import { Controller, Get, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { IsISO8601, IsOptional, IsString, MaxLength } from 'class-validator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { AuthContext } from '../../common/types/auth-context';
import { PageQueryDto } from '../../common/http/pagination';
import { TenantService } from '../../common/tenant/tenant.service';

class AuditQueryDto extends PageQueryDto {
  @IsOptional() @IsString() @MaxLength(64) entityType?: string;
  @IsOptional() @IsString() @MaxLength(64) action?: string;
  @IsOptional() @IsISO8601() from?: string;
  @IsOptional() @IsISO8601() to?: string;
}

@ApiTags('Audit')
@ApiBearerAuth()
@Controller('audit-events')
export class AuditController {
  constructor(private readonly tenant: TenantService) {}

  @Get()
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'سجل التدقيق' })
  list(@CurrentUser() ctx: AuthContext, @Query() query: AuditQueryDto) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const where = {
        tenantId: ctx.tenantId,
        ...(query.entityType ? { entityType: query.entityType } : {}),
        ...(query.action ? { action: { contains: query.action } } : {}),
        ...(query.from || query.to
          ? {
              createdAt: {
                ...(query.from ? { gte: new Date(query.from) } : {}),
                ...(query.to ? { lte: new Date(query.to) } : {}),
              },
            }
          : {}),
      };
      const rows = await tx.auditEvent.findMany({ where, orderBy: { createdAt: 'desc' }, take: query.limit });
      const total = query.withCount === 'true' ? await tx.auditEvent.count({ where }) : undefined;
      return {
        data: rows.map((row) => ({
          id: row.id,
          action: row.action,
          actorUserId: row.actorUserId,
          actorMembershipId: row.actorMembershipId,
          entityType: row.entityType,
          entityId: row.entityId,
          changedFields: row.changedFields,
          requestId: row.requestId,
          createdAt: row.createdAt,
        })),
        page: {
          limit: query.limit,
          nextCursor: null,
          hasMore: false,
          ...(total !== undefined ? { total } : {}),
        },
      };
    });
  }
}
