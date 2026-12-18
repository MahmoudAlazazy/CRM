import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Transform } from 'class-transformer';
import { IsEmail, IsOptional, IsString, IsUUID, Matches, MaxLength, MinLength } from 'class-validator';

export class LoginDto {
  @ApiProperty({ example: 'owner@sakna.dev' })
  @Transform(({ value }) => (typeof value === 'string' ? value.trim() : value))
  @IsEmail({}, { message: 'email' })
  @MaxLength(254)
  email: string;

  @ApiProperty({ example: 'Sakna1234!', minLength: 8 })
  @IsString()
  @MinLength(8, { message: 'password' })
  @MaxLength(128)
  password: string;

  @ApiPropertyOptional({ description: 'Required only when the account belongs to more than one company' })
  @IsOptional()
  @IsUUID()
  tenantId?: string;
}

export class RefreshDto {
  @ApiProperty()
  @IsString()
  @MinLength(20)
  @MaxLength(200)
  refreshToken: string;
}

export class AcceptInvitationDto {
  @ApiProperty()
  @IsString()
  @MinLength(20)
  @MaxLength(200)
  token: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  @MinLength(2)
  @MaxLength(120)
  fullName?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  @MinLength(8)
  @MaxLength(128)
  @Matches(/[A-Za-z]/, { message: 'password' })
  @Matches(/[0-9]/, { message: 'password' })
  password?: string;
}

export class SwitchTenantDto {
  @ApiProperty()
  @IsUUID()
  tenantId: string;
}
