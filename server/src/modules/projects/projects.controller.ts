import { Body, Controller, Delete, Get, Param, Patch, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import {
  IsIn,
  IsInt,
  IsNumber,
  IsOptional,
  IsString,
  IsUUID,
  MaxLength,
  Min,
  MinLength,
} from 'class-validator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { AuthContext } from '../../common/types/auth-context';
import { ProjectsService } from './projects.service';

const UNIT_TYPES = ['apartment', 'villa', 'office', 'shop', 'land'];

class CreateProjectDto {
  @IsString() @MinLength(2) @MaxLength(120) name: string;
  @IsOptional() @IsString() @MaxLength(80) city?: string;
  @IsOptional() @IsString() @MaxLength(120) developer?: string;
  @IsOptional() @IsString() @MaxLength(500) description?: string;
  @IsOptional() @IsIn(['active', 'completed', 'paused']) status?: string;
}

class UpdateProjectDto {
  @IsOptional() @IsString() @MinLength(2) @MaxLength(120) name?: string;
  @IsOptional() @IsString() @MaxLength(80) city?: string;
  @IsOptional() @IsString() @MaxLength(120) developer?: string;
  @IsOptional() @IsString() @MaxLength(500) description?: string;
  @IsOptional() @IsIn(['active', 'completed', 'paused']) status?: string;
}

class CreateUnitDto {
  @IsUUID() projectId: string;
  @IsString() @MinLength(1) @MaxLength(40) code: string;
  @IsOptional() @IsIn(UNIT_TYPES) unitType?: string;
  @IsOptional() @IsInt() @Min(0) bedrooms?: number;
  @IsOptional() @IsInt() @Min(0) bathrooms?: number;
  @IsOptional() @IsNumber() @Min(0) areaSqm?: number;
  @IsNumber() @Min(0) price: number;
  @IsOptional() @IsNumber() @Min(0) downPayment?: number;
  @IsOptional() @IsInt() @Min(0) installmentYears?: number;
  @IsOptional() @IsIn(['available', 'reserved', 'sold']) status?: string;
  @IsOptional() @IsString() @MaxLength(20) floor?: string;
  @IsOptional() @IsString() @MaxLength(500) notes?: string;
}

class UpdateUnitDto {
  @IsOptional() @IsString() @MinLength(1) @MaxLength(40) code?: string;
  @IsOptional() @IsIn(UNIT_TYPES) unitType?: string;
  @IsOptional() @IsInt() @Min(0) bedrooms?: number;
  @IsOptional() @IsInt() @Min(0) bathrooms?: number;
  @IsOptional() @IsNumber() @Min(0) areaSqm?: number;
  @IsOptional() @IsNumber() @Min(0) price?: number;
  @IsOptional() @IsNumber() @Min(0) downPayment?: number;
  @IsOptional() @IsInt() @Min(0) installmentYears?: number;
  @IsOptional() @IsIn(['available', 'reserved', 'sold']) status?: string;
  @IsOptional() @IsString() @MaxLength(20) floor?: string;
  @IsOptional() @IsString() @MaxLength(500) notes?: string;
}

@ApiTags('Projects')
@ApiBearerAuth()
@Controller('projects')
export class ProjectsController {
  constructor(private readonly projects: ProjectsService) {}

  @Get()
  @RequirePermissions('units.view')
  @ApiOperation({ summary: 'مشاريع الشركة وعدد وحداتها' })
  list(@CurrentUser() ctx: AuthContext) {
    return this.projects.listProjects(ctx);
  }

  @Post()
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'إضافة مشروع' })
  create(@CurrentUser() ctx: AuthContext, @Body() dto: CreateProjectDto) {
    return this.projects.createProject(ctx, dto);
  }

  @Patch(':id')
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'تعديل مشروع' })
  update(@CurrentUser() ctx: AuthContext, @Param('id') id: string, @Body() dto: UpdateProjectDto) {
    return this.projects.updateProject(ctx, id, dto);
  }

  @Delete(':id')
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'حذف مشروع' })
  remove(@CurrentUser() ctx: AuthContext, @Param('id') id: string) {
    return this.projects.removeProject(ctx, id);
  }
}

@ApiTags('Units')
@ApiBearerAuth()
@Controller('units')
export class UnitsController {
  constructor(private readonly projects: ProjectsService) {}

  @Get()
  @RequirePermissions('units.view')
  @ApiOperation({ summary: 'وحدات الشركة، مع تصفية بالمشروع' })
  list(@CurrentUser() ctx: AuthContext, @Query('projectId') projectId?: string) {
    return this.projects.listUnits(ctx, projectId);
  }

  @Post()
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'إضافة وحدة' })
  create(@CurrentUser() ctx: AuthContext, @Body() dto: CreateUnitDto) {
    return this.projects.createUnit(ctx, dto);
  }

  @Patch(':id')
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'تعديل وحدة' })
  update(@CurrentUser() ctx: AuthContext, @Param('id') id: string, @Body() dto: UpdateUnitDto) {
    return this.projects.updateUnit(ctx, id, dto);
  }

  @Delete(':id')
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'حذف وحدة' })
  remove(@CurrentUser() ctx: AuthContext, @Param('id') id: string) {
    return this.projects.removeUnit(ctx, id);
  }

  @Get('match/:leadId')
  @RequirePermissions('units.view')
  @ApiOperation({ summary: 'الوحدات المناسبة لليد' })
  match(@CurrentUser() ctx: AuthContext, @Param('leadId') leadId: string) {
    return this.projects.matchForLead(ctx, leadId);
  }
}
