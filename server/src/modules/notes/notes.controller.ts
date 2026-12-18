import { Body, Controller, Get, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { IsBoolean, IsIn, IsOptional, IsString, IsUUID, MaxLength, MinLength } from 'class-validator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { AuthContext } from '../../common/types/auth-context';
import { PageQueryDto } from '../../common/http/pagination';
import { NotesService } from './notes.service';

class ListNotesQueryDto extends PageQueryDto {
  @IsOptional() @IsUUID() leadId?: string;
  @IsOptional() @IsUUID() contactId?: string;
}

class CreateNoteDto {
  @IsString() @MinLength(1) @MaxLength(4000) body: string;
  @IsOptional() @IsUUID() leadId?: string;
  @IsOptional() @IsUUID() contactId?: string;
  @IsOptional() @IsIn(['team', 'private']) visibility?: string;
  @IsOptional() @IsBoolean() isPinned?: boolean;
}

@ApiTags('Notes')
@ApiBearerAuth()
@Controller('notes')
export class NotesController {
  constructor(private readonly notes: NotesService) {}

  @Get()
  @RequirePermissions('leads.view')
  @ApiOperation({ summary: 'ملاحظات سجل' })
  list(@CurrentUser() ctx: AuthContext, @Query() query: ListNotesQueryDto) {
    return this.notes.list(ctx, query);
  }

  @Post()
  @RequirePermissions('leads.edit')
  @ApiOperation({ summary: 'إضافة ملاحظة' })
  create(@CurrentUser() ctx: AuthContext, @Body() dto: CreateNoteDto) {
    return this.notes.create(ctx, dto);
  }
}
