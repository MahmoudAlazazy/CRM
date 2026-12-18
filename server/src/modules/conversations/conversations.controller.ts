import { Body, Controller, Get, Param, Patch, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import {
  IsIn,
  IsOptional,
  IsString,
  IsUUID,
  Matches,
  MaxLength,
  MinLength,
} from 'class-validator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { AuthContext } from '../../common/types/auth-context';
import { ConversationsService } from './conversations.service';

class OpenConversationDto {
  @IsString() @Matches(/^\+[1-9][0-9]{7,14}$/) phoneE164: string;
  @IsOptional() @IsString() @MaxLength(120) contactName?: string;
  @IsOptional() @IsUUID() leadId?: string;
}

class ReplyDto {
  @IsString() @MinLength(1) @MaxLength(4000) body: string;
}

class StatusDto {
  @IsIn(['open', 'closed', 'archived']) status: string;
}

@ApiTags('Conversations')
@ApiBearerAuth()
@Controller('conversations')
export class ConversationsController {
  constructor(private readonly conversations: ConversationsService) {}

  @Get()
  @RequirePermissions('conversations.view')
  @ApiOperation({ summary: 'محادثات الشركة، الأحدث نشاطًا أولًا' })
  list(
    @CurrentUser() ctx: AuthContext,
    @Query('status') status?: string,
    @Query('q') q?: string,
  ) {
    return this.conversations.list(ctx, { status, q });
  }

  @Get(':id')
  @RequirePermissions('conversations.view')
  @ApiOperation({ summary: 'محادثة ورسائلها' })
  thread(@CurrentUser() ctx: AuthContext, @Param('id') id: string) {
    return this.conversations.thread(ctx, id);
  }

  @Post()
  @RequirePermissions('conversations.reply')
  @ApiOperation({ summary: 'فتح محادثة على رقم' })
  open(@CurrentUser() ctx: AuthContext, @Body() dto: OpenConversationDto) {
    return this.conversations.open(ctx, dto);
  }

  @Post(':id/messages')
  @RequirePermissions('conversations.reply')
  @ApiOperation({ summary: 'رد على المحادثة' })
  reply(@CurrentUser() ctx: AuthContext, @Param('id') id: string, @Body() dto: ReplyDto) {
    return this.conversations.reply(ctx, id, dto.body);
  }

  @Patch(':id/status')
  @RequirePermissions('conversations.change_stage')
  @ApiOperation({ summary: 'إغلاق أو أرشفة المحادثة' })
  setStatus(@CurrentUser() ctx: AuthContext, @Param('id') id: string, @Body() dto: StatusDto) {
    return this.conversations.setStatus(ctx, id, dto.status);
  }
}
