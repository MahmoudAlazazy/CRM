import { Injectable, Logger } from '@nestjs/common';
import { TenantTx } from '../../common/tenant/tenant.service';

const LEAD_NAMES = [
  'أحمد سامي',
  'مريم عادل',
  'ندى محمود',
  'خالد فتحي',
  'سارة إبراهيم',
  'محمد عبد الرحمن',
  'هبة مصطفى',
  'يوسف الشريف',
  'دينا صلاح',
  'عمر حسن',
  'أمنية رأفت',
  'كريم منصور',
  'شيماء علي',
  'طارق زكي',
  'سلمى فؤاد',
];

const SOURCES = ['website', 'whatsapp', 'facebook', 'referral', 'call', 'manual'];

const TASK_TITLES = [
  'متابعة مع عميل وحدات النخبة',
  'تأكيد معاينة التجمع الخامس',
  'إرسال عرض سعر لوحدة ٣ غرف',
  'اتصال بعميل عرض السعر من امبارح',
  'تجهيز عقد الحجز',
  'متابعة عميل مستني عرض البديل',
];

const ACTIVITY_TITLES = [
  'اتصال بعميل جديد',
  'طلب جديد من موقع سكنا',
  'تأكيد معاينة',
  'رسالة واتساب للعميل',
  'تحديث مرحلة العميل',
];

/**
 * The realistic starter data every new company gets, so the home screen, the
 * board and the goal are not empty on day one. Every row is marked `isSeed`, so
 * it can be removed exactly and never mixes with data the team typed itself.
 *
 * There is deliberately no endpoint for it: seeding runs once, inside signup.
 */
@Injectable()
export class DemoDataService {
  private readonly logger = new Logger(DemoDataService.name);

