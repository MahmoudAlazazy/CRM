import { Body, Controller, Get, Put, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { AuthContext } from '../../common/types/auth-context';
import { CurrentGoalQueryDto, SetGoalDto } from './dto/goal.dto';
import { GoalPeriod, GoalsService } from './goals.service';

@ApiTags('Goals')
@ApiBearerAuth()
@Controller('goals')
export class GoalsController {
  constructor(private readonly goals: GoalsService) {}

  @Get('current')
  @RequirePermissions('dashboard.view')
  @ApiOperation({ summary: 'هدف الشركة وتقدّمه محسوب من الصفقات المقفولة مكسب' })
  current(@CurrentUser() ctx: AuthContext, @Query() query: CurrentGoalQueryDto) {
    return this.goals.current(ctx, (query.period ?? 'month') as GoalPeriod);
  }

  @Put()
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'تحديد هدف الشركة للفترة' })
  set(@CurrentUser() ctx: AuthContext, @Body() dto: SetGoalDto) {
    return this.goals.set(ctx, dto);
  }
}
