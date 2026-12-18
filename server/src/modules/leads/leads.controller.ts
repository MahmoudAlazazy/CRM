import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Query,
} from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { LeadsService } from './leads.service';
import { ActivitiesService } from '../activities/activities.service';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { AuthContext } from '../../common/types/auth-context';
import {
  AssignLeadDto,
  CreateActivityDto,
  CreateLeadDto,
  DuplicateQueryDto,
  ListLeadsQueryDto,
  LoseLeadDto,
  MoveStageDto,
  UpdateLeadDto,
} from './dto/lead.dto';

@ApiTags('Leads')
@ApiBearerAuth()
@Controller('leads')
export class LeadsController {
  constructor(
    private readonly leads: LeadsService,
    private readonly activities: ActivitiesService,
  ) {}

  @Get()
  @RequirePermissions('leads.view')
  @ApiOperation({ summary: 'قائمة بفلترة وبحث' })
  list(@CurrentUser() ctx: AuthContext, @Query() query: ListLeadsQueryDto) {
    return this.leads.list(ctx, query);
  }

  @Get('duplicates')
  @RequirePermissions('leads.view')
  @ApiOperation({ summary: 'كشف تكرار بالرقم أو الاسم' })
  duplicates(@CurrentUser() ctx: AuthContext, @Query() query: DuplicateQueryDto) {
    return this.leads.duplicates(ctx, query.phone, query.name);
  }

  @Post()
  @RequirePermissions('leads.edit')
  @ApiOperation({ summary: 'إنشاء ليد' })
  create(@CurrentUser() ctx: AuthContext, @Body() dto: CreateLeadDto) {
    return this.leads.create(ctx, dto);
  }

  @Get(':id')
  @RequirePermissions('leads.view')
  @ApiOperation({ summary: 'ملف ليد كامل' })
  get(@CurrentUser() ctx: AuthContext, @Param('id', new ParseUUIDPipe()) id: string) {
    return this.leads.get(ctx, id);
  }

  @Patch(':id')
  @RequirePermissions('leads.edit')
  @ApiOperation({ summary: 'تعديل بيانات' })
  update(
    @CurrentUser() ctx: AuthContext,
    @Param('id', new ParseUUIDPipe()) id: string,
    @Body() dto: UpdateLeadDto,
  ) {
    return this.leads.update(ctx, id, dto);
  }

  @Delete(':id')
  @RequirePermissions('leads.edit')
  @HttpCode(204)
  @ApiOperation({ summary: 'حذف ناعم' })
  async remove(@CurrentUser() ctx: AuthContext, @Param('id', new ParseUUIDPipe()) id: string) {
    await this.leads.remove(ctx, id);
  }

  @Post(':id/assign')
  @RequirePermissions('conversations.assign')
  @ApiOperation({ summary: 'تعيين مالك' })
  assign(
    @CurrentUser() ctx: AuthContext,
    @Param('id', new ParseUUIDPipe()) id: string,
    @Body() dto: AssignLeadDto,
  ) {
    return this.leads.assign(ctx, id, dto.ownerMembershipId ?? null);
  }

  @Post(':id/stage')
  @RequirePermissions('conversations.change_stage')
  @ApiOperation({ summary: 'نقل المرحلة' })
  moveStage(
    @CurrentUser() ctx: AuthContext,
    @Param('id', new ParseUUIDPipe()) id: string,
    @Body() dto: MoveStageDto,
  ) {
    return this.leads.moveStage(ctx, id, dto.stageId);
  }

  @Post(':id/lose')
  @RequirePermissions('leads.edit')
  @ApiOperation({ summary: 'تسجيل سبب خسارة' })
  lose(
    @CurrentUser() ctx: AuthContext,
    @Param('id', new ParseUUIDPipe()) id: string,
    @Body() dto: LoseLeadDto,
  ) {
    return this.leads.lose(ctx, id, dto.reason);
  }

  @Get(':id/activities')
  @RequirePermissions('leads.view')
  @ApiOperation({ summary: 'سجل التواصل' })
  listActivities(@CurrentUser() ctx: AuthContext, @Param('id', new ParseUUIDPipe()) id: string) {
    return this.activities.listForLead(ctx, id);
  }

  @Post(':id/activities')
  @RequirePermissions('leads.edit')
  @ApiOperation({ summary: 'تسجيل مكالمة أو نتيجة' })
  createActivity(
    @CurrentUser() ctx: AuthContext,
    @Param('id', new ParseUUIDPipe()) id: string,
    @Body() dto: CreateActivityDto,
  ) {
    return this.activities.createForLead(ctx, id, dto);
  }
}