  async seed(tx: TenantTx, input: { tenantId: string; membershipId: string }): Promise<void> {
    const { tenantId, membershipId } = input;
    const now = new Date();
    const day = 24 * 60 * 60 * 1000;

    const pipeline = await tx.pipeline.findFirst({
      where: { tenantId, isDefault: true, deletedAt: null },
      include: { stages: { orderBy: { position: 'asc' } } },
    });
    if (!pipeline) {
      this.logger.warn('[demo-data] no default pipeline; skipping seed');
      return;
    }
    const openStages = pipeline.stages.filter((stage) => stage.category === 'open');
    const wonStage = pipeline.stages.find((stage) => stage.category === 'won');
    const tenant = await tx.tenant.findFirstOrThrow({
      where: { id: tenantId },
      select: { defaultCurrency: true },
    });

    // Leads: 15 with Egyptian mobile numbers, spread over the last three weeks.
    const leads: Array<{ id: string; name: string }> = [];
    for (let index = 0; index < LEAD_NAMES.length; index++) {
      const name = LEAD_NAMES[index];
      const stage = openStages[index % Math.max(1, openStages.length)];
      const createdAt = new Date(now.getTime() - index * 1.4 * day);
      const counter = await tx.tenantCounter.upsert({
        where: { tenantId_key: { tenantId, key: 'lead' } },
        create: { tenantId, key: 'lead', value: 1 },
        update: { value: { increment: 1 } },
      });
      const lead = await tx.lead.create({
        data: {
          tenantId,
          reference: `L-${1000 + counter.value}`,
          fullName: name,
          phoneE164: `+2010${String(23456789 + index * 1013).slice(0, 8)}`,
          phoneRaw: `010${String(23456789 + index * 1013).slice(0, 8)}`,
          email: `lead${index + 1}@example.com`,
          source: SOURCES[index % SOURCES.length],
          pipelineId: pipeline.id,
          stageId: stage?.id ?? openStages[0]?.id,
          stageEnteredAt: createdAt,
          status: 'open',
          budgetAmount: 1_500_000 + index * 250_000,
          budgetCurrency: tenant.defaultCurrency,
          unitType: index % 2 === 0 ? 'apartment' : 'villa',
          projectName: index % 3 === 0 ? 'النخبة' : 'بالم هيلز',
          ownerMembershipId: membershipId,
          createdBy: membershipId,
          createdAt,
          isSeed: true,
        },
      });
      leads.push({ id: lead.id, name });
    }

    // Tasks: three due today, two overdue, one later this week.
    for (let index = 0; index < TASK_TITLES.length; index++) {
      const dueAt = new Date(now.getTime() + (index - 2) * 0.5 * day);
      await tx.task.create({
        data: {
          tenantId,
          title: TASK_TITLES[index],
          type: 'follow_up',
          status: 'open',
          priority: index < 2 ? 'high' : 'normal',
          dueAt,
          remindAt: dueAt,
          assignedMembershipId: membershipId,
          createdBy: membershipId,
          leadId: leads[index % leads.length]?.id,
          isSeed: true,
        },
      });
    }

    // Viewings: two later today, one tomorrow.
    const viewingPlaces = ['التجمع الخامس', 'الشيخ زايد', 'العاصمة الإدارية'];
    for (let index = 0; index < 3; index++) {
      const startsAt = new Date(now.getTime() + (index + 1) * 3 * 60 * 60 * 1000);
      await tx.appointment.create({
        data: {
          tenantId,
          title: 'معاينة وحدة',
          leadName: leads[index].name,
          type: 'viewing',
          startsAt,
          durationMinutes: 30,
          place: viewingPlaces[index],
          ownerName: 'فريق المبيعات',
          leadId: leads[index].id,
          assignedMembershipId: membershipId,
          createdBy: membershipId,
          isSeed: true,
        },
      });
    }

    // Deals: five open across the stages, three closed won inside this month so
    // the goal has real progress, and one lost for the reports.
    const openAmounts = [1_250_000, 2_400_000, 850_000, 3_100_000, 1_750_000];
    for (let index = 0; index < openAmounts.length; index++) {
      const counter = await tx.tenantCounter.upsert({
        where: { tenantId_key: { tenantId, key: 'deal' } },
        create: { tenantId, key: 'deal', value: 1 },
        update: { value: { increment: 1 } },
      });
      const stage = openStages[index % Math.max(1, openStages.length)];
      await tx.deal.create({
        data: {
          tenantId,
          reference: `D-${2000 + counter.value}`,
          title: `وحدات ${viewingPlaces[index % viewingPlaces.length]} — ${index + 1} وحدة`,
          pipelineId: pipeline.id,
          stageId: stage?.id ?? openStages[0]?.id,
          stageEnteredAt: new Date(now.getTime() - index * day),
          amount: openAmounts[index],
          currency: tenant.defaultCurrency,
          probability: stage?.probability ?? 40,
          expectedCloseDate: new Date(now.getTime() + (index + 2) * 3 * day),
          status: 'open',
          ownerMembershipId: membershipId,
          createdBy: membershipId,
          isSeed: true,
        },
      });
    }

    const wonAmounts = [1_950_000, 2_850_000, 1_100_000];
    for (let index = 0; index < wonAmounts.length; index++) {
      const counter = await tx.tenantCounter.upsert({
        where: { tenantId_key: { tenantId, key: 'deal' } },
        create: { tenantId, key: 'deal', value: 1 },
        update: { value: { increment: 1 } },
      });
      const wonAt = new Date(now.getTime() - (index + 1) * 2 * day);
      await tx.deal.create({
        data: {
          tenantId,
          reference: `D-${2000 + counter.value}`,
          title: `بيع وحدة — ${leads[index].name}`,
          pipelineId: pipeline.id,
          stageId: wonStage?.id ?? openStages[0]?.id,
          stageEnteredAt: wonAt,
          amount: wonAmounts[index],
          currency: tenant.defaultCurrency,
          probability: 100,
          status: 'won',
          wonAt,
          closedAt: wonAt,
          ownerMembershipId: membershipId,
          createdBy: membershipId,
          isSeed: true,
        },
      });
    }

    const counter = await tx.tenantCounter.upsert({
      where: { tenantId_key: { tenantId, key: 'deal' } },
      create: { tenantId, key: 'deal', value: 1 },
      update: { value: { increment: 1 } },
    });
    await tx.deal.create({
      data: {
        tenantId,
        reference: `D-${2000 + counter.value}`,
        title: `فرصة ضائعة — ${leads[4].name}`,
        pipelineId: pipeline.id,
        stageId: pipeline.stages.find((stage) => stage.category === 'lost')?.id ?? openStages[0]?.id,
        amount: 900_000,
        currency: tenant.defaultCurrency,
        status: 'lost',
        lostReason: 'اختار مشروع تاني',
        lostAt: new Date(now.getTime() - 3 * day),
        closedAt: new Date(now.getTime() - 3 * day),
        ownerMembershipId: membershipId,
        createdBy: membershipId,
        isSeed: true,
      },
    });

    await this.seedUnits(tx, { tenantId, membershipId });

    // Recent activity: the home list reads this, newest first.
    for (let index = 0; index < ACTIVITY_TITLES.length; index++) {
      await tx.activity.create({
        data: {
          tenantId,
          type: index % 2 === 0 ? 'call' : 'whatsapp',
          subject: ACTIVITY_TITLES[index],
          body: `مع ${leads[index].name}`,
          occurredAt: new Date(now.getTime() - index * 40 * 60 * 1000),
          leadId: leads[index].id,
          ownerMembershipId: membershipId,
          createdBy: membershipId,
          source: 'import',
          isSeed: true,
        },
      });
    }
  }

