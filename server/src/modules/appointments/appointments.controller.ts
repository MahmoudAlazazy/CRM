import { Body, Controller, Delete, Get, Param, Patch, Post, Query } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import {
  IsBoolean,
  IsIn,
  IsInt,
  IsISO8601,
  IsOptional,
  IsString,
  IsUUID,
  MaxLength,
  Min,
  MinLength,
} from 'class-validator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { RequirePermissions } from '../../common/decorators/permissions.decorator';
import { AuthContext } from '../../common/types/auth-context';
import { AppointmentsService } from './appointments.service';

const TYPES = ['viewing', 'onlineMeeting', 'call', 'office'];
const OUTCOMES = ['attended', 'noShow', 'postponed'];
const INTERESTS = ['interested', 'notInterested'];

class CreateAppointmentDto {
  @IsString() @MinLength(2) @MaxLength(160) title: string;
  @IsString() @MinLength(2) @MaxLength(120) leadName: string;
  @IsString() @MinLength(2) @MaxLength(120) ownerName: string;
  @IsOptional() @IsIn(TYPES) type?: string;
  @IsISO8601() startsAt: string;
  @IsOptional() @IsInt() @Min(5) durationMinutes?: number;
  @IsString() @MinLength(1) @MaxLength(200) place: string;
  @IsOptional() @IsString() @MaxLength(2000) notes?: string;
  @IsOptional() @IsBoolean() remindCustomer?: boolean;
  @IsOptional() @IsBoolean() remindEmployee?: boolean;
  @IsOptional() @IsUUID() leadId?: string;
  @IsOptional() @IsUUID() unitId?: string;
  @IsOptional() @IsUUID() assignedMembershipId?: string;
}

class UpdateAppointmentDto {
  @IsOptional() @IsString() @MinLength(2) @MaxLength(160) title?: string;
  @IsOptional() @IsString() @MinLength(2) @MaxLength(120) leadName?: string;
  @IsOptional() @IsString() @MinLength(2) @MaxLength(120) ownerName?: string;
  @IsOptional() @IsIn(TYPES) type?: string;
  @IsOptional() @IsISO8601() startsAt?: string;
  @IsOptional() @IsInt() @Min(5) durationMinutes?: number;
  @IsOptional() @IsString() @MaxLength(200) place?: string;
  @IsOptional() @IsString() @MaxLength(2000) notes?: string;
  @IsOptional() @IsBoolean() remindCustomer?: boolean;
  @IsOptional() @IsBoolean() remindEmployee?: boolean;
  @IsOptional() @IsIn(OUTCOMES) outcome?: string;
  @IsOptional() @IsIn(INTERESTS) interest?: string;
  @IsOptional() @IsUUID() leadId?: string;
  @IsOptional() @IsUUID() unitId?: string;
}

@ApiTags('Agenda')
@ApiBearerAuth()
@Controller('appointments')
export class AppointmentsController {
  constructor(private readonly appointments: AppointmentsService) {}

  @Get()
  @RequirePermissions('agenda.view')
  @ApiOperation({ summary: 'أجندة أسبوع' })
  list(@CurrentUser() ctx: AuthContext, @Query('from') from?: string, @Query('to') to?: string) {
    return this.appointments.list(ctx, from, to);
  }

  @Post()
  @RequirePermissions('agenda.manage')
  @ApiOperation({ summary: 'ميعاد جديد' })
  create(@CurrentUser() ctx: AuthContext, @Body() dto: CreateAppointmentDto) {
    return this.appointments.create(ctx, dto);
  }

  @Patch(':id')
  @RequirePermissions('agenda.manage')
  @ApiOperation({ summary: 'تعديل أو نتيجة' })
  update(
    @CurrentUser() ctx: AuthContext,
    @Param('id') id: string,
    @Body() dto: UpdateAppointmentDto,
  ) {
    return this.appointments.update(ctx, id, dto);
  }

  @Delete(':id')
  @RequirePermissions('agenda.manage')
  @ApiOperation({ summary: 'حذف ميعاد' })
  remove(@CurrentUser() ctx: AuthContext, @Param('id') id: string) {
    return this.appointments.remove(ctx, id);
  }
}
