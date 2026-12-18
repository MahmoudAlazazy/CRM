/**
 * Development seed.
 *
 * Creates the permission catalog, three tenants (a demo company, a second company used
 * to prove tenant isolation, and the platform owner's own company), each with the five
 * system roles from docs/PERMISSIONS_MATRIX.md, a sales board, and demo leads, contacts,
 * companies, activities, tasks and notes.
 *
 * It connects with DIRECT_URL (the table owner) because RLS is enabled: the application
 * role is deliberately not allowed to write across tenants.
 */
import 'dotenv/config';
import { PrismaClient } from '@prisma/client';
import { Algorithm, hash } from '@node-rs/argon2';
import { PERMISSIONS, SYSTEM_ROLES } from '../src/modules/auth/permissions';

const prisma = new PrismaClient({
  datasourceUrl: process.env.DIRECT_URL ?? process.env.DATABASE_URL,
});

// Never a fixed password: a seed that runs anywhere real must be told the
// password, and a local seed generates one and prints it once.
const PASSWORD =
  process.env.SEED_PASSWORD ??
  (process.env.NODE_ENV === 'production'
    ? (() => {
        throw new Error('SEED_PASSWORD is required when seeding production.');
      })()
    : `dev-${Math.random().toString(36).slice(2, 12)}-${Math.random().toString(36).slice(2, 12)}`);
const argonOptions = {
  algorithm: Algorithm.Argon2id,
  memoryCost: Number(process.env.ARGON2_MEMORY_COST ?? 19456),
  timeCost: Number(process.env.ARGON2_TIME_COST ?? 2),
  parallelism: 1,
};

const STAGES = [
  { key: 'new', name: 'جديد', position: 0, category: 'open', probability: 10 },
  { key: 'contacted', name: 'تم التواصل', position: 1, category: 'open', probability: 30 },
  { key: 'viewing', name: 'معاينة', position: 2, category: 'open', probability: 50 },
  { key: 'negotiation', name: 'تفاوض', position: 3, category: 'open', probability: 75 },
  { key: 'won', name: 'تم البيع', position: 4, category: 'won', probability: 100 },
  { key: 'lost', name: 'خسارة', position: 5, category: 'lost', probability: 0 },
];


/**
 * Billing catalogue (user decision, 2026-12-18): prices and limits are rows.
 * The yearly price is ten months, so a yearly subscription gets two months free.
 */
const PLANS = [
  {
    code: 'trial',
    name: 'تجربة',
    tagline: '٣٠ يوم تجرب كل حاجة',
    priceMonthly: 0,
    trialDays: 30,
    position: 0,
    features: ['٣ مستخدمين', '٥٠٠ عميل', 'كل شاشات البيع'],
    limits: [
      { key: 'users', limitValue: 3, period: 'total' },
      { key: 'leads', limitValue: 500, period: 'total' },
      { key: 'messages', limitValue: 500, period: 'monthly' },
    ],
  },
  {
    code: 'basic',
    name: 'أساسي',
    tagline: 'لفريق بيع صغير',
    priceMonthly: 2500,
    trialDays: 14,
    position: 1,
    features: ['٥ مستخدمين', '٢٠٠٠ عميل', '٥٠٠٠ رسالة شهرياً'],
    limits: [
      { key: 'users', limitValue: 5, period: 'total' },
      { key: 'leads', limitValue: 2000, period: 'total' },
      { key: 'messages', limitValue: 5000, period: 'monthly' },
    ],
  },
  {
    code: 'growth',
    name: 'نمو',
    tagline: 'فريق بيسخن والأتمتة شغالة',
    priceMonthly: 5000,
    trialDays: 14,
    position: 2,
    features: ['١٥ مستخدم', '١٠٠٠٠ عميل', '٢٠٠٠٠ رسالة شهرياً', 'أتمتة وبث'],
    limits: [
      { key: 'users', limitValue: 15, period: 'total' },
      { key: 'leads', limitValue: 10000, period: 'total' },
      { key: 'messages', limitValue: 20000, period: 'monthly' },
    ],
  },
  {
    code: 'pro',
    name: 'احترافي',
    tagline: 'من غير أي حدود',
    priceMonthly: 9000,
    trialDays: 14,
    position: 3,
    features: ['مستخدمين بلا حد', 'عملاء بلا حد', 'ذكاء اصطناعي', 'تكاملات', 'دعم أولوية'],
    limits: [
      { key: 'users', limitValue: null, period: 'total' },
      { key: 'leads', limitValue: null, period: 'total' },
      { key: 'messages', limitValue: null, period: 'monthly' },
    ],
  },
];