  /**
   * Two projects with sellable units, so "الوحدات المطابقة" can answer with
   * something real. Prices straddle the seeded budgets (1.5M–3.1M).
   */
  async seedUnits(tx: TenantTx, input: { tenantId: string; membershipId: string }): Promise<number> {
    const { tenantId } = input;
    const existing = await tx.unit.count({ where: { tenantId, deletedAt: null } });
    if (existing > 0) return 0;

    const projects = [
      { name: 'النخبة', city: 'التجمع الخامس', developer: 'النخبة للتطوير' },
      { name: 'بالم هيلز', city: 'الشيخ زايد', developer: 'بالم هيلز' },
    ];
    const created: string[] = [];
    for (const project of projects) {
      const row = await tx.project.create({
        data: { tenantId, name: project.name, city: project.city, developer: project.developer },
      });
      created.push(row.id);
    }

    const units: Array<{ type: string; bedrooms: number; area: number; price: number }> = [
      { type: 'apartment', bedrooms: 2, area: 110, price: 1_150_000 },
      { type: 'apartment', bedrooms: 3, area: 145, price: 1_450_000 },
      { type: 'apartment', bedrooms: 3, area: 160, price: 1_620_000 },
      { type: 'apartment', bedrooms: 4, area: 185, price: 2_100_000 },
      { type: 'villa', bedrooms: 4, area: 240, price: 2_450_000 },
      { type: 'villa', bedrooms: 5, area: 300, price: 3_050_000 },
      { type: 'apartment', bedrooms: 2, area: 105, price: 980_000 },
      { type: 'villa', bedrooms: 4, area: 260, price: 2_750_000 },
    ];

    let counter = await tx.unit.count({ where: { tenantId } });
    for (let index = 0; index < units.length; index++) {
      const unit = units[index];
      counter += 1;
      await tx.unit.create({
        data: {
          tenantId,
          projectId: created[index % created.length],
          code: `U-${1000 + counter}`,
          unitType: unit.type,
          bedrooms: unit.bedrooms,
          bathrooms: Math.max(1, unit.bedrooms - 1),
          areaSqm: unit.area,
          price: unit.price,
          downPayment: Math.round(unit.price * 0.1),
          installmentYears: 8,
          status: 'available',
          floor: `${(index % 6) + 1}`,
        },
      });
    }
    return units.length;
  }
}
