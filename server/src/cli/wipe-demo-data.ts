/**
 * Removes the starter rows a company got from `demo:seed`, and nothing else.
 *
 *   npm run demo:wipe -- malazazy101@gmail.com
 */
import { NestFactory } from '@nestjs/core';
import { AppModule } from '../app.module';
import { PrismaService } from '../prisma/prisma.service';
import { TenantService } from '../common/tenant/tenant.service';

async function main(): Promise<void> {
  const email = (process.argv[2] ?? '').trim().toLowerCase();
  if (!email) {
    console.error('Usage: npm run demo:wipe -- <owner email>');
    process.exit(1);
  }

  const app = await NestFactory.createApplicationContext(AppModule, { logger: ['error', 'warn'] });
  try {
    const prisma = app.get(PrismaService);
    const tenantService = app.get(TenantService);
    const user = await prisma.user.findUnique({ where: { email }, select: { id: true } });
    if (!user) throw new Error(`No user with email ${email}`);
    const membership = await tenantService.runAsPlatform((tx) =>
      tx.membership.findFirst({
        where: { userId: user.id, status: 'active' },
        orderBy: { createdAt: 'asc' },
        select: { tenantId: true },
      }),
    );
    if (!membership) throw new Error(`No active membership for ${email}`);

    const removed = await tenantService.run(membership.tenantId, async (tx) => {
      const tenantId = membership.tenantId;
      const activities = await tx.activity.deleteMany({ where: { tenantId, isSeed: true } });
      const tasks = await tx.task.deleteMany({ where: { tenantId, isSeed: true } });
      const appointments = await tx.appointment.deleteMany({ where: { tenantId, isSeed: true } });
      const deals = await tx.deal.deleteMany({ where: { tenantId, isSeed: true } });
      const leads = await tx.lead.deleteMany({ where: { tenantId, isSeed: true } });
      return {
        activities: activities.count,
        tasks: tasks.count,
        appointments: appointments.count,
        deals: deals.count,
        leads: leads.count,
      };
    });
    console.log(`Removed starter data from tenant ${membership.tenantId}:`, removed);
  } finally {
    await app.close();
  }
}

void main().catch((error) => {
  console.error(error instanceof Error ? error.message : error);
  process.exit(1);
});
