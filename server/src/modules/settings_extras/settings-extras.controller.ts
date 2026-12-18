import { Body, Controller, Delete, Get, Param, ParseUUIDPipe, Patch, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { IsIn, IsOptional, IsString, MaxLength, MinLength } from 'class-validator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { AuthContext } from '../../common/types/auth-context';
import { AppError } from '../../common/errors/app-error';
import { TenantService } from '../../common/tenant/tenant.service';

class CreateReplyDto {
  @IsString() @MinLength(2) @MaxLength(120) title: string;
  @IsString() @MinLength(1) @MaxLength(2000) body: string;
  @IsOptional() @IsString() @MaxLength(40) shortcut?: string;
}

class CreateFieldDto {
  @IsString() @MinLength(2) @MaxLength(60) labelAr: string;
  @IsOptional() @IsString() @MaxLength(60) labelEn?: string;
  @IsOptional() @IsIn(['text', 'number', 'date', 'select', 'boolean']) dataType?: string;
  @IsOptional() @IsString() @MaxLength(20) entityType?: string;
}

/// Two small settings lists that have no home of their own: canned replies and
/// the extra fields a company adds to its records.
@ApiTags('Settings')
@ApiBearerAuth()
@Controller('settings')
export class SettingsExtrasController {
  constructor(private readonly tenant: TenantService) {}

  @Get('replies')
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'الردود الجاهزة' })
  replies(@CurrentUser() ctx: AuthContext) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const rows = await tx.replyTemplate.findMany({
        where: { tenantId: ctx.tenantId, deletedAt: null },
        orderBy: { createdAt: 'asc' },
      });
      return rows.map((row) => ({ id: row.id, title: row.title, body: row.body }));
    });
  }

  @Post('replies')
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'إضافة رد جاهز' })
  createReply(@CurrentUser() ctx: AuthContext, @Body() dto: CreateReplyDto) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const row = await tx.replyTemplate.create({
        data: {
          tenantId: ctx.tenantId,
          title: dto.title.trim(),
          body: dto.body.trim(),
          shortcut: dto.shortcut?.trim() || null,
        },
      });
      return { id: row.id, title: row.title, body: row.body };
    });
  }

  @Delete('replies/:id')
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'حذف رد جاهز' })
  removeReply(@CurrentUser() ctx: AuthContext, @Param('id', new ParseUUIDPipe()) id: string) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const row = await tx.replyTemplate.findFirst({
        where: { id, tenantId: ctx.tenantId, deletedAt: null },
      });
      if (!row) {
        throw new AppError(404, 'NOT_FOUND', 'الرد مش موجود.');
      }
      await tx.replyTemplate.update({ where: { id }, data: { deletedAt: new Date() } });
      return { id, deleted: true };
    });
  }

  @Get('fields')
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'الحقول الإضافية' })
  fields(@CurrentUser() ctx: AuthContext) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const rows = await tx.customField.findMany({
        where: { tenantId: ctx.tenantId, isActive: true },
        orderBy: { position: 'asc' },
      });
      return rows.map((row) => ({ id: row.id, key: row.key, labelAr: row.labelAr }));
    });
  }

  @Post('fields')
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'إضافة حقل إضافي' })
  createField(@CurrentUser() ctx: AuthContext, @Body() dto: CreateFieldDto) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const row = await tx.customField.create({
        data: {
          tenantId: ctx.tenantId,
          entityType: dto.entityType ?? 'lead',
          key: `field_${Date.now().toString(36)}`,
          labelAr: dto.labelAr.trim(),
          labelEn: dto.labelEn?.trim() || null,
          dataType: dto.dataType ?? 'text',
          createdBy: ctx.userId,
        },
      });
      return { id: row.id, key: row.key, labelAr: row.labelAr };
    });
  }
}
