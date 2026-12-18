const { PrismaClient } = require('@prisma/client');
const p = new PrismaClient();
const T = '01a2870c-3f63-7f97-bc37-08dedf78be64';
const M = '01a2870c-55ea-78ea-8cbb-129b869140d7';
(async () => {
  const out = await p.$transaction(async (tx) => {
    await tx.$executeRaw`SELECT set_config('app.tenant_id', ${T}, true)`;
    return tx.membership.findFirstOrThrow({ where: { id: M, status: 'active' }, include: { role: true, tenant: true } });
  });
  console.log('ok', out.id, out.role.key, out.tenant.name);
  await p.$disconnect();
})().catch(async (e) => { console.error('ERR', e.message.slice(0,400)); await p.$disconnect(); });
