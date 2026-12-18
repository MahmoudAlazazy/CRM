import { Body, Controller, Get, Headers, HttpCode, Ip, Post } from '@nestjs/common';
import { ApiBearerAuth, ApiOperation, ApiTags } from '@nestjs/swagger';
import { AuthService } from './auth.service';
import {
  AcceptInvitationDto,
  ForgotPasswordDto,
  LoginDto,
  RefreshDto,
  RegisterDto,
  ResendSignupDto,
  ResetPasswordDto,
  VerifySignupDto,
} from './dto/auth.dto';
import { Public } from '../../common/decorators/public.decorator';
import { AuthenticatedOnly } from '../../common/decorators/authenticated-only.decorator';
import { RateLimit } from '../../common/decorators/rate-limit.decorator';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import { AuthContext } from '../../common/types/auth-context';

@ApiTags('Auth')
@Controller('auth')
export class AuthController {
  constructor(private readonly auth: AuthService) {}

  @Public()
  @RateLimit({ limit: 10, windowSeconds: 60, perEmail: true })
  @Post('login')
  @HttpCode(200)
  @ApiOperation({ summary: 'دخول ببريد وكلمة مرور' })
  login(@Body() dto: LoginDto, @Ip() ip: string, @Headers('user-agent') userAgent?: string) {
    return this.auth.login(dto, ip, userAgent);
  }

  @Public()
  @RateLimit({ limit: 5, windowSeconds: 60 })
  @Post('register')
  @HttpCode(201)
  @ApiOperation({ summary: 'تسجيل شركة جديدة وحساب صاحبها (تجربة ٣٠ يوم)' })
  register(@Body() dto: RegisterDto) {
    return this.auth.register(dto);
  }

  @Public()
  @RateLimit({ limit: 5, windowSeconds: 300, perEmail: true })
  @Post('register/start')
  @HttpCode(201)
  @ApiOperation({ summary: 'بدء تسجيل: يبعت كود تأكيد على البريد قبل إنشاء أي حساب' })
  startSignup(@Body() dto: RegisterDto, @Ip() ip: string) {
    return this.auth.startSignup(dto, ip);
  }

  @Public()
  @RateLimit({ limit: 10, windowSeconds: 300 })
  @Post('register/verify')
  @HttpCode(200)
  @ApiOperation({ summary: 'تأكيد البريد بالكود وإنشاء الشركة والحساب' })
  verifySignup(@Body() dto: VerifySignupDto) {
    return this.auth.verifySignup(dto);
  }

  @Public()
  @RateLimit({ limit: 5, windowSeconds: 300 })
  @Post('register/resend')
  @HttpCode(200)
  @ApiOperation({ summary: 'إعادة إرسال كود تأكيد التسجيل' })
  resendSignup(@Body() dto: ResendSignupDto) {
    return this.auth.resendSignup(dto);
  }

  @Public()
  @RateLimit({ limit: 5, windowSeconds: 300, perEmail: true })
  @Post('forgot-password')
  @HttpCode(200)
  @ApiOperation({ summary: 'طلب كود إعادة تعيين كلمة السر على البريد' })
  forgotPassword(@Body() dto: ForgotPasswordDto, @Ip() ip: string) {
    return this.auth.requestPasswordReset(dto, ip);
  }

  @Public()
  @RateLimit({ limit: 10, windowSeconds: 300, perEmail: true })
  @Post('reset-password')
  @HttpCode(200)
  @ApiOperation({ summary: 'تعيين كلمة سر جديدة بكود البريد وإبطال الجلسات' })
  resetPassword(@Body() dto: ResetPasswordDto) {
    return this.auth.resetPassword(dto);
  }

  @Public()
  @RateLimit({ limit: 30, windowSeconds: 60 })
  @Post('refresh')
  @HttpCode(200)
  @ApiOperation({ summary: 'تدوير الرموز' })
  refresh(@Body() dto: RefreshDto, @Ip() ip: string, @Headers('user-agent') userAgent?: string) {
    return this.auth.refresh(dto.refreshToken, ip, userAgent);
  }

  @Public()
  @RateLimit({ limit: 10, windowSeconds: 60 })
  @Post('accept-invitation')
  @HttpCode(200)
  @ApiOperation({ summary: 'قبول دعوة والحصول على جلسة' })
  acceptInvitation(@Body() dto: AcceptInvitationDto, @Ip() ip: string, @Headers('user-agent') ua?: string) {
    return this.auth.acceptInvitation(dto, ip, ua);
  }

  @ApiBearerAuth()
  @AuthenticatedOnly()
  @Post('logout')
  @HttpCode(200)
  @ApiOperation({ summary: 'إبطال الجلسة الحالية' })
  logout(@CurrentUser() ctx: AuthContext) {
    return this.auth.logout(ctx);
  }

  @ApiBearerAuth()
  @AuthenticatedOnly()
  @Post('logout-all')
  @HttpCode(200)
  @ApiOperation({ summary: 'إبطال كل الأجهزة' })
  logoutAll(@CurrentUser() ctx: AuthContext) {
    return this.auth.logoutAll(ctx);
  }

  @ApiBearerAuth()
  @AuthenticatedOnly()
  @Get('sessions')
  @ApiOperation({ summary: 'قائمة الأجهزة' })
  sessions(@CurrentUser() ctx: AuthContext) {
    return this.auth.sessions(ctx);
  }
}

@ApiTags('Auth')
@ApiBearerAuth()
@Controller('me')
export class MeController {
  constructor(private readonly auth: AuthService) {}

  @AuthenticatedOnly()
  @Get()
  @ApiOperation({ summary: 'العضو والشركة والصلاحيات الفعلية' })
  me(@CurrentUser() ctx: AuthContext) {
    return this.auth.me(ctx);
  }
}
