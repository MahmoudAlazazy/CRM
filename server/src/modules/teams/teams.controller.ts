import { Body, Controller, Delete, Get, Param, ParseUUIDPipe, Patch, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { AuthContext } from '../../common/types/auth-context';
import { AddTeamMemberDto, CreateTeamDto, UpdateTeamDto } from './dto/team.dto';
import { TeamsService } from './teams.service';

/**
 * Reads ride on `staff.profile.view` and writes on `team.roles.manage` — both
 * keys already exist in the catalog; no new permission is introduced.
 */
@ApiTags('Teams')
@ApiBearerAuth()
@Controller('teams')
export class TeamsController {
  constructor(private readonly teams: TeamsService) {}

  @Get()
  @RequirePermissions('staff.profile.view')
  @ApiOperation({ summary: 'فرق الشركة' })
  list(@CurrentUser() ctx: AuthContext) {
    return this.teams.list(ctx);
  }

  @Post()
  @RequirePermissions('team.roles.manage')
  @ApiOperation({ summary: 'إنشاء فريق' })
  create(@CurrentUser() ctx: AuthContext, @Body() dto: CreateTeamDto) {
    return this.teams.create(ctx, dto);
  }

  @Get(':id')
  @RequirePermissions('staff.profile.view')
  @ApiOperation({ summary: 'فريق وأعضاؤه' })
  get(@CurrentUser() ctx: AuthContext, @Param('id', new ParseUUIDPipe()) id: string) {
    return this.teams.get(ctx, id);
  }

  @Patch(':id')
  @RequirePermissions('team.roles.manage')
  @ApiOperation({ summary: 'تعديل الاسم أو المدير' })
  update(
    @CurrentUser() ctx: AuthContext,
    @Param('id', new ParseUUIDPipe()) id: string,
    @Body() dto: UpdateTeamDto,
  ) {
    return this.teams.update(ctx, id, dto);
  }

  @Delete(':id')
  @RequirePermissions('team.roles.manage')
  @ApiOperation({ summary: 'حذف فريق (الموظفين بيفضلوا زي ما هم)' })
  remove(@CurrentUser() ctx: AuthContext, @Param('id', new ParseUUIDPipe()) id: string) {
    return this.teams.remove(ctx, id);
  }

  @Post(':id/members')
  @RequirePermissions('team.roles.manage')
  @ApiOperation({ summary: 'إضافة عضو' })
  addMember(
    @CurrentUser() ctx: AuthContext,
    @Param('id', new ParseUUIDPipe()) id: string,
    @Body() dto: AddTeamMemberDto,
  ) {
    return this.teams.addMember(ctx, id, dto);
  }

  @Delete(':id/members/:membershipId')
  @RequirePermissions('team.roles.manage')
  @ApiOperation({ summary: 'إزالة عضو' })
  removeMember(
    @CurrentUser() ctx: AuthContext,
    @Param('id', new ParseUUIDPipe()) id: string,
    @Param('membershipId', new ParseUUIDPipe()) membershipId: string,
  ) {
    return this.teams.removeMember(ctx, id, membershipId);
  }
}
