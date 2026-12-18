import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { Transform, Type } from 'class-transformer';
import {
  IsArray,
  IsEmail,
  IsIn,
  IsNumber,
  IsOptional,
  IsString,
  IsUUID,
  Matches,
  MaxLength,
  Min,
  MinLength,
  ValidateNested,
} from 'class-validator';

export class LoginDto {
  @ApiProperty({ example: 'owner@sakna.dev' })
  @Transform(({ value }) => (typeof value === 'string' ? value.trim() : value))
  @IsEmail({}, { message: 'email' })
  @MaxLength(254)
  email: string;

  // A wrong password must reach the credential check and come back as 401 with
  // "wrong email or password", not as a validation error about its length.
  @ApiProperty({ example: 'Sakna1234!' })
  @IsString()
  @MinLength(1, { message: 'password' })
  @MaxLength(128)
  password: string;

  @ApiPropertyOptional({ description: 'Required only when the account belongs to more than one company' })
  @IsOptional()
  @IsUUID()
  tenantId?: string;
}

export class SignupTeamMemberDto {
  @ApiPropertyOptional({ example: 'سارة أحمد' })
  @IsOptional()
  @Transform(({ value }) => (typeof value === 'string' ? value.trim() : value))
  @IsString()
  @MaxLength(120)
  name?: string;

  @ApiProperty({ example: 'sara@company.com' })
  @Transform(({ value }) => (typeof value === 'string' ? value.trim().toLowerCase() : value))
  @IsEmail({}, { message: 'team.email' })
  @MaxLength(254)
  email: string;

  @ApiPropertyOptional({ example: 'manager', enum: ['manager', 'advisor', 'assistant'] })
  @IsOptional()
  @IsIn(['manager', 'advisor', 'assistant'])
  role?: string;

  @ApiPropertyOptional({ example: 'فريق المبيعات' })
  @IsOptional()
  @IsString()
  @MaxLength(80)
  teamName?: string;
}

export class RegisterDto {
  @ApiProperty({ example: 'محمود العزازي' })
  @Transform(({ value }) => (typeof value === 'string' ? value.trim() : value))
  @IsString()
  @MinLength(2, { message: 'ownerName' })
  @MaxLength(120)
  ownerName: string;

  @ApiProperty({ example: 'owner@company.com' })
  @Transform(({ value }) => (typeof value === 'string' ? value.trim().toLowerCase() : value))
  @IsEmail({}, { message: 'email' })
  @MaxLength(254)
  email: string;

  @ApiPropertyOptional({ example: '+201012345678' })
  @IsOptional()
  @Matches(/^\+?[0-9]{8,15}$/, { message: 'phone' })
  phone?: string;

  @ApiProperty({ example: 'Sakna1234!', minLength: 8 })
  @IsString()
  @MinLength(8, { message: 'password' })
  @MaxLength(128)
  @Matches(/[A-Za-z]/, { message: 'password' })
  @Matches(/[0-9]/, { message: 'password' })
  password: string;

  @ApiProperty({ example: 'شركة النخبة للتطوير العقاري' })
  @Transform(({ value }) => (typeof value === 'string' ? value.trim() : value))
  @IsString()
  @MinLength(2, { message: 'companyName' })
  @MaxLength(120)
  companyName: string;

  @ApiPropertyOptional({ example: 'القاهرة' })
  @IsOptional()
  @IsString()
  @MaxLength(80)
  city?: string;

  @ApiPropertyOptional({ example: 'Africa/Cairo' })
  @IsOptional()
  @IsString()
  @MaxLength(64)
  timezone?: string;

  @ApiPropertyOptional({ example: 'growth', description: 'الباقة المختارة؛ الافتراضي تجربة' })
  @IsOptional()
  @IsString()
  @MaxLength(32)
  planCode?: string;

  @ApiPropertyOptional({ example: 'monthly', enum: ['monthly', 'yearly'] })
  @IsOptional()
  @Matches(/^(monthly|yearly)$/, { message: 'billingCycle' })
  billingCycle?: string;

  @ApiPropertyOptional({ example: 5000000, description: 'هدف المبيعات للشهر' })
  @IsOptional()
  @Type(() => Number)
  @IsNumber({ maxDecimalPlaces: 2 })
  @Min(0)
  goalAmount?: number;

  @ApiPropertyOptional({ type: [SignupTeamMemberDto], description: 'فريق الشركة من خطوة الفريق' })
  @IsOptional()
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => SignupTeamMemberDto)
  team?: SignupTeamMemberDto[];
}

export class ForgotPasswordDto {
  @ApiProperty({ example: 'owner@sakna.dev' })
  @Transform(({ value }) => (typeof value === 'string' ? value.trim().toLowerCase() : value))
  @IsEmail({}, { message: 'email' })
  @MaxLength(254)
  email: string;
}

export class ResetPasswordDto {
  @ApiProperty({ example: 'owner@sakna.dev' })
  @Transform(({ value }) => (typeof value === 'string' ? value.trim().toLowerCase() : value))
  @IsEmail({}, { message: 'email' })
  @MaxLength(254)
  email: string;

  @ApiProperty({ example: '482915', minLength: 6, maxLength: 6 })
  @Transform(({ value }) => (typeof value === 'string' ? value.replace(/\s/g, '') : value))
  @Matches(/^[0-9]{6}$/, { message: 'code' })
  code: string;

  @ApiProperty({ example: 'NewSakna1234!', minLength: 8 })
  @IsString()
  @MinLength(8, { message: 'password' })
  @MaxLength(128)
  @Matches(/[A-Za-z]/, { message: 'password' })
  @Matches(/[0-9]/, { message: 'password' })
  newPassword: string;
}

export class StartSignupDto extends RegisterDto {}

export class VerifySignupDto {
  @ApiProperty()
  @IsUUID()
  verificationId: string;

  @ApiProperty({ example: '482915', minLength: 6, maxLength: 6 })
  @Transform(({ value }) => (typeof value === 'string' ? value.replace(/\s/g, '') : value))
  @Matches(/^[0-9]{6}$/, { message: 'code' })
  code: string;
}

export class ResendSignupDto {
  @ApiProperty()
  @IsUUID()
  verificationId: string;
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
