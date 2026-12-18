import { Module } from '@nestjs/common';
import { LeadsController } from './leads.controller';
import { LeadsService } from './leads.service';
import { ActivitiesService } from '../activities/activities.service';
import { WorkflowsModule } from '../workflows/workflows.module';

@Module({
  imports: [WorkflowsModule],
  controllers: [LeadsController],
  providers: [LeadsService, ActivitiesService],
  exports: [LeadsService],
})
export class LeadsModule {}
