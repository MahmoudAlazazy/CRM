import { Module } from '@nestjs/common';
import { PaymobService } from './paymob.service';
import { PaymentsController } from './payments.controller';
import { PaymentsService } from './payments.service';

@Module({
  controllers: [PaymentsController],
  providers: [PaymentsService, PaymobService],
  exports: [PaymobService],
})
export class PaymentsModule {}