async function seedBilling(tenantIds: Record<string, string>) {
  const planIds: Record<string, string> = {};

  // A re-seed starts from a clean slate of requests, so a pending one from an
  // earlier run cannot block the next.
  await prisma.subscriptionRequest.deleteMany({
    where: { tenantId: { in: Object.values(tenantIds) } },
  });

  for (const plan of PLANS) {
    const row = await prisma.plan.upsert({
      where: { code: plan.code },
      update: {
        name: plan.name,
        tagline: plan.tagline,
        priceMonthly: plan.priceMonthly,
        priceYearly: plan.priceMonthly * 10,
        trialDays: plan.trialDays,
        features: plan.features,
        position: plan.position,
        isActive: true,
        isPublic: true,
      },
      create: {
        code: plan.code,
        name: plan.name,
        tagline: plan.tagline,
        priceMonthly: plan.priceMonthly,
        priceYearly: plan.priceMonthly * 10,
        trialDays: plan.trialDays,
        features: plan.features,
        position: plan.position,
      },
    });
    planIds[plan.code] = row.id;

    for (const limit of plan.limits) {
      await prisma.planLimit.upsert({
        where: { planId_key: { planId: row.id, key: limit.key } },
        update: { limitValue: limit.limitValue, period: limit.period },
        create: { planId: row.id, key: limit.key, limitValue: limit.limitValue, period: limit.period },
      });
    }
  }

  const day = 86400_000;
  const now = Date.now();
  const subscriptions = [
    { tenantId: tenantIds['sakna-demo'], planCode: 'trial', status: 'trial', trialEndsAt: new Date(now + 30 * day), currentPeriodEnd: null, note: 'تجربة ٣٠ يوم' },
    { tenantId: tenantIds['nile-estates'], planCode: 'basic', status: 'active', trialEndsAt: null, currentPeriodEnd: new Date(now + 30 * day), note: null },
    { tenantId: tenantIds['sakna-platform'], planCode: 'pro', status: 'active', trialEndsAt: null, currentPeriodEnd: new Date(now + 365 * day), note: 'حساب المنصة' },
  ];

  for (const seed of subscriptions) {
    const existing = await prisma.subscription.findFirst({
      where: { tenantId: seed.tenantId, status: { in: ['trial', 'active', 'past_due'] } },
    });
    const data = {
      planId: planIds[seed.planCode],
      status: seed.status,
      trialEndsAt: seed.trialEndsAt,
      currentPeriodEnd: seed.currentPeriodEnd,
      note: seed.note,
    };
    if (existing) {
      await prisma.subscription.update({ where: { id: existing.id }, data });
    } else {
      await prisma.subscription.create({ data: { tenantId: seed.tenantId, ...data } });
    }
    await prisma.tenant.update({
      where: { id: seed.tenantId },
      data: {
        planCode: seed.planCode,
        status: seed.status === 'trial' ? 'trial' : 'active',
        trialEndsAt: seed.trialEndsAt,
      },
    });
  }

  return { planCount: await prisma.plan.count(), limitCount: await prisma.planLimit.count() };
}

