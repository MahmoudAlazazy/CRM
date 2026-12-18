import { Body, Controller, Get, Patch } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { IsObject, IsOptional, IsString, Matches, MaxLength, MinLength } from 'class-validator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { AuthContext } from '../../common/types/auth-context';
import { OrganizationService, UpdateOrganizationInput } from './organization.service';

class UpdateOrganizationDto implements UpdateOrganizationInput {
  @IsOptional() @IsString() @MinLength(2) @MaxLength(120) name?: string;
  @IsOptional() @IsString() @MaxLength(200) legalName?: string;
  @IsOptional() @IsString() @MaxLength(60) industryCode?: string;
  @IsOptional() @Matches(/^[A-Z]{2}$/) countryCode?: string;
  @IsOptional() @Matches(/^[A-Z]{3}$/) defaultCurrency?: string;
  @IsOptional() @IsString() @MaxLength(64) timezone?: string;
  @IsOptional() @IsString() @MaxLength(10) locale?: string;
  @IsOptional() @IsObject() settings?: Record<string, unknown>;
}

@ApiTags('Organization')
@ApiBearerAuth()
@Controller('organization')
export class OrganizationController {
  constructor(private readonly organization: OrganizationService) {}

  @Get()
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'بيانات الشركة وإعداداتها' })
  get(@CurrentUser() ctx: AuthContext) {
    return this.organization.get(ctx);
  }

  @Patch()
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'تعديل الاسم والإعدادات' })
  update(@CurrentUser() ctx: AuthContext, @Body() dto: UpdateOrganizationDto) {
    return this.organization.update(ctx, dto);
  }
}
