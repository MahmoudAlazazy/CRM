import { Module } from '@nestjs/common';
import { AuditModule } from '../audit/audit.module';
import { BillingController, PlatformController } from './billing.controller';
import { BillingService } from './billing.service';

@Module({
  imports: [AuditModule],
  controllers: [BillingController, PlatformController],
  providers: [BillingService],
})
export class BillingModule {}
