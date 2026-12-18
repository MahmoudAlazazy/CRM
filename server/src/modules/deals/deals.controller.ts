import { Body, Controller, Get, Param, ParseUUIDPipe, Patch, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { AuthContext } from '../../common/types/auth-context';
import { DealsService } from './deals.service';
import { CloseDealDto, CreateDealDto, ListDealsQueryDto, UpdateDealDto } from './dto/deal.dto';

/**
 * Deals ride on the board permission for reads (pipeline.view) and on the sales
 * edit permission for writes (leads.edit) — both keys exist in the catalog; no
 * new permission key is introduced here.
 */
@ApiTags('Deals')
@ApiBearerAuth()
@Controller('deals')
export class DealsController {
  constructor(private readonly deals: DealsService) {}

  @Get()
  @RequirePermissions('pipeline.view')
  @ApiOperation({ summary: 'قائمة الصفقات' })
  list(@CurrentUser() ctx: AuthContext, @Query() query: ListDealsQueryDto) {
    return this.deals.list(ctx, query);
  }

  @Post()
  @RequirePermissions('leads.edit')
  @ApiOperation({ summary: 'إنشاء صفقة' })
  create(@CurrentUser() ctx: AuthContext, @Body() dto: CreateDealDto) {
    return this.deals.create(ctx, dto);
  }

  @Get(':id')
  @RequirePermissions('pipeline.view')
  @ApiOperation({ summary: 'صفقة واحدة' })
  get(@CurrentUser() ctx: AuthContext, @Param('id', new ParseUUIDPipe()) id: string) {
    return this.deals.get(ctx, id);
  }

  @Patch(':id')
  @RequirePermissions('leads.edit')
  @ApiOperation({ summary: 'تعديل صفقة' })
  update(
    @CurrentUser() ctx: AuthContext,
    @Param('id', new ParseUUIDPipe()) id: string,
    @Body() dto: UpdateDealDto,
  ) {
    return this.deals.update(ctx, id, dto);
  }

  @Post(':id/close')
  @RequirePermissions('leads.edit')
  @ApiOperation({ summary: 'إغلاق الصفقة: مكسب أو خسارة' })
  close(
    @CurrentUser() ctx: AuthContext,
    @Param('id', new ParseUUIDPipe()) id: string,
    @Body() dto: CloseDealDto,
  ) {
    return this.deals.close(ctx, id, dto);
  }
}
