import { Body, Controller, Get, Param, Post, Res } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { IsIn, IsOptional, IsString, MaxLength } from 'class-validator';
import type { Response } from 'express';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { AuthContext } from '../../common/types/auth-context';
import { ALLOWED_IMAGE_TYPES, FilesService } from './files.service';

class UploadImageDto {
  @IsString() @MaxLength(200) filename: string;
  @IsIn(ALLOWED_IMAGE_TYPES) mimeType: string;
  @IsString() base64: string;
  @IsOptional() @IsString() @MaxLength(40) entityType?: string;
}

@ApiTags('Files')
@ApiBearerAuth()
@Controller('files')
export class FilesController {
  constructor(private readonly files: FilesService) {}

  @Post('images')
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'رفع صورة (شعار الشركة)' })
  upload(@CurrentUser() ctx: AuthContext, @Body() dto: UploadImageDto) {
    return this.files.uploadImage(ctx, dto);
  }

  @Post('logo')
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'رفع شعار الشركة وربطه بالشركة' })
  async uploadLogo(@CurrentUser() ctx: AuthContext, @Body() dto: UploadImageDto) {
    return this.files.uploadLogo(ctx, dto);
  }

  @Get('logo')
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'شعار الشركة الحالي' })
  logo(@CurrentUser() ctx: AuthContext) {
    return this.files.currentLogo(ctx);
  }

  @Get(':id')
  @RequirePermissions('settings.manage')
  @ApiOperation({ summary: 'قراءة صورة مرفوعة' })
  async read(@CurrentUser() ctx: AuthContext, @Param('id') id: string, @Res() res: Response) {
    const file = await this.files.read(ctx, id);
    res.setHeader('content-type', file.mimeType);
    res.setHeader('cache-control', 'private, max-age=300');
    res.send(file.data);
  }
}
