import { Body, Controller, Get, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { IsIn, IsString, MaxLength } from 'class-validator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { Public } from '../../common/decorators/public.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { AuthContext } from '../../common/types/auth-context';
import { PaymentsService } from './payments.service';
import { PaymobService } from './paymob.service';

class CheckoutDto {
  @IsString() @MaxLength(32) planCode: string;
  @IsIn(['monthly', 'yearly']) billingCycle: 'monthly' | 'yearly';
}

@ApiTags('Payments')
@ApiBearerAuth()
@Controller('billing')
export class PaymentsController {
  constructor(
    private readonly payments: PaymentsService,
    private readonly paymob: PaymobService,
  ) {}

  @Post('checkout')
  @RequirePermissions('billing.view')
  @ApiOperation({ summary: 'بدء دفع أونلاين لباقة (Paymob)' })
  checkout(@CurrentUser() ctx: AuthContext, @Body() dto: CheckoutDto) {
    return this.payments.checkout(ctx, dto.planCode, dto.billingCycle);
  }

  @Public()
  @Post('paymob/callback')
  @ApiOperation({ summary: 'رد Paymob بعد الدفع (موقّع بـHMAC)' })
  callback(@Body() body: Record<string, unknown>, @Query('hmac') hmac?: string) {
    return this.payments.handleCallback(body, hmac ?? '');
  }

  @Public()
  @Get('paymob/ready')
  @ApiOperation({ summary: 'هل الدفع الأونلاين متاح (المفاتيح موجودة)' })
  ready() {
    return { configured: this.paymob.configured };
  }
}