async function main() {
  const passwordHash = await hash(PASSWORD, argonOptions);

  for (const permission of PERMISSIONS) {
    await prisma.permission.upsert({
      where: { key: permission.key },
      update: { module: permission.module, description: permission.description, isDangerous: permission.isDangerous ?? false },
      create: {
        key: permission.key,
        module: permission.module,
        description: permission.description,
        isDangerous: permission.isDangerous ?? false,
      },
    });
  }
  const permissions = await prisma.permission.findMany();
  const permissionByKey = new Map(permissions.map((permission) => [permission.key, permission.id]));

  const tenants = [
    { slug: 'sakna-demo', name: 'سكنا للعقارات', industry: 'real_estate' },
    { slug: 'nile-estates', name: 'النيل للعقارات', industry: 'real_estate' },
    { slug: 'sakna-platform', name: 'منصة سكنا', industry: 'software' },
  ];

  const tenantIds: Record<string, string> = {};
  const roleIds: Record<string, Record<string, string>> = {};

  for (const tenantSeed of tenants) {
    const tenant = await prisma.tenant.upsert({
      where: { slug: tenantSeed.slug },
      update: {},
      create: {
        slug: tenantSeed.slug,
        name: tenantSeed.name,
        industryCode: tenantSeed.industry,
        status: 'active',
        defaultCurrency: 'EGP',
        timezone: 'Africa/Cairo',
      },
    });
    tenantIds[tenantSeed.slug] = tenant.id;
    roleIds[tenantSeed.slug] = {};

    for (const roleSeed of SYSTEM_ROLES) {
      const role = await prisma.role.upsert({
        where: { tenantId_key: { tenantId: tenant.id, key: roleSeed.key } },
        update: { name: roleSeed.name, description: roleSeed.description },
        create: {
          tenantId: tenant.id,
          key: roleSeed.key,
          name: roleSeed.name,
          description: roleSeed.description,
          isSystem: true,
          isAssignable: roleSeed.key !== 'system_owner',
        },
      });
      roleIds[tenantSeed.slug][roleSeed.key] = role.id;

      for (const key of roleSeed.permissions) {
        const permissionId = permissionByKey.get(key);
        if (!permissionId) continue;
        await prisma.rolePermission.upsert({
          where: { tenantId_roleId_permissionId: { tenantId: tenant.id, roleId: role.id, permissionId } },
          update: {},
          create: { tenantId: tenant.id, roleId: role.id, permissionId },
        });
      }
    }

    const pipeline = await prisma.pipeline.upsert({
      where: { tenantId_name: { tenantId: tenant.id, name: 'مسار البيع' } },
      update: {},
      create: {
        tenantId: tenant.id,
        name: 'مسار البيع',
        entityType: 'lead',
        isDefault: true,
        position: 0,
        stages: {
          create: STAGES.map((stage) => ({
            key: stage.key,
            name: stage.name,
            position: stage.position,
            category: stage.category,
            probability: stage.probability,
            slaHours: stage.category === 'open' ? 72 : null,
          })),
        },
      },
    });
    void pipeline;
  }

  const demo = tenantIds['sakna-demo'];
  const nile = tenantIds['nile-estates'];
  const platform = tenantIds['sakna-platform'];

  const users = [
    { email: 'owner@sakna.dev', fullName: 'محمود العزازي', phone: '+201000000001', tenant: demo, role: 'company_owner', platformOwner: false },
    { email: 'manager@sakna.dev', fullName: 'هالة مصطفى', phone: '+201000000002', tenant: demo, role: 'team_manager', platformOwner: false },
    { email: 'sales@sakna.dev', fullName: 'يوسف كمال', phone: '+201000000003', tenant: demo, role: 'sales', platformOwner: false },
    { email: 'assistant@sakna.dev', fullName: 'ندى سمير', phone: '+201000000004', tenant: demo, role: 'assistant', platformOwner: false },
    { email: 'platform@sakna.dev', fullName: 'مسؤول المنصة', phone: '+201000000005', tenant: platform, role: 'system_owner', platformOwner: true },
    { email: 'owner@nile-estates.dev', fullName: 'نور حسن', phone: '+201000000006', tenant: nile, role: 'company_owner', platformOwner: false },
    { email: 'sales2@sakna.dev', fullName: 'كريم منصور', phone: '+201000000007', tenant: demo, role: 'sales', platformOwner: false },
    { email: 'manager@nile-estates.dev', fullName: 'سلمى فؤاد', phone: '+201000000008', tenant: nile, role: 'team_manager', platformOwner: false },
    { email: 'sales@nile-estates.dev', fullName: 'حسن عادل', phone: '+201000000009', tenant: nile, role: 'sales', platformOwner: false },
  ];

  const membershipIds: Record<string, string> = {};
  for (const seed of users) {
    const user = await prisma.user.upsert({
      where: { email: seed.email },
      update: { fullName: seed.fullName, phoneE164: seed.phone, passwordHash, isPlatformOwner: seed.platformOwner },
      create: {
        email: seed.email,
        fullName: seed.fullName,
        phoneE164: seed.phone,
        passwordHash,
        emailVerifiedAt: new Date(),
        status: 'active',
        isPlatformOwner: seed.platformOwner,
      },
    });
    const membership = await prisma.membership.upsert({
      where: { tenantId_userId: { tenantId: seed.tenant, userId: user.id } },
      update: { roleId: roleIds[seed.tenant === demo ? 'sakna-demo' : seed.tenant === nile ? 'nile-estates' : 'sakna-platform'][seed.role], status: 'active' },
      create: {
        tenantId: seed.tenant,
        userId: user.id,
        roleId: roleIds[seed.tenant === demo ? 'sakna-demo' : seed.tenant === nile ? 'nile-estates' : 'sakna-platform'][seed.role],
        status: 'active',
        acceptedAt: new Date(),
      },
    });
    membershipIds[seed.email] = membership.id;
  }

  const pipeline = await prisma.pipeline.findFirstOrThrow({ where: { tenantId: demo, isDefault: true } });
  const stages = await prisma.pipelineStage.findMany({ where: { tenantId: demo, pipelineId: pipeline.id } });
  const stageId = (key: string) => stages.find((stage) => stage.key === key)!.id;

  await prisma.note.deleteMany({ where: { tenantId: demo } });
  await prisma.activity.deleteMany({ where: { tenantId: demo } });
  await prisma.task.deleteMany({ where: { tenantId: demo } });
  await prisma.deal.deleteMany({ where: { tenantId: demo } });
  await prisma.lead.deleteMany({ where: { tenantId: demo } });
  await prisma.contact.deleteMany({ where: { tenantId: demo } });
  await prisma.company.deleteMany({ where: { tenantId: demo } });

  const ownerMembership = membershipIds['owner@sakna.dev'];
  const managerMembership = membershipIds['manager@sakna.dev'];
  const salesMembership = membershipIds['sales@sakna.dev'];
  const assistantMembership = membershipIds['assistant@sakna.dev'];
  const sales2Membership = membershipIds['sales2@sakna.dev'];
  const nileOwnerMembership = membershipIds['owner@nile-estates.dev'];
  const nileManagerMembership = membershipIds['manager@nile-estates.dev'];
  const nileSalesMembership = membershipIds['sales@nile-estates.dev'];

  const company = await prisma.company.create({
    data: {
      tenantId: demo,
      name: 'التعمير للاستثمار العقاري',
      domain: 'eltaameer.example',
      industry: 'real_estate',
      sizeBand: '51-200',
      city: 'القاهرة',
      countryCode: 'EG',
      ownerMembershipId: managerMembership,
      createdBy: ownerMembership,
      notesSummary: 'مطوّر عقاري، تعاملنا معه على ثلاثة مشاريع.',
    },
  });

  const leadSeeds = [
    { fullName: 'سارة إبراهيم', phone: '01012345678', source: 'whatsapp', stage: 'viewing', owner: salesMembership, budget: 4800000, unitType: 'apartment', requirement: 'ثلاث غرف في التجمع، تسليم قريب', project: 'التجمع الخامس' },
    { fullName: 'محمد عبد الرحمن', phone: '01098765432', source: 'facebook', stage: 'contacted', owner: salesMembership, budget: 2500000, unitType: 'apartment', requirement: 'شقة استلام فوري', project: 'مدينة نصر' },
    { fullName: 'هبة السيد', phone: '01123456789', source: 'referral', stage: 'new', owner: managerMembership, budget: 7200000, unitType: 'villa', requirement: 'فيلا بمسبح في الشيخ زايد', project: 'الشيخ زايد' },
    { fullName: 'أحمد فتحي', phone: '01234567890', source: 'website', stage: 'negotiation', owner: ownerMembership, budget: 3200000, unitType: 'apartment', requirement: 'دور أرضي بحديقة', project: 'المعادي' },
    { fullName: 'نورهان عادل', phone: '01011223344', source: 'walk_in', stage: 'viewing', owner: salesMembership, budget: 5500000, unitType: 'duplex', requirement: 'دوبلكس بحديقة خاصة', project: 'التجمع الأول' },
    { fullName: 'كريم نبيل', phone: '01155667788', source: 'whatsapp', stage: 'won', owner: salesMembership, budget: 1950000, unitType: 'apartment', requirement: 'شقة غرفتين للاستثمار', project: 'العاصمة الإدارية' },
    { fullName: 'دينا سامي', phone: '01277889900', source: 'instagram', stage: 'new', owner: assistantMembership, budget: 900000, unitType: 'studio', requirement: 'استوديو للإيجار', project: 'المعادي' },
    { fullName: 'مصطفى عادل', phone: '01099887766', source: 'call', stage: 'lost', owner: managerMembership, budget: 2700000, unitType: 'apartment', requirement: 'اشترى من شركة أخرى', project: 'مدينة نصر' },
    { fullName: 'ياسمين فريد', phone: '01188990011', source: 'whatsapp', stage: 'contacted', owner: managerMembership, budget: 6100000, unitType: 'apartment', requirement: 'شقة جاهزة للسكن هذا الشهر', project: 'التجمع الخامس' },
    { fullName: 'شريف جمال', phone: '01266778899', source: 'facebook', stage: 'new', owner: ownerMembership, budget: 1500000, unitType: 'office', requirement: 'مكتب إداري صغير', project: 'وسط البلد' },
    { fullName: 'رانيا عادل', phone: '01033445566', source: 'referral', stage: 'negotiation', owner: salesMembership, budget: 8400000, unitType: 'villa', requirement: 'فيلا تاون هاوس', project: 'الشيخ زايد' },
    { fullName: 'طارق منصور', phone: '01144556677', source: 'website', stage: 'contacted', owner: salesMembership, budget: 2100000, unitType: 'apartment', requirement: 'انتقال من الإسكندرية', project: 'العاصمة الإدارية' },
    { fullName: 'مروة الشريف', phone: '01066554433', source: 'whatsapp', stage: 'viewing', owner: sales2Membership, budget: 4300000, unitType: 'apartment', requirement: 'شقة ١٥٠ متر بتشطيب كامل', project: 'التجمع الخامس' },
    { fullName: 'عمر الجندي', phone: '01199887744', source: 'call', stage: 'new', owner: sales2Membership, budget: 1800000, unitType: 'studio', requirement: 'استوديو قريب من المترو', project: 'المعادي' },
    { fullName: 'سلمى رأفت', phone: '01288112233', source: 'instagram', stage: 'negotiation', owner: sales2Membership, budget: 6800000, unitType: 'villa', requirement: 'فيلا مستقلة بحديقة', project: 'الشيخ زايد' },
    { fullName: 'خالد الشامي', phone: '01077332211', source: 'referral', stage: 'contacted', owner: sales2Membership, budget: 3400000, unitType: 'apartment', requirement: 'شقة للاستثمار مع إدارة إيجار', project: 'العاصمة الإدارية' },
    { fullName: 'إيمان صلاح', phone: '01155443322', source: 'website', stage: 'new', owner: sales2Membership, budget: 5200000, unitType: 'duplex', requirement: 'دوبلكس لأول سكن', project: 'التجمع الأول' },
    { fullName: 'أيمن رشدي', phone: '01222334455', source: 'walk_in', stage: 'viewing', owner: managerMembership, budget: 7600000, unitType: 'villa', requirement: 'تاون هاوس بمقدم مريح', project: 'الشيخ زايد' },
    { fullName: 'نهى فتحي', phone: '01033442211', source: 'facebook', stage: 'won', owner: sales2Membership, budget: 2850000, unitType: 'apartment', requirement: 'شقة استلام فوري', project: 'مدينة نصر' },
    { fullName: 'زياد الشرقاوي', phone: '01166778822', source: 'whatsapp', stage: 'lost', owner: assistantMembership, budget: 1200000, unitType: 'studio', requirement: 'الميزانية أقل من المعروض', project: 'المعادي' },
  ];

  const leads = [];
  let counter = 0;
  for (const seed of leadSeeds) {
    counter += 1;
    const normalized = seed.phone.startsWith('0') ? `+20${seed.phone.slice(1)}` : seed.phone;
    const lead = await prisma.lead.create({
      data: {
        tenantId: demo,
        reference: `L-${1000 + counter}`,
        fullName: seed.fullName,
        phoneE164: normalized,
        phoneRaw: seed.phone,
        source: seed.source,
        ownerMembershipId: seed.owner,
        pipelineId: pipeline.id,
        stageId: stageId(seed.stage),
        status: seed.stage === 'won' ? 'converted' : seed.stage === 'lost' ? 'lost' : 'open',
        budgetAmount: seed.budget,
        budgetCurrency: 'EGP',
        requirement: seed.requirement,
        unitType: seed.unitType === 'duplex' || seed.unitType === 'studio' ? 'apartment' : seed.unitType,
        projectName: seed.project,
        score: Math.min(95, 40 + counter * 4),
        createdBy: ownerMembership,
        lastActivityAt: new Date(Date.now() - counter * 3600_000),
      },
    });
    leads.push(lead);
  }

  await prisma.tenantCounter.upsert({
    where: { tenantId_key: { tenantId: demo, key: 'lead' } },
    update: { value: counter },
    create: { tenantId: demo, key: 'lead', value: counter },
  });

  const contacts = [];
  for (const [index, lead] of leads.slice(0, 4).entries()) {
    contacts.push(
      await prisma.contact.create({
        data: {
          tenantId: demo,
          fullName: lead.fullName,
          firstName: lead.fullName.split(' ')[0],
          lastName: lead.fullName.split(' ')[1] ?? null,
          phoneE164: lead.phoneE164,
          email: `contact${index + 1}@example.com`,
          companyId: index < 2 ? company.id : null,
          ownerMembershipId: lead.ownerMembershipId,
          sourceLeadId: lead.id,
          tags: index === 0 ? ['مشترى'] : [],
          createdBy: ownerMembership,
        },
      }),
    );
  }

  const now = Date.now();
  const activities = [
    { type: 'call', subject: 'مكالمة أولى', body: 'مهتمة، طلبت معاينة الأسبوع القادم', outcome: 'interested', lead: leads[0].id, owner: salesMembership, at: now - 3 * 3600_000 },
    { type: 'whatsapp', subject: 'إرسال البروشور', body: 'أُرسل بروشور المشروع', direction: 'outbound', lead: leads[0].id, owner: salesMembership, at: now - 26 * 3600_000 },
    { type: 'viewing', subject: 'معاينة الوحدة', outcome: 'attended', lead: leads[4].id, owner: salesMembership, at: now - 50 * 3600_000 },
    { type: 'call', subject: 'متابعة السعر', outcome: 'postponed', lead: leads[3].id, owner: ownerMembership, at: now - 8 * 3600_000 },
    { type: 'meeting', subject: 'اجتماع في المكتب', outcome: 'interested', lead: leads[10].id, owner: salesMembership, at: now - 72 * 3600_000 },
    { type: 'note', subject: 'ملاحظة سريعة', body: 'تفضل التواصل مساءً', lead: leads[8].id, owner: managerMembership, at: now - 5 * 3600_000 },
  ];

  for (const seed of activities) {
    await prisma.activity.create({
      data: {
        tenantId: demo,
        type: seed.type,
        subject: seed.subject,
        body: seed.body ?? null,
        direction: seed.direction ?? 'outbound',
        outcome: seed.outcome ?? null,
        occurredAt: new Date(seed.at),
        leadId: seed.lead,
        ownerMembershipId: seed.owner,
        createdBy: seed.owner,
        source: 'manual',
      },
    });
  }

  const tasks = [
    { title: 'متابعة معاينة سارة', type: 'follow_up', due: now - 2 * 3600_000, lead: leads[0].id, owner: salesMembership, priority: 'high' },
    { title: 'إرسال عرض سعر لهبة', type: 'task', due: now + 4 * 3600_000, lead: leads[2].id, owner: managerMembership, priority: 'normal' },
    { title: 'زيارة موقع الشيخ زايد', type: 'viewing', due: now + 26 * 3600_000, lead: leads[10].id, owner: salesMembership, priority: 'normal' },
    { title: 'تجديد العرض لأحمد فتحي', type: 'call', due: now + 50 * 3600_000, lead: leads[3].id, owner: ownerMembership, priority: 'urgent' },
  ];

  for (const seed of tasks) {
    await prisma.task.create({
      data: {
        tenantId: demo,
        title: seed.title,
        type: seed.type,
        status: 'open',
        priority: seed.priority,
        dueAt: new Date(seed.due),
        assignedMembershipId: seed.owner,
        createdBy: ownerMembership,
        leadId: seed.lead,
      },
    });
  }

  const notes = [
    { body: 'تفضل التواصل بعد السادسة مساءً.', lead: leads[0].id },
    { body: 'الميزانية قابلة للزيادة ١٠٪ للوحدة المناسبة.', lead: leads[0].id },
    { body: 'تشتري بالشراكة مع شقيقها.', lead: leads[4].id },
    { body: 'طلب أن يكون التسليم قبل سبتمبر.', lead: leads[8].id },
  ];

  for (const seed of notes) {
    await prisma.note.create({
      data: {
        tenantId: demo,
        body: seed.body,
        visibility: 'team',
        authorMembershipId: ownerMembership,
        leadId: seed.lead,
      },
    });
  }

  const stageProbability = (key: string) => stages.find((stage) => stage.key === key)!.probability;

  const dealSeeds = [
    { title: 'شقة سارة إبراهيم — التجمع الخامس', lead: 0, stage: 'viewing', amount: 4800000, owner: salesMembership, closeInDays: 24 },
    { title: 'فيلا هبة السيد — الشيخ زايد', lead: 2, stage: 'negotiation', amount: 7200000, owner: managerMembership, closeInDays: 12 },
    { title: 'دور أرضي أحمد فتحي — المعادي', lead: 3, stage: 'negotiation', amount: 3200000, owner: ownerMembership, closeInDays: 9 },
    { title: 'شقة كريم نبيل — العاصمة الإدارية', lead: 5, stage: 'won', amount: 1950000, owner: salesMembership, closeInDays: -6 },
    { title: 'دوبلكس نورهان عادل — التجمع الأول', lead: 4, stage: 'viewing', amount: 5500000, owner: salesMembership, closeInDays: 30 },
    { title: 'شقة مروة الشريف — التجمع الخامس', lead: 12, stage: 'contacted', amount: 4300000, owner: sales2Membership, closeInDays: 40 },
    { title: 'فيلا سلمى رأفت — الشيخ زايد', lead: 14, stage: 'negotiation', amount: 6800000, owner: sales2Membership, closeInDays: 16 },
    { title: 'شقة نهى فتحي — مدينة نصر', lead: 19, stage: 'won', amount: 2850000, owner: sales2Membership, closeInDays: -2 },
  ];

  let dealCounter = 0;
  for (const seed of dealSeeds) {
    dealCounter += 1;
    await prisma.deal.create({
      data: {
        tenantId: demo,
        reference: `D-${2000 + dealCounter}`,
        title: seed.title,
        pipelineId: pipeline.id,
        stageId: stageId(seed.stage),
        stageEnteredAt: new Date(now - dealCounter * 86400_000),
        amount: seed.amount,
        currency: 'EGP',
        probability: stageProbability(seed.stage),
        expectedCloseDate: new Date(now + seed.closeInDays * 86400_000),
        status: seed.stage === 'won' ? 'won' : 'open',
        wonAt: seed.stage === 'won' ? new Date(now + seed.closeInDays * 86400_000) : null,
        closedAt: seed.stage === 'won' ? new Date(now + seed.closeInDays * 86400_000) : null,
        ownerMembershipId: seed.owner,
        leadId: leads[seed.lead].id,
        createdBy: ownerMembership,
      },
    });
  }

  // A second company with its own pipeline, leads and deals, so the isolation
  // checks have real rows on both sides and its owner sees a working app.
  const nilePipeline = await prisma.pipeline.findFirstOrThrow({
    where: { tenantId: nile, isDefault: true },
  });
  const nileStages = await prisma.pipelineStage.findMany({
    where: { tenantId: nile, pipelineId: nilePipeline.id },
  });
  const nileStageId = (key: string) => nileStages.find((stage) => stage.key === key)!.id;

  await prisma.note.deleteMany({ where: { tenantId: nile } });
  await prisma.activity.deleteMany({ where: { tenantId: nile } });
  await prisma.task.deleteMany({ where: { tenantId: nile } });
  await prisma.deal.deleteMany({ where: { tenantId: nile } });
  await prisma.lead.deleteMany({ where: { tenantId: nile } });
  await prisma.contact.deleteMany({ where: { tenantId: nile } });
  await prisma.company.deleteMany({ where: { tenantId: nile } });

  const nileCompany = await prisma.company.create({
    data: {
      tenantId: nile,
      name: 'شركة النيل للتطوير',
      domain: 'nile-dev.example',
      industry: 'real_estate',
      sizeBand: '11-50',
      city: 'الجيزة',
      countryCode: 'EG',
      ownerMembershipId: nileManagerMembership,
      createdBy: nileOwnerMembership,
      notesSummary: 'شريك تطوير في مشروع النيل بلازا.',
    },
  });

  const nileLeadSeeds = [
    { fullName: 'منى عبد الله', phone: '01111222333', source: 'whatsapp', stage: 'viewing', owner: nileSalesMembership, budget: 3900000, requirement: 'شقة ١٢٠ متر في النيل بلازا', project: 'النيل بلازا' },
    { fullName: 'حازم لطفي', phone: '01022334455', source: 'website', stage: 'contacted', owner: nileSalesMembership, budget: 5400000, requirement: 'دوبلكس بمقدم ٣٠٪', project: 'النيل بلازا' },
    { fullName: 'ريهام عاطف', phone: '01233445566', source: 'referral', stage: 'new', owner: nileManagerMembership, budget: 2600000, requirement: 'شقة استلام فوري', project: 'الجيزة' },
    { fullName: 'بلال صابر', phone: '01099883344', source: 'call', stage: 'negotiation', owner: nileOwnerMembership, budget: 6100000, requirement: 'فيلا بمسبح', project: '٦ أكتوبر' },
    { fullName: 'أسماء نبيل', phone: '01188776655', source: 'instagram', stage: 'won', owner: nileSalesMembership, budget: 2100000, requirement: 'شقة استثمار', project: 'النيل بلازا' },
  ];

  const nileLeads = [];
  let nileCounter = 0;
  for (const seed of nileLeadSeeds) {
    nileCounter += 1;
    const normalized = seed.phone.startsWith('0') ? `+20${seed.phone.slice(1)}` : seed.phone;
    const lead = await prisma.lead.create({
      data: {
        tenantId: nile,
        reference: `N-${1000 + nileCounter}`,
        fullName: seed.fullName,
        phoneE164: normalized,
        phoneRaw: seed.phone,
        source: seed.source,
        ownerMembershipId: seed.owner,
        pipelineId: nilePipeline.id,
        stageId: nileStageId(seed.stage),
        status: seed.stage === 'won' ? 'converted' : 'open',
        budgetAmount: seed.budget,
        budgetCurrency: 'EGP',
        requirement: seed.requirement,
        unitType: 'apartment',
        projectName: seed.project,
        score: 50 + nileCounter * 5,
        createdBy: nileOwnerMembership,
        lastActivityAt: new Date(now - nileCounter * 7200_000),
      },
    });
    nileLeads.push(lead);
  }

  await prisma.tenantCounter.upsert({
    where: { tenantId_key: { tenantId: nile, key: 'lead' } },
    update: { value: nileCounter },
    create: { tenantId: nile, key: 'lead', value: nileCounter },
  });

  await prisma.contact.create({
    data: {
      tenantId: nile,
      fullName: nileLeads[0].fullName,
      firstName: nileLeads[0].fullName.split(' ')[0],
      lastName: nileLeads[0].fullName.split(' ')[1] ?? null,
      phoneE164: nileLeads[0].phoneE164,
      email: 'mona@example.com',
      companyId: nileCompany.id,
      ownerMembershipId: nileSalesMembership,
      sourceLeadId: nileLeads[0].id,
      createdBy: nileOwnerMembership,
    },
  });

  await prisma.activity.create({
    data: {
      tenantId: nile,
      type: 'call',
      subject: 'مكالمة أولى',
      body: 'طلبت معاينة الوحدة يوم الخميس',
      direction: 'outbound',
      outcome: 'interested',
      occurredAt: new Date(now - 4 * 3600_000),
      leadId: nileLeads[0].id,
      ownerMembershipId: nileSalesMembership,
      createdBy: nileSalesMembership,
      source: 'manual',
    },
  });

  await prisma.task.create({
    data: {
      tenantId: nile,
      title: 'متابعة عرض سعر حازم لطفي',
      type: 'follow_up',
      status: 'open',
      priority: 'high',
      dueAt: new Date(now + 6 * 3600_000),
      assignedMembershipId: nileSalesMembership,
      createdBy: nileOwnerMembership,
      leadId: nileLeads[1].id,
    },
  });

  await prisma.note.create({
    data: {
      tenantId: nile,
      body: 'الميزانية قابلة للزيادة لو التسليم قبل يونيو.',
      visibility: 'team',
      authorMembershipId: nileManagerMembership,
      leadId: nileLeads[1].id,
    },
  });

  await prisma.deal.create({
    data: {
      tenantId: nile,
      reference: 'N-D-2001',
      title: 'شقة منى عبد الله — النيل بلازا',
      pipelineId: nilePipeline.id,
      stageId: nileStageId('viewing'),
      amount: 3900000,
      currency: 'EGP',
      probability: nileStages.find((stage) => stage.key === 'viewing')!.probability,
      expectedCloseDate: new Date(now + 18 * 86400_000),
      status: 'open',
      ownerMembershipId: nileSalesMembership,
      leadId: nileLeads[0].id,
      createdBy: nileOwnerMembership,
    },
  });

  await prisma.deal.create({
    data: {
      tenantId: nile,
      reference: 'N-D-2002',
      title: 'شقة أسماء نبيل — النيل بلازا',
      pipelineId: nilePipeline.id,
      stageId: nileStageId('won'),
      amount: 2100000,
      currency: 'EGP',
      probability: 100,
      expectedCloseDate: new Date(now - 3 * 86400_000),
      status: 'won',
      wonAt: new Date(now - 3 * 86400_000),
      closedAt: new Date(now - 3 * 86400_000),
      ownerMembershipId: nileSalesMembership,
      leadId: nileLeads[4].id,
      createdBy: nileOwnerMembership,
    },
  });

  const billing = await seedBilling(tenantIds);

  const [leadCount, contactCount, activityCount, taskCount, noteCount] = await Promise.all([
    prisma.lead.count({ where: { tenantId: demo } }),
    prisma.contact.count({ where: { tenantId: demo } }),
    prisma.activity.count({ where: { tenantId: demo } }),
    prisma.task.count({ where: { tenantId: demo } }),
    prisma.note.count({ where: { tenantId: demo } }),
  ]);

  console.log('Seed complete.');
  console.log(`  Tenants: ${tenants.map((tenant) => tenant.name).join(', ')}`);
  console.log(`  Demo tenant: ${leadCount} leads, ${contactCount} contacts, ${activityCount} activities, ${taskCount} tasks, ${noteCount} notes`);
  console.log(`  Billing: ${billing.planCount} plans, ${billing.limitCount} limits, 3 subscriptions`);
  console.log(`  Accounts (development password for all): ${PASSWORD}`);
  console.log('    owner@sakna.dev          صاحب الشركة');
  console.log('    manager@sakna.dev        مدير فريق');
  console.log('    sales@sakna.dev          سيلز');
  console.log('    assistant@sakna.dev      مساعد');
  console.log('    platform@sakna.dev       صاحب السيستم');
  console.log('    sales2@sakna.dev         سيلز تاني (فريق تحت المدير)');
  console.log('    owner@nile-estates.dev   صاحب شركة النيل (عزل المستأجرين)');
  console.log('    manager@nile-estates.dev مدير فريق في شركة النيل');
  console.log('    sales@nile-estates.dev   سيلز في شركة النيل');
}

main()
  .catch((error) => {
    console.error(error);
    process.exitCode = 1;
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
