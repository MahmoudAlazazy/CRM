import { Controller, Get, Param, ParseUUIDPipe, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { AuthContext } from '../../common/types/auth-context';
import { PipelinesService } from './pipelines.service';

@ApiTags('Pipelines')
@ApiBearerAuth()
@Controller('pipelines')
export class PipelinesController {
  constructor(private readonly pipelines: PipelinesService) {}

  @Get()
  @RequirePermissions('pipeline.view')
  @ApiOperation({ summary: 'المسارات ومراحلها' })
  list(@CurrentUser() ctx: AuthContext) {
    return this.pipelines.list(ctx);
  }

  @Get(':id/board')
  @RequirePermissions('pipeline.view')
  @ApiOperation({ summary: 'أعمدة البورد بعدد وكروت' })
  board(
    @CurrentUser() ctx: AuthContext,
    @Param('id', new ParseUUIDPipe()) id: string,
    @Query('perColumn') perColumn?: string,
  ) {
    return this.pipelines.board(ctx, id, Math.min(Number(perColumn) || 20, 50));
  }
}
