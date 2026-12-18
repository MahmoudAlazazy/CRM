import { Body, Controller, Get, Patch } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { IsIn } from 'class-validator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { Public } from '../../common/decorators/public.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { AuthContext } from '../../common/types/auth-context';
import { PlatformSettingsService } from './platform-settings.service';

class PaymentModeDto {
  @IsIn(['manual', 'online']) paymentMode: 'manual' | 'online';
}

@ApiTags('Platform settings')
@ApiBearerAuth()
@Controller('settings/platform')
export class PlatformSettingsController {
  constructor(private readonly settings: PlatformSettingsService) {}

  @Public()
  @Get()
  @ApiOperation({ summary: 'وضع الدفع الحالي (يقرأه التطبيق قبل عرض الاشتراك)' })
  read() {
    return this.settings.publicSettings();
  }

  @Patch('payment-mode')
  @RequirePermissions('system.console.view')
  @ApiOperation({ summary: 'تحويل وضع الدفع بين يدوي وأونلاين' })
  setMode(@CurrentUser() ctx: AuthContext, @Body() dto: PaymentModeDto) {
    return this.settings.setPaymentMode(ctx, dto.paymentMode);
  }
}
