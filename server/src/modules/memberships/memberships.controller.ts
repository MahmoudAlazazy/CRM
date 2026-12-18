import { Body, Controller, Delete, Get, HttpCode, Param, ParseUUIDPipe, Patch, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { IsEmail, IsIn, IsOptional, IsString, MaxLength, MinLength } from 'class-validator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { AuthContext } from '../../common/types/auth-context';
import { PageQueryDto } from '../../common/http/pagination';
import { MembershipsService } from './memberships.service';

class ListMembershipsQueryDto extends PageQueryDto {
  @IsOptional() @IsString() @MaxLength(40) roleKey?: string;
  @IsOptional() @IsIn(['invited', 'active', 'suspended', 'removed']) status?: string;
}

class InviteDto {
  @IsEmail() @MaxLength(254) email: string;
  @IsString() @MaxLength(40) roleKey: string;
  @IsOptional() @IsString() @MaxLength(120) jobTitle?: string;
}

class UpdateMembershipDto {
  @IsOptional() @IsString() @MaxLength(40) roleKey?: string;
  @IsOptional() @IsIn(['invited', 'active', 'suspended', 'removed']) status?: string;
  @IsOptional() @IsString() @MaxLength(120) jobTitle?: string;
}

@ApiTags('Memberships')
@ApiBearerAuth()
@Controller('memberships')
export class MembershipsController {
  constructor(private readonly memberships: MembershipsService) {}

  @Get()
  @RequirePermissions('staff.profile.view')
  @ApiOperation({ summary: 'قائمة الفريق' })
  list(@CurrentUser() ctx: AuthContext, @Query() query: ListMembershipsQueryDto) {
    return this.memberships.list(ctx, query);
  }

  @Post('invite')
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'دعوة عضو بدور' })
  invite(@CurrentUser() ctx: AuthContext, @Body() dto: InviteDto) {
    return this.memberships.invite(ctx, dto);
  }

  @Get('invitations')
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'الدعوات المعلّقة' })
  invitations(@CurrentUser() ctx: AuthContext) {
    return this.memberships.listInvitations(ctx);
  }

  @Delete('invitations/:id')
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'إلغاء دعوة' })
  revokeInvitation(
    @CurrentUser() ctx: AuthContext,
    @Param('id', new ParseUUIDPipe()) id: string,
  ) {
    return this.memberships.revokeInvitation(ctx, id);
  }

  @Post('invitations/:id/resend')
  @RequirePermissions('settings.manage')
  @HttpCode(200)
  @ApiOperation({ summary: 'إعادة إرسال الدعوة بتوكن جديد' })
  resendInvitation(
    @CurrentUser() ctx: AuthContext,
    @Param('id', new ParseUUIDPipe()) id: string,
  ) {
    return this.memberships.resendInvitation(ctx, id);
  }

  @Patch(':id')
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'تغيير الدور أو الحالة' })
  update(
    @CurrentUser() ctx: AuthContext,
    @Param('id', new ParseUUIDPipe()) id: string,
    @Body() dto: UpdateMembershipDto,
  ) {
    return this.memberships.update(ctx, id, dto);
  }

  @Delete(':id')
  @RequirePermissions('settings.manage')
  @HttpCode(204)
  @ApiOperation({ summary: 'إزالة عضو' })
  async remove(@CurrentUser() ctx: AuthContext, @Param('id', new ParseUUIDPipe()) id: string) {
    await this.memberships.remove(ctx, id);
  }
}
