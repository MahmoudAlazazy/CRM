import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Transform } from 'class-transformer';
import { IsOptional, IsString, IsUUID, MaxLength, MinLength } from 'class-validator';

export class CreateTeamDto {
  @ApiProperty({ example: 'فريق المبيعات' })
  @Transform(({ value }) => (typeof value === 'string' ? value.trim() : value))
  @IsString()
  @MinLength(2, { message: 'name' })
  @MaxLength(80)
  name: string;

  @ApiPropertyOptional({ description: 'Membership id of the team manager' })
  @IsOptional()
  @IsUUID()
  managerMembershipId?: string;
}

export class UpdateTeamDto {
  @ApiPropertyOptional()
  @IsOptional()
  @Transform(({ value }) => (typeof value === 'string' ? value.trim() : value))
  @IsString()
  @MinLength(2, { message: 'name' })
  @MaxLength(80)
  name?: string;

  @ApiPropertyOptional({ nullable: true })
  @IsOptional()
  @IsUUID()
  managerMembershipId?: string | null;
}

export class AddTeamMemberDto {
  @ApiProperty()
  @IsUUID()
  membershipId: string;
}
