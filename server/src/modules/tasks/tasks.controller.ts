import { Body, Controller, Get, Param, ParseUUIDPipe, Patch, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { IsIn, IsISO8601, IsOptional, IsString, IsUUID, MaxLength, MinLength } from 'class-validator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { AuthContext } from '../../common/types/auth-context';
import { PageQueryDto } from '../../common/http/pagination';
import { CreateTaskInput, TasksService } from './tasks.service';

class ListTasksQueryDto extends PageQueryDto {
  @IsOptional() @IsIn(['me', 'team']) scope?: string;
  @IsOptional() @IsIn(['open', 'done', 'all']) status?: string;
  @IsOptional() @IsIn(['overdue', 'today']) due?: string;
}

class CreateTaskDto implements CreateTaskInput {
  @IsString() @MinLength(2) @MaxLength(200) title: string;
  @IsOptional() @IsString() @MaxLength(2000) description?: string;
  @IsOptional() @IsIn(['task', 'call', 'follow_up', 'meeting', 'viewing']) type?: string;
  @IsOptional() @IsIn(['low', 'normal', 'high', 'urgent']) priority?: string;
  @IsOptional() @IsISO8601() dueAt?: string;
  @IsOptional() @IsISO8601() remindAt?: string;
  @IsOptional() @IsUUID() assignedMembershipId?: string;
  @IsOptional() @IsUUID() leadId?: string;
  @IsOptional() @IsUUID() contactId?: string;
  @IsOptional() @IsUUID() companyId?: string;
  @IsOptional() @IsUUID() dealId?: string;
}

class UpdateTaskDto {
  @IsOptional() @IsString() @MinLength(2) @MaxLength(200) title?: string;
  @IsOptional() @IsString() @MaxLength(2000) description?: string;
  @IsOptional() @IsIn(['task', 'call', 'follow_up', 'meeting', 'viewing']) type?: string;
  @IsOptional() @IsIn(['low', 'normal', 'high', 'urgent']) priority?: string;
  @IsOptional() @IsISO8601() dueAt?: string;
  @IsOptional() @IsISO8601() remindAt?: string;
  @IsOptional() @IsUUID() assignedMembershipId?: string;
  @IsOptional() @IsIn(['open', 'in_progress', 'done', 'cancelled']) status?: string;
}

@ApiTags('Tasks')
@ApiBearerAuth()
@Controller('tasks')
export class TasksController {
  constructor(private readonly tasks: TasksService) {}

  @Get()
  @RequirePermissions('today.view')
  @ApiOperation({ summary: 'مهامي أو مهام الفريق' })
  list(@CurrentUser() ctx: AuthContext, @Query() query: ListTasksQueryDto) {
    return this.tasks.list(ctx, query);
  }

  @Post()
  @RequirePermissions('today.view')
  @ApiOperation({ summary: 'إنشاء مهمة' })
  create(@CurrentUser() ctx: AuthContext, @Body() dto: CreateTaskDto) {
    return this.tasks.create(ctx, dto);
  }

  @Patch(':id')
  @RequirePermissions('today.view')
  @ApiOperation({ summary: 'تعديل أو إكمال مهمة' })
  update(
    @CurrentUser() ctx: AuthContext,
    @Param('id', new ParseUUIDPipe()) id: string,
    @Body() dto: UpdateTaskDto,
  ) {
    return this.tasks.update(ctx, id, dto);
  }
}
