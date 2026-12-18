import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';
import { IsIn, IsNumber, IsOptional, IsString, MaxLength, Min } from 'class-validator';

export class CurrentGoalQueryDto {
  @ApiPropertyOptional({ enum: ['month', 'quarter', 'year'], description: 'الفترة الافتراضية شهر' })
  @IsOptional()
  @IsIn(['month', 'quarter', 'year'])
  period?: string;
}

export class SetGoalDto {
  @ApiProperty({ example: 5000000 })
  @Type(() => Number)
  @IsNumber({ maxDecimalPlaces: 2 })
  @Min(0)
  amount: number;

  @ApiPropertyOptional({ enum: ['month', 'quarter', 'year'] })
  @IsOptional()
  @IsIn(['month', 'quarter', 'year'])
  period?: string;

  @ApiPropertyOptional({ example: 'EGP' })
  @IsOptional()
  @IsString()
  @MaxLength(3)
  currency?: string;
}
