import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import {
  IsIn,
  IsInt,
  IsISO8601,
  IsNumber,
  IsOptional,
  IsString,
  IsUUID,
  Matches,
  Max,
  MaxLength,
  Min,
  MinLength,
} from 'class-validator';
import { PageQueryDto } from '../../../common/http/pagination';

const SOURCES = ['website', 'whatsapp', 'facebook', 'instagram', 'referral', 'walk_in', 'call', 'import', 'manual'];
const UNIT_TYPES = ['apartment', 'villa', 'office', 'shop', 'land'];

export class CreateLeadDto {
  @ApiProperty({ example: 'سارة إبراهيم' })
  @IsString()
  @MinLength(2, { message: 'fullName' })
  @MaxLength(200)
  fullName: string;

  @ApiProperty({ example: '01012345678', description: 'Normalised to E.164 on write, original kept' })
  @IsString()
  @Matches(/^\+?[0-9][0-9\s-]{6,24}$/, { message: 'phone' })
  phone: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  @MaxLength(24)
  phoneSecondary?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  @MaxLength(254)
  email?: string;

  @ApiPropertyOptional({ enum: SOURCES })
  @IsOptional()
  @IsIn(SOURCES, { message: 'source' })
  source?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  @MaxLength(200)
  sourceDetail?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsUUID()
  ownerMembershipId?: string;

  @ApiPropertyOptional({ description: 'Stage id or key' })
  @IsOptional()
  @IsString()
  @MaxLength(64)
  stageId?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsUUID()
  pipelineId?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @Type(() => Number)
  @IsNumber({ maxDecimalPlaces: 2 })
  @Min(0)
  budgetAmount?: number;

  @ApiPropertyOptional({ example: 'EGP' })
  @IsOptional()
  @Matches(/^[A-Z]{3}$/, { message: 'budgetCurrency' })
  budgetCurrency?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  @MaxLength(2000)
  requirement?: string;

  @ApiPropertyOptional({ enum: UNIT_TYPES })
  @IsOptional()
  @IsIn(UNIT_TYPES, { message: 'unitType' })
  unitType?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  @MaxLength(200)
  projectName?: string;

  @ApiPropertyOptional({ minimum: 0, maximum: 100 })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  @Max(100)
  score?: number;
}

export class UpdateLeadDto {
  @ApiPropertyOptional() @IsOptional() @IsString() @MinLength(2) @MaxLength(200) fullName?: string;
  @ApiPropertyOptional() @IsOptional() @Matches(/^\+?[0-9][0-9\s-]{6,24}$/, { message: 'phone' }) phone?: string;
  @ApiPropertyOptional() @IsOptional() @IsString() @MaxLength(24) phoneSecondary?: string;
  @ApiPropertyOptional() @IsOptional() @IsString() @MaxLength(254) email?: string;
  @ApiPropertyOptional({ enum: SOURCES }) @IsOptional() @IsIn(SOURCES) source?: string;
  @ApiPropertyOptional() @IsOptional() @IsString() @MaxLength(200) sourceDetail?: string;
  @ApiPropertyOptional() @IsOptional() @IsUUID() ownerMembershipId?: string;
  @ApiPropertyOptional({ description: 'Stage id or key' }) @IsOptional() @IsString() @MaxLength(64) stageId?: string;
  @ApiPropertyOptional() @IsOptional() @Type(() => Number) @IsNumber({ maxDecimalPlaces: 2 }) @Min(0) budgetAmount?: number;
  @ApiPropertyOptional() @IsOptional() @Matches(/^[A-Z]{3}$/) budgetCurrency?: string;
  @ApiPropertyOptional() @IsOptional() @IsString() @MaxLength(2000) requirement?: string;
  @ApiPropertyOptional({ enum: UNIT_TYPES }) @IsOptional() @IsIn(UNIT_TYPES) unitType?: string;
  @ApiPropertyOptional() @IsOptional() @IsString() @MaxLength(200) projectName?: string;
  @ApiPropertyOptional() @IsOptional() @Type(() => Number) @IsInt() @Min(0) @Max(100) score?: number;
}

export class ListLeadsQueryDto extends PageQueryDto {
  @ApiPropertyOptional({ description: 'Stage key or id' })
  @IsOptional() @IsString() @MaxLength(64) stage?: string;

  @ApiPropertyOptional({ description: 'Membership id, or "me"' })
  @IsOptional() @IsString() @MaxLength(64) owner?: string;

  @ApiPropertyOptional({ enum: ['open', 'converted', 'lost', 'archived'] })
  @IsOptional() @IsIn(['open', 'converted', 'lost', 'archived']) status?: string;

  @ApiPropertyOptional({ enum: SOURCES })
  @IsOptional() @IsIn(SOURCES) source?: string;

  @ApiPropertyOptional()
  @IsOptional() @IsString() @MaxLength(60) projectName?: string;
}

export class AssignLeadDto {
  @ApiProperty({ nullable: true, description: 'Membership id, or null to unassign' })
  @IsOptional()
  @IsUUID()
  ownerMembershipId?: string | null;
}

export class MoveStageDto {
  @ApiProperty({ description: 'Stage id or key, e.g. "viewing"' })
  @IsString()
  @MaxLength(64)
  stageId: string;
}

export class LoseLeadDto {
  @ApiProperty({ example: 'اشترى من شركة أخرى' })
  @IsString()
  @MinLength(2)
  @MaxLength(300)
  reason: string;
}

export class DuplicateQueryDto {
  @ApiPropertyOptional()
  @IsOptional() @IsString() @MaxLength(30) phone?: string;

  @ApiPropertyOptional()
  @IsOptional() @IsString() @MaxLength(200) name?: string;
}

export class CreateActivityDto {
  @ApiProperty({ enum: ['call', 'whatsapp', 'sms', 'email', 'meeting', 'viewing', 'note'] })
  @IsIn(['call', 'whatsapp', 'sms', 'email', 'meeting', 'viewing', 'note'], { message: 'type' })
  type: string;

  @ApiPropertyOptional()
  @IsOptional() @IsString() @MaxLength(200) subject?: string;

  @ApiPropertyOptional()
  @IsOptional() @IsString() @MaxLength(4000) body?: string;

  @ApiPropertyOptional({ enum: ['inbound', 'outbound', 'internal'] })
  @IsOptional() @IsIn(['inbound', 'outbound', 'internal']) direction?: string;

  @ApiPropertyOptional()
  @IsOptional() @IsString() @MaxLength(40) outcome?: string;

  @ApiPropertyOptional()
  @IsOptional() @Type(() => Number) @IsInt() @Min(0) durationSeconds?: number;

  @ApiPropertyOptional({ example: '2026-12-17T21:05:00+02:00' })
  @IsOptional() @IsISO8601() occurredAt?: string;

  @ApiPropertyOptional({ description: 'Creates a follow-up task in the same transaction' })
  @IsOptional() nextTask?: { type?: string; title?: string; dueAt?: string };
}
