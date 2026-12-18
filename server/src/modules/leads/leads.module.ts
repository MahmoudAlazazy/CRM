import { Module } from '@nestjs/common';
import { LeadsController } from './leads.controller';
import { LeadsService } from './leads.service';
import { ActivitiesService } from '../activities/activities.service';

@Module({
  controllers: [LeadsController],
  providers: [LeadsService, ActivitiesService],
  exports: [LeadsService],
})
export class LeadsModule {}
