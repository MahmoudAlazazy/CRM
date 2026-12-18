/**
 * Starter data for one company, run on the server by hand — never from the app
 * and never automatically at signup.
 *
 *   npm run demo:seed -- malazazy101@gmail.com
 *
 * Every row it writes carries is_seed = true, so it can be removed exactly.
 * The opposite command is `npm run demo:wipe -- <email>`.
 */
import { NestFactory } from '@nestjs/core';
import { AppModule } from '../app.module';
import { PrismaService } from '../prisma/prisma.service';
import { TenantService } from '../common/tenant/tenant.service';
import { DemoDataService } from '../modules/demo-data/demo-data.service';

async function main(): Promise<void> {
  const email = (process.argv[2] ?? '').trim().toLowerCase();
  if (!email) {
    console.error('Usage: npm run demo:seed -- <owner email>');
    process.exit(1);
  }

  const app = await NestFactory.createApplicationContext(AppModule, { logger: ['error', 'warn'] });
  try {
    const prisma = app.get(PrismaService);
    const tenantService = app.get(TenantService);
    const demoData = app.get(DemoDataService);

    const user = await prisma.user.findUnique({ where: { email }, select: { id: true } });
    if (!user) throw new Error(`No user with email ${email}`);
    const membership = await tenantService.runAsPlatform((tx) =>
      tx.membership.findFirst({
        where: { userId: user.id, status: 'active' },
        orderBy: { createdAt: 'asc' },
        select: { id: true, tenantId: true, tenant: { select: { name: true } } },
      }),
    );
    if (!membership) throw new Error(`No active membership for ${email}`);

    const existing = await prisma.lead.count({
      where: { tenantId: membership.tenantId, isSeed: true },
    });
    if (existing > 0) {
      // Leads are already there; the projects and units may still be missing.
      const units = await tenantService.run(membership.tenantId, (tx) =>
        demoData.seedUnits(tx, { tenantId: membership.tenantId, membershipId: membership.id }),
      );
      console.log(
        units > 0
          ? `Leads were already seeded; added ${units} units to «${membership.tenant.name}».`
          : `Already seeded: ${existing} starter leads in «${membership.tenant.name}». Nothing changed.`,
      );
      return;
    }

    await tenantService.run(membership.tenantId, (tx) =>
      demoData.seed(tx, { tenantId: membership.tenantId, membershipId: membership.id }),
    );
    console.log(`Seeded «${membership.tenant.name}» (tenant ${membership.tenantId}).`);
  } finally {
    await app.close();
  }
}

void main().catch((error) => {
  console.error(error instanceof Error ? error.message : error);
  process.exit(1);
});
