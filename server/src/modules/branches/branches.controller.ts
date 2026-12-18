import { Body, Controller, Delete, Get, Param, Patch, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { IsBoolean, IsOptional, IsString, MaxLength, MinLength } from 'class-validator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { AuthContext } from '../../common/types/auth-context';
import { BranchesService } from './branches.service';

class CreateBranchDto {
  @IsString() @MinLength(2) @MaxLength(120) name: string;
  @IsOptional() @IsString() @MaxLength(80) city?: string;
  @IsOptional() @IsString() @MaxLength(240) address?: string;
  @IsOptional() @IsString() @MaxLength(30) phone?: string;
  @IsOptional() @IsBoolean() isMain?: boolean;
}

class UpdateBranchDto {
  @IsOptional() @IsString() @MinLength(2) @MaxLength(120) name?: string;
  @IsOptional() @IsString() @MaxLength(80) city?: string;
  @IsOptional() @IsString() @MaxLength(240) address?: string;
  @IsOptional() @IsString() @MaxLength(30) phone?: string;
  @IsOptional() @IsBoolean() isMain?: boolean;
}

@ApiTags('Branches')
@ApiBearerAuth()
@Controller('branches')
export class BranchesController {
  constructor(private readonly branches: BranchesService) {}

  @Get()
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'فروع الشركة' })
  list(@CurrentUser() ctx: AuthContext) {
    return this.branches.list(ctx);
  }

  @Post()
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'إضافة فرع' })
  create(@CurrentUser() ctx: AuthContext, @Body() dto: CreateBranchDto) {
    return this.branches.create(ctx, dto);
  }

  @Patch(':id')
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'تعديل فرع' })
  update(@CurrentUser() ctx: AuthContext, @Param('id') id: string, @Body() dto: UpdateBranchDto) {
    return this.branches.update(ctx, id, dto);
  }

  @Delete(':id')
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'حذف فرع' })
  remove(@CurrentUser() ctx: AuthContext, @Param('id') id: string) {
    return this.branches.remove(ctx, id);
  }
}
