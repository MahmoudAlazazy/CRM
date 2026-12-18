import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import {
  ArrayMaxSize,
  IsArray,
  IsBoolean,
  IsIn,
  IsInt,
  IsNumber,
  IsOptional,
  IsString,
  IsUUID,
  Matches,
  Max,
  MaxLength,
  Min,
  MinLength,
  ValidateNested,
} from 'class-validator';

export const LIMIT_KEYS = ['users', 'leads', 'messages', 'projects', 'storage_gb'];

export class PlanLimitDto {
  @ApiProperty({ enum: LIMIT_KEYS })
  @IsIn(LIMIT_KEYS, { message: 'key' })
  key: string;

  @ApiPropertyOptional({ description: 'null means unlimited' })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  limitValue?: number | null;

  @ApiPropertyOptional({ enum: ['total', 'monthly'], default: 'total' })
  @IsOptional()
  @IsIn(['total', 'monthly'], { message: 'period' })
  period?: string;
}

export class CreatePlanDto {
  @ApiProperty({ example: 'growth' })
  @IsString()
  @Matches(/^[a-z0-9_-]{2,32}$/, { message: 'code' })
  code: string;

  @ApiProperty({ example: 'نمو' })
  @IsString()
  @MinLength(2, { message: 'name' })
  @MaxLength(60)
  name: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  @MaxLength(160)
  tagline?: string;

  @ApiProperty({ example: 5000 })
  @Type(() => Number)
  @IsNumber({ maxDecimalPlaces: 2 })
  @Min(0)
  priceMonthly: number;

  @ApiPropertyOptional({ description: 'Defaults to ten months of the monthly price' })
  @IsOptional()
  @Type(() => Number)
  @IsNumber({ maxDecimalPlaces: 2 })
  @Min(0)
  priceYearly?: number;

  @ApiPropertyOptional({ default: 'EGP' })
  @IsOptional()
  @Matches(/^[A-Z]{3}$/, { message: 'currency' })
  currency?: string;

  @ApiPropertyOptional({ default: 0 })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  @Max(365)
  trialDays?: number;

  @ApiPropertyOptional({ type: [String] })
  @IsOptional()
  @IsArray()
  @ArrayMaxSize(20)
  @IsString({ each: true })
  @MaxLength(80, { each: true })
  features?: string[];

  @ApiPropertyOptional({ type: [PlanLimitDto] })
  @IsOptional()
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => PlanLimitDto)
  limits?: PlanLimitDto[];

  @ApiPropertyOptional({ default: true })
  @IsOptional()
  @IsBoolean()
  isActive?: boolean;

  @ApiPropertyOptional({ default: true })
  @IsOptional()
  @IsBoolean()
  isPublic?: boolean;

  @ApiPropertyOptional({ default: 0 })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  position?: number;
}

export class UpdatePlanDto {
  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  @MinLength(2, { message: 'name' })
  @MaxLength(60)
  name?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  @MaxLength(160)
  tagline?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @Type(() => Number)
  @IsNumber({ maxDecimalPlaces: 2 })
  @Min(0)
  priceMonthly?: number;

  @ApiPropertyOptional()
  @IsOptional()
  @Type(() => Number)
  @IsNumber({ maxDecimalPlaces: 2 })
  @Min(0)
  priceYearly?: number;

  @ApiPropertyOptional()
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  @Max(365)
  trialDays?: number;

  @ApiPropertyOptional({ type: [String] })
  @IsOptional()
  @IsArray()
  @ArrayMaxSize(20)
  @IsString({ each: true })
  @MaxLength(80, { each: true })
  features?: string[];

  @ApiPropertyOptional({ type: [PlanLimitDto] })
  @IsOptional()
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => PlanLimitDto)
  limits?: PlanLimitDto[];

  @ApiPropertyOptional()
  @IsOptional()
  @IsBoolean()
  isActive?: boolean;

  @ApiPropertyOptional()
  @IsOptional()
  @IsBoolean()
  isPublic?: boolean;

  @ApiPropertyOptional()
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  position?: number;
}

export class AssignSubscriptionDto {
  @ApiPropertyOptional()
  @IsOptional()
  @IsUUID()
  planId?: string;

  @ApiPropertyOptional({ description: 'Plan code, e.g. "growth"' })
  @IsOptional()
  @IsString()
  @MaxLength(32)
  planCode?: string;

  @ApiPropertyOptional({ enum: ['trial', 'active', 'past_due', 'canceled'] })
  @IsOptional()
  @IsIn(['trial', 'active', 'past_due', 'canceled'], { message: 'status' })
  status?: string;

  @ApiPropertyOptional({ description: 'A discount just for this company, in percent' })
  @IsOptional()
  @Type(() => Number)
  @IsNumber({ maxDecimalPlaces: 2 })
  @Min(0)
  @Max(100)
  discountPercent?: number;

  @ApiPropertyOptional({ description: 'A fixed price just for this company' })
  @IsOptional()
  @Type(() => Number)
  @IsNumber({ maxDecimalPlaces: 2 })
  @Min(0)
  priceOverride?: number;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  @MaxLength(500)
  note?: string;

  @ApiPropertyOptional({ description: 'ISO date the current period ends' })
  @IsOptional()
  @IsString()
  @MaxLength(40)
  currentPeriodEnd?: string;

  @ApiPropertyOptional({ description: 'ISO date the trial ends' })
  @IsOptional()
  @IsString()
  @MaxLength(40)
  trialEndsAt?: string;
}

export class RequestPlanDto {
  @ApiPropertyOptional({ enum: ['monthly', 'yearly'], description: 'Billing cycle the company picked' })
  @IsOptional()
  @IsIn(['monthly', 'yearly'])
  billingCycle?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsUUID()
  planId?: string;

  @ApiPropertyOptional({ description: 'Plan code, e.g. "growth"' })
  @IsOptional()
  @IsString()
  @MaxLength(32)
  planCode?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  @MaxLength(500)
  note?: string;
}

export class DecideRequestDto {
  @ApiProperty()
  @IsBoolean()
  approve: boolean;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  @MaxLength(500)
  note?: string;
}

export class ExtendTrialDto {
  @IsInt() @Min(1) @Max(90) days: number;
}

export class TenantStatusDto {
  @IsIn(['active', 'trial', 'suspended', 'canceled']) status: string;
  @IsOptional() @IsString() @MaxLength(200) reason?: string;
}
