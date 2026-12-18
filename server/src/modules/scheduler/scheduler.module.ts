import { Module } from '@nestjs/common';
import { WorkflowsModule } from '../workflows/workflows.module';
import { SchedulerService } from './scheduler.service';

@Module({
  imports: [WorkflowsModule],
  providers: [SchedulerService],
})
export class SchedulerModule {}
