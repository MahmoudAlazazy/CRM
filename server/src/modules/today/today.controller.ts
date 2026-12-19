import { Controller, Get } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { AuthContext } from '../../common/types/auth-context';
import { TodayService } from './today.service';

@ApiTags('Today')
@ApiBearerAuth()
@Controller('today')
export class TodayController {
  constructor(private readonly today: TodayService) {}

  @Get()
  @RequirePermissions('today.view')
  @ApiOperation({ summary: 'شغل النهارده: المهام وأرقام الشهر وترتيب الفريق' })
  work(@CurrentUser() ctx: AuthContext) {
    return this.today.work(ctx);
  }
}
