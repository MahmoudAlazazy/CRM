import { Module } from '@nestjs/common';
import { ProjectsController, UnitsController } from './projects.controller';
import { ProjectsService } from './projects.service';

@Module({
  controllers: [ProjectsController, UnitsController],
  providers: [ProjectsService],
})
export class ProjectsModule {}
