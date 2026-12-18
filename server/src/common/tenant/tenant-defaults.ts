/** The sales pipeline every new company starts with (mirrors prisma/seed.ts). */
export const DEFAULT_STAGES: Array<{
  key: string;
  name: string;
  position: number;
  category: string;
  probability: number;
  slaHours: number | null;
}> = [
  { key: 'new', name: 'جديد', position: 0, category: 'open', probability: 10, slaHours: 72 },
  { key: 'contacted', name: 'تم التواصل', position: 1, category: 'open', probability: 30, slaHours: 72 },
  { key: 'viewing', name: 'معاينة', position: 2, category: 'open', probability: 50, slaHours: 72 },
  { key: 'negotiation', name: 'تفاوض', position: 3, category: 'open', probability: 75, slaHours: 72 },
  { key: 'won', name: 'تم البيع', position: 4, category: 'won', probability: 100, slaHours: null },
  { key: 'lost', name: 'خسارة', position: 5, category: 'lost', probability: 0, slaHours: null },
];

export const DEFAULT_PIPELINE_NAME = 'مسار البيع';
export const TRIAL_PLAN_CODE = 'trial';
