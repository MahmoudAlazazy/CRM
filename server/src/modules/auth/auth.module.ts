import { Global, Module } from '@nestjs/common';
import { JwtModule } from '@nestjs/jwt';
import { env } from '../../config/env';
import { AuthController, MeController } from './auth.controller';
import { AuthService } from './auth.service';
import { PasswordService } from './password.service';
import { TokenService } from './token.service';
import { AuditModule } from '../audit/audit.module';
import { DemoDataModule } from '../demo-data/demo-data.module';

@Global()
@Module({
  imports: [
    JwtModule.register({ secret: env.jwtSecret, signOptions: { expiresIn: env.accessTokenTtlSeconds } }),
    AuditModule,
    DemoDataModule,
  ],
  controllers: [AuthController, MeController],
  providers: [AuthService, PasswordService, TokenService],
  exports: [AuthService, PasswordService, TokenService, JwtModule],
})
export class AuthModule {}
