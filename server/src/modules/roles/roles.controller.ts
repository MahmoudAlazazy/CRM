import { Controller, Get } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { AuthContext } from '../../common/types/auth-context';
import { TenantService } from '../../common/tenant/tenant.service';

@ApiTags('Roles')
@ApiBearerAuth()
@Controller('roles')
export class RolesController {
  constructor(private readonly tenant: TenantService) {}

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
