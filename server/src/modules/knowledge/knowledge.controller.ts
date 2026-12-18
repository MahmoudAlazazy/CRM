import { Body, Controller, Delete, Get, Param, Patch, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { ArrayMaxSize, IsArray, IsOptional, IsString, MaxLength, MinLength } from 'class-validator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { AuthContext } from '../../common/types/auth-context';
import { KnowledgeService } from './knowledge.service';

class CreateArticleDto {
  @IsString() @MinLength(2) @MaxLength(160) title: string;
  @IsString() @MinLength(2) @MaxLength(8000) body: string;
  @IsOptional() @IsArray() @ArrayMaxSize(10) @IsString({ each: true }) tags?: string[];
}

class UpdateArticleDto {
  @IsOptional() @IsString() @MinLength(2) @MaxLength(160) title?: string;
  @IsOptional() @IsString() @MinLength(2) @MaxLength(8000) body?: string;
  @IsOptional() @IsArray() @ArrayMaxSize(10) @IsString({ each: true }) tags?: string[];
}

@ApiTags('Knowledge')
@ApiBearerAuth()
@Controller('knowledge')
export class KnowledgeController {
  constructor(private readonly knowledge: KnowledgeService) {}

  @Get()
  @RequirePermissions('ai.manage')
  @ApiOperation({ summary: 'مقالات قاعدة المعرفة' })
  list(@CurrentUser() ctx: AuthContext, @Query('q') q?: string) {
    return this.knowledge.list(ctx, q);
  }

  @Post()
  @RequirePermissions('ai.manage')
  @ApiOperation({ summary: 'مقال جديد' })
  create(@CurrentUser() ctx: AuthContext, @Body() dto: CreateArticleDto) {
    return this.knowledge.create(ctx, dto);
  }

  @Patch(':id')
  @RequirePermissions('ai.manage')
  @ApiOperation({ summary: 'تعديل مقال' })
  update(@CurrentUser() ctx: AuthContext, @Param('id') id: string, @Body() dto: UpdateArticleDto) {
    return this.knowledge.update(ctx, id, dto);
  }

  @Delete(':id')
  @RequirePermissions('ai.manage')
  @ApiOperation({ summary: 'حذف مقال' })
  remove(@CurrentUser() ctx: AuthContext, @Param('id') id: string) {
    return this.knowledge.remove(ctx, id);
  }
}
