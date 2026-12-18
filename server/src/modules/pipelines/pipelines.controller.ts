import { Body, Controller, Delete, Get, Param, ParseUUIDPipe, Patch, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { AuthContext } from '../../common/types/auth-context';
import { IsIn, IsInt, IsOptional, IsString, Max, MaxLength, Min, MinLength } from 'class-validator';
import { PipelinesService } from './pipelines.service';

class CreateStageDto {
  @IsString() @MinLength(2) @MaxLength(60) name: string;
  @IsOptional() @IsIn(['open', 'won', 'lost']) category?: string;
  @IsOptional() @IsInt() @Min(0) @Max(100) probability?: number;
}

class UpdateStageDto {
  @IsOptional() @IsString() @MinLength(2) @MaxLength(60) name?: string;
  @IsOptional() @IsIn(['open', 'won', 'lost']) category?: string;
  @IsOptional() @IsInt() @Min(0) @Max(100) probability?: number;
}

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

  @Post(':id/stages')
  @RequirePermissions('pipeline.view')
  @ApiOperation({ summary: 'إضافة مرحلة' })
  createStage(
    @CurrentUser() ctx: AuthContext,
    @Param('id', new ParseUUIDPipe()) id: string,
    @Body() dto: CreateStageDto,
  ) {
    return this.pipelines.createStage(ctx, id, dto);
  }

  @Patch(':id/stages/:stageId')
  @RequirePermissions('pipeline.view')
  @ApiOperation({ summary: 'تعديل مرحلة' })
  updateStage(
    @CurrentUser() ctx: AuthContext,
    @Param('id', new ParseUUIDPipe()) id: string,
    @Param('stageId', new ParseUUIDPipe()) stageId: string,
    @Body() dto: UpdateStageDto,
  ) {
    return this.pipelines.updateStage(ctx, id, stageId, dto);
  }

  @Delete(':id/stages/:stageId')
  @RequirePermissions('pipeline.view')
  @ApiOperation({ summary: 'إخفاء مرحلة' })
  removeStage(
    @CurrentUser() ctx: AuthContext,
    @Param('id', new ParseUUIDPipe()) id: string,
    @Param('stageId', new ParseUUIDPipe()) stageId: string,
  ) {
    return this.pipelines.removeStage(ctx, id, stageId);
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
