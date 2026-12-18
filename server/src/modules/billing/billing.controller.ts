import { Body, Controller, Get, Param, ParseUUIDPipe, Patch, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { Public } from '../../common/decorators/public.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { AuthContext } from '../../common/types/auth-context';
import { BillingService } from './billing.service';
import {
  AssignSubscriptionDto,
  CreatePlanDto,
  DecideRequestDto,
  ExtendTrialDto,
  TenantStatusDto,
  RequestPlanDto,
  UpdatePlanDto,
} from './dto/billing.dto';

@ApiTags('Billing')
@ApiBearerAuth()
@Controller('billing')
export class BillingController {
  constructor(private readonly billing: BillingService) {}

  @Get()
  @RequirePermissions('billing.view')
  @ApiOperation({ summary: 'اشتراك الشركة وباقتها واستهلاكها والباقات المتاحة' })
  mine(@CurrentUser() ctx: AuthContext) {
    return this.billing.mine(ctx);
  }

  @Public()
  @Get('plans')
  @ApiOperation({ summary: 'الباقات المتاحة للشركات (عامة، يستخدمها التسجيل)' })
  plans() {
    return this.billing.catalogue();
  }

  @Post('requests')
  @RequirePermissions('billing.view')
  @ApiOperation({ summary: 'طلب اشتراك في باقة يوصل لصاحب المنصة' })
  request(@CurrentUser() ctx: AuthContext, @Body() dto: RequestPlanDto) {
    return this.billing.requestPlan(ctx, dto);
  }
}

@ApiTags('Platform')
@ApiBearerAuth()
@Controller('platform')
export class PlatformController {
  constructor(private readonly billing: BillingService) {}

  @Get('plans')
  @RequirePermissions('system.console.view')
  @ApiOperation({ summary: 'كل الباقات بحدودها وأسعارها' })
  plans() {
    return this.billing.adminPlans();
  }

  @Post('plans')
  @RequirePermissions('system.console.view')
  @ApiOperation({ summary: 'باقة جديدة' })
  createPlan(@CurrentUser() ctx: AuthContext, @Body() dto: CreatePlanDto) {
    return this.billing.createPlan(ctx, dto);
  }

  @Patch('plans/:id')
  @RequirePermissions('system.console.view')
  @ApiOperation({ summary: 'تعديل سعر أو حدود أو تعطيل باقة' })
  updatePlan(
    @CurrentUser() ctx: AuthContext,
    @Param('id', new ParseUUIDPipe()) id: string,
    @Body() dto: UpdatePlanDto,
  ) {
    return this.billing.updatePlan(ctx, id, dto);
  }

  @Get('tenants')
  @RequirePermissions('system.console.view')
  @ApiOperation({ summary: 'الشركات وباقتها وحالة التجربة' })
  tenants(@CurrentUser() ctx: AuthContext, @Query('limit') limit?: string, @Query('status') status?: string) {
    return this.billing.tenants(ctx, {
      limit: limit ? Number(limit) : undefined,
      status,
    });
  }

  @Get('subscription-requests')
  @RequirePermissions('system.console.view')
  @ApiOperation({ summary: 'طلبات الاشتراك المفتوحة' })
  requests(@CurrentUser() ctx: AuthContext, @Query('status') status?: string) {
    return this.billing.platformRequests(ctx, status);
  }

  @Post('subscription-requests/:id/decision')
  @RequirePermissions('system.console.view')
  @ApiOperation({ summary: 'موافقة أو رفض طلب اشتراك' })
  decide(
    @CurrentUser() ctx: AuthContext,
    @Param('id', new ParseUUIDPipe()) id: string,
    @Body() dto: DecideRequestDto,
  ) {
    return this.billing.decideRequest(ctx, id, dto);
  }

  @Post('tenants/:id/trial')
  @RequirePermissions('system.console.view')
  @ApiOperation({ summary: 'تمديد تجربة شركة بعدد أيام' })
  extendTrial(
    @CurrentUser() ctx: AuthContext,
    @Param('id', new ParseUUIDPipe()) id: string,
    @Body() dto: ExtendTrialDto,
  ) {
    return this.billing.extendTrial(ctx, id, dto.days);
  }

  @Patch('tenants/:id/status')
  @RequirePermissions('system.console.view')
  @ApiOperation({ summary: 'إيقاف أو تفعيل شركة' })
  setTenantStatus(
    @CurrentUser() ctx: AuthContext,
    @Param('id', new ParseUUIDPipe()) id: string,
    @Body() dto: TenantStatusDto,
  ) {
    return this.billing.setTenantStatus(ctx, id, dto.status, dto.reason);
  }

  @Post('tenants/:id/subscription')
  @RequirePermissions('system.console.view')
  @ApiOperation({ summary: 'تحديد باقة لشركة أو خصم خاص لها' })
  assign(
    @CurrentUser() ctx: AuthContext,
    @Param('id', new ParseUUIDPipe()) id: string,
    @Body() dto: AssignSubscriptionDto,
  ) {
    return this.billing.assignSubscription(ctx, id, dto);
  }
}
