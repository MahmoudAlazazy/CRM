const { PrismaClient } = require('@prisma/client');
const p = new PrismaClient();
const T = '01a2870c-3f63-7f97-bc37-08dedf78be64';
(async () => {
  await p.$transaction(async (tx) => {
    await tx.$executeRaw`SELECT set_config('app.tenant_id', ${T}, true)`;
    const cur = await tx.$queryRaw`SELECT current_setting('app.tenant_id', true) AS t`;
    console.log('param setting:', JSON.stringify(cur));
  });
  await p.$transaction(async (tx) => {
    await tx.$executeRawUnsafe(`SELECT set_config('app.tenant_id', '${T}', true)`);
    const cur = await tx.$queryRaw`SELECT current_setting('app.tenant_id', true) AS t`;
    console.log('unsafe setting:', JSON.stringify(cur));
  });
  await p.$disconnect();
})().catch(async (e) => { console.error('ERR', e.message); await p.$disconnect(); });
