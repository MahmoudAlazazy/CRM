import { Body, Controller, Delete, Get, Param, Patch, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { IsArray, IsBoolean, IsIn, IsObject, IsOptional, IsString, MaxLength, MinLength } from 'class-validator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { AuthContext } from '../../common/types/auth-context';
import { WorkflowsService } from './workflows.service';

const TRIGGERS = ['lead.created', 'lead.stage_changed', 'lead.no_reply_days', 'unit.booked'];

class CreateWorkflowDto {
  @IsString() @MinLength(2) @MaxLength(120) name: string;
  @IsOptional() @IsBoolean() enabled?: boolean;
  @IsIn(TRIGGERS) trigger: string;
  @IsOptional() @IsObject() triggerConfig?: Record<string, unknown>;
  @IsOptional() @IsObject() conditions?: Record<string, unknown>;
  @IsArray() actions: Record<string, unknown>[];
}

class UpdateWorkflowDto {
  @IsOptional() @IsString() @MinLength(2) @MaxLength(120) name?: string;
  @IsOptional() @IsBoolean() enabled?: boolean;
  @IsOptional() @IsIn(TRIGGERS) trigger?: string;
  @IsOptional() @IsObject() triggerConfig?: Record<string, unknown>;
  @IsOptional() @IsObject() conditions?: Record<string, unknown>;
  @IsOptional() @IsArray() actions?: Record<string, unknown>[];
}

@ApiTags('Workflows')
@ApiBearerAuth()
@Controller('workflows')
export class WorkflowsController {
  constructor(private readonly workflows: WorkflowsService) {}

  @Get()
  @RequirePermissions('automation.manage')
  @ApiOperation({ summary: 'قواعد الأتمتة' })
  list(@CurrentUser() ctx: AuthContext) {
    return this.workflows.list(ctx);
  }

  @Post()
  @RequirePermissions('automation.manage')
  @ApiOperation({ summary: 'قاعدة أتمتة جديدة' })
  create(@CurrentUser() ctx: AuthContext, @Body() dto: CreateWorkflowDto) {
    return this.workflows.create(ctx, dto as never);
  }

  @Patch(':id')
  @RequirePermissions('automation.manage')
  @ApiOperation({ summary: 'تعديل قاعدة' })
  update(@CurrentUser() ctx: AuthContext, @Param('id') id: string, @Body() dto: UpdateWorkflowDto) {
    return this.workflows.update(ctx, id, dto as never);
  }

  @Delete(':id')
  @RequirePermissions('automation.manage')
  @ApiOperation({ summary: 'حذف قاعدة' })
  remove(@CurrentUser() ctx: AuthContext, @Param('id') id: string) {
    return this.workflows.remove(ctx, id);
  }

  @Get('runs')
  @RequirePermissions('automation.manage')
  @ApiOperation({ summary: 'سجل تشغيل القواعد' })
  runs(
    @CurrentUser() ctx: AuthContext,
    @Query('workflowId') workflowId?: string,
    @Query('limit') limit?: string,
  ) {
    return this.workflows.runs(ctx, workflowId, limit ? Number(limit) : 50);
  }
}
