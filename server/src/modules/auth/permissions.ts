/**
 * The permission catalog. Keys are one-to-one with the client's AppPermission enum
 * (lib/features/auth/domain/app_permission.dart) and with docs/PERMISSIONS_MATRIX.md,
 * so a screen and the endpoint behind it answer to the same name.
 */
export interface PermissionDefinition {
  key: string;
  module: string;
  description: string;
  isDangerous?: boolean;
}

export const PERMISSIONS: PermissionDefinition[] = [
  { key: 'today.view', module: 'today', description: 'شغل النهارده' },
  { key: 'conversations.view', module: 'conversations', description: 'المحادثات' },
  { key: 'conversations.reply', module: 'conversations', description: 'الرد على المحادثات' },
  { key: 'conversations.change_stage', module: 'conversations', description: 'تغيير مرحلة العميل' },
  { key: 'conversations.assign', module: 'conversations', description: 'تعيين المحادثات' },
  { key: 'leads.view', module: 'leads', description: 'العملاء' },
  { key: 'leads.edit', module: 'leads', description: 'تعديل بيانات العملاء', isDangerous: true },
  { key: 'leads.import', module: 'leads', description: 'استيراد العملاء', isDangerous: true },
  { key: 'pipeline.view', module: 'pipeline', description: 'البورد' },
  { key: 'units.view', module: 'units', description: 'المشاريع والوحدات' },
  { key: 'agenda.view', module: 'agenda', description: 'الأجندة' },
  { key: 'agenda.manage', module: 'agenda', description: 'إدارة الأجندة' },
  { key: 'dashboard.view', module: 'dashboard', description: 'لوحة التحكم' },
  { key: 'staff.profile.view', module: 'staff', description: 'بروفايل الموظف' },
  { key: 'reports.view', module: 'reports', description: 'التقارير' },
  { key: 'broadcast.send', module: 'broadcast', description: 'الرسائل الجماعية', isDangerous: true },
  { key: 'automation.manage', module: 'automation', description: 'الأوتوميشن' },
  { key: 'ai.manage', module: 'ai', description: 'الذكاء الاصطناعي' },
  { key: 'settings.manage', module: 'settings', description: 'إعدادات الشركة', isDangerous: true },
  { key: 'billing.view', module: 'settings', description: 'الاشتراك' },
  { key: 'team.roles.manage', module: 'settings', description: 'الأدوار والصلاحيات', isDangerous: true },
  { key: 'system.console.view', module: 'platform', description: 'لوحة صاحب السيستم' },
  { key: 'onboarding.run', module: 'onboarding', description: 'تجهيز الشركة' },
];

export const ALL_PERMISSIONS: string[] = PERMISSIONS.map((permission) => permission.key);

/** Seeded system roles — the matrix in docs/PERMISSIONS_MATRIX.md §3. */
export const SYSTEM_ROLES: Array<{
  key: string;
  name: string;
  description: string;
  permissions: string[];
}> = [
  {
    key: 'company_owner',
    name: 'صاحب الشركة',
    description: 'أعلى دور داخل الشركة: الإعدادات والاشتراك والأدوار وتجهيز الشركة.',
    permissions: ALL_PERMISSIONS.filter((key) => key !== 'system.console.view'),
  },
  {
    key: 'team_manager',
    name: 'مدير فريق',
    description: 'حزمة المالك إلا تجهيز الشركة والاشتراك والأدوار.',
    permissions: ALL_PERMISSIONS.filter(
      (key) =>
        !['system.console.view', 'onboarding.run', 'billing.view', 'team.roles.manage'].includes(key),
    ),
  },
  {
    key: 'sales',
    name: 'سيلز',
    description: 'يبيع ويتكلم ويحجز، ولا يعدّل بيانات العملاء.',
    permissions: [
      'today.view',
      'conversations.view',
      'conversations.reply',
      'conversations.change_stage',
      'leads.view',
      'pipeline.view',
      'units.view',
      'agenda.view',
      'agenda.manage',
    ],
  },
  {
    key: 'assistant',
    name: 'مساعد',
    description: 'يقرأ ويرد فقط.',
    permissions: [
      'today.view',
      'conversations.view',
      'conversations.reply',
      'leads.view',
      'pipeline.view',
      'units.view',
      'agenda.view',
    ],
  },
  {
    key: 'system_owner',
    name: 'صاحب السيستم',
    description: 'لوحة المنصة فقط، ومن غير أي صلاحية داخل شركة.',
    permissions: ['system.console.view'],
  },
];
