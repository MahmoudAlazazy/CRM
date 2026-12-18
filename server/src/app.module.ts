import { Module, ValidationPipe } from '@nestjs/common';
import { APP_FILTER, APP_GUARD, APP_INTERCEPTOR, APP_PIPE } from '@nestjs/core';
import { SubscriptionGuard } from './common/guards/subscription.guard';
import { PrismaModule } from './prisma/prisma.module';
import { MailModule } from './common/mail/mail.module';
import { AuthModule } from './modules/auth/auth.module';
import { AuditModule } from './modules/audit/audit.module';
import { OrganizationModule } from './modules/organization/organization.module';
import { MembershipsModule } from './modules/memberships/memberships.module';
import { RolesModule } from './modules/roles/roles.module';
import { LeadsModule } from './modules/leads/leads.module';
import { PipelinesModule } from './modules/pipelines/pipelines.module';
import { TasksModule } from './modules/tasks/tasks.module';
import { BranchesModule } from './modules/branches/branches.module';
import { ConversationsModule } from './modules/conversations/conversations.module';
import { WorkflowsModule } from './modules/workflows/workflows.module';
import { SchedulerModule } from './modules/scheduler/scheduler.module';
import { PlatformSettingsModule } from './modules/platform-settings/platform-settings.module';
import { PaymentsModule } from './modules/payments/payments.module';
import { KnowledgeModule } from './modules/knowledge/knowledge.module';
import { AppointmentsModule } from './modules/appointments/appointments.module';
import { ProjectsModule } from './modules/projects/projects.module';
import { SettingsExtrasModule } from './modules/settings_extras/settings-extras.module';
import { FilesModule } from './modules/files/files.module';
import { NotesModule } from './modules/notes/notes.module';
import { HealthModule } from './modules/health/health.module';
import { DashboardModule } from './modules/dashboard/dashboard.module';
import { DealsModule } from './modules/deals/deals.module';
import { TeamsModule } from './modules/teams/teams.module';
import { DemoDataModule } from './modules/demo-data/demo-data.module';
import { GoalsModule } from './modules/goals/goals.module';
import { BillingModule } from './modules/billing/billing.module';
import { JwtAuthGuard } from './common/guards/jwt-auth.guard';
import { PermissionsGuard } from './common/guards/permissions.guard';
import { RateLimitGuard } from './common/guards/rate-limit.guard';
import { AllExceptionsFilter } from './common/filters/all-exceptions.filter';
import { ResponseInterceptor } from './common/http/response.interceptor';

@Module({
  imports: [
    PrismaModule,
    MailModule,
    AuthModule,
    AuditModule,
    OrganizationModule,
    MembershipsModule,
    RolesModule,
    LeadsModule,
    PipelinesModule,
    TasksModule,
    NotesModule,
    BranchesModule,
    ConversationsModule,
    WorkflowsModule,
    SchedulerModule,
    PlatformSettingsModule,
    PaymentsModule,
    KnowledgeModule,
    AppointmentsModule,
    ProjectsModule,
    SettingsExtrasModule,
    FilesModule,
    HealthModule,
    BillingModule,
    DealsModule,
    TeamsModule,
    DashboardModule,
    DemoDataModule,
    GoalsModule,
  ],
  providers: [
    {
      provide: APP_PIPE,
      useValue: new ValidationPipe({
        whitelist: true,
        forbidNonWhitelisted: true,
        transform: true,
        transformOptions: { enableImplicitConversion: false },
        validationError: { target: false, value: false },
      }),
    },
    { provide: APP_GUARD, useClass: RateLimitGuard },
    { provide: APP_GUARD, useClass: JwtAuthGuard },
    { provide: APP_GUARD, useClass: PermissionsGuard },
    { provide: APP_GUARD, useClass: SubscriptionGuard },
    { provide: APP_INTERCEPTOR, useClass: ResponseInterceptor },
    { provide: APP_FILTER, useClass: AllExceptionsFilter },
  ],
})
export class AppModule {}
