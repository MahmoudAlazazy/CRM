import { Body, Controller, Delete, Get, Param, ParseUUIDPipe, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { ArrayMaxSize, IsArray, IsOptional, IsString, IsUUID, MaxLength, MinLength } from 'class-validator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { AuthContext } from '../../common/types/auth-context';
import { TenantService } from '../../common/tenant/tenant.service';
import { AppError } from '../../common/errors/app-error';

class CreateRoleDto {
  @IsString() @MinLength(2) @MaxLength(60) name: string;
  @IsOptional() @IsString() @MaxLength(200) description?: string;
  @IsOptional() @IsArray() @ArrayMaxSize(200) @IsUUID('4', { each: true })
  permissionIds?: string[];
}

@ApiTags('Roles')
@ApiBearerAuth()
@Controller('roles')
export class RolesController {
  constructor(private readonly tenant: TenantService) {}

  @Post()
  @RequirePermissions('team.roles.manage')
  @ApiOperation({ summary: 'إضافة دور بصلاحياته' })
  create(@CurrentUser() ctx: AuthContext, @Body() dto: CreateRoleDto) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const key = `custom_${Date.now().toString(36)}`;
      const role = await tx.role.create({
        data: {
          tenantId: ctx.tenantId,
          key,
          name: dto.name.trim(),
          description: dto.description?.trim() || null,
          isSystem: false,
          isAssignable: true,
        },
      });
      if (dto.permissionIds?.length) {
        await tx.rolePermission.createMany({
          data: dto.permissionIds.map((permissionId) => ({
            tenantId: ctx.tenantId,
            roleId: role.id,
            permissionId,
            grantedBy: ctx.userId,
          })),
          skipDuplicates: true,
        });
      }
      return { id: role.id, key: role.key, name: role.name, description: role.description };
    });
  }

  @Delete(':id')
  @RequirePermissions('team.roles.manage')
  @ApiOperation({ summary: 'حذف دور مخصص' })
  remove(@CurrentUser() ctx: AuthContext, @Param('id', new ParseUUIDPipe()) id: string) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const role = await tx.role.findFirst({ where: { id, tenantId: ctx.tenantId } });
      if (!role || role.isSystem) {
        throw new AppError(400, 'VALIDATION_FAILED', 'الأدوار الأساسية مش بتتحذف.');
      }
      await tx.role.delete({ where: { id } });
      return { id, deleted: true };
    });
  }

  @Get()
  @RequirePermissions('team.roles.manage')
  @ApiOperation({ summary: 'الأدوار وحزمها' })
  list(@CurrentUser() ctx: AuthContext) {
    return this.tenant.run(ctx.tenantId, async (tx) => {
      const roles = await tx.role.findMany({
        where: { tenantId: ctx.tenantId },
        include: { rolePermissions: { include: { permission: true } } },
        orderBy: { createdAt: 'asc' },
      });
      return roles.map((role) => ({
        id: role.id,
        key: role.key,
        name: role.name,
        description: role.description,
        isSystem: role.isSystem,
        isAssignable: role.isAssignable,
        permissions: role.rolePermissions.map((row) => row.permission.key).sort(),
      }));
    });
  }
}
