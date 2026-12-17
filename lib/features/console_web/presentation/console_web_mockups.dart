import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

/// Web console mockups for the system owner (super admin).
///
/// These are review-only layouts: they reuse the Sakna tokens (colours, type,
/// radii, spacing) so the direction can be approved before any web code is
/// written. No app bar, no phone chrome.
const List<String> consoleNavItems = <String>[
  'نظرة عامة',
  'الشركات',
  'الباقات',
  'الاشتراكات',
  'الفواتير والمدفوعات',
  'حد الاستخدام',
  'المستخدمين والصلاحيات',
  'دخول كدعم',
  'سجل العمليات',
  'الإشعارات',
  'إعدادات النظام',
];

class ConsoleShell extends StatelessWidget {
  const ConsoleShell({
    required this.title,
    required this.subtitle,
    required this.activeNav,
    required this.child,
    super.key,
  });

  final String title;
  final String subtitle;
  final List<String> activeNav;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: SizedBox.expand(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Expanded(
              child: _Main(title: title, subtitle: subtitle, child: child),
            ),
            _Sidebar(active: activeNav),
          ],
        ),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.active});

  final List<String> active;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 248,
      color: AppColors.primary,
      padding: const EdgeInsets.fromLTRB(18, 26, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'سكنا',
            textAlign: TextAlign.right,
            style: AppTypography.screenTitle.copyWith(
              fontSize: 22,
              color: AppColors.textOnPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'لوحة صاحب السيستم',
            textAlign: TextAlign.right,
            style: AppTypography.caption.copyWith(
              fontSize: 11,
              color: AppColors.textOnPrimaryMuted,
            ),
          ),
          const SizedBox(height: 22),
          for (final String item in consoleNavItems)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: active.contains(item)
                      ? AppColors.textOnPrimary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  item,
                  textAlign: TextAlign.right,
                  style: AppTypography.captionStrong.copyWith(
                    fontSize: 12.5,
                    color: active.contains(item)
                        ? AppColors.primary
                        : AppColors.textOnPrimary,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 12),
          Divider(color: AppColors.textOnPrimaryMuted.withValues(alpha: 0.3)),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'حساب السيستم',
                      textAlign: TextAlign.right,
                      style: AppTypography.captionStrong.copyWith(
                        fontSize: 11.5,
                        color: AppColors.textOnPrimary,
                      ),
                    ),
                    Text(
                      'admin@sakna.app',
                      textAlign: TextAlign.right,
                      style: AppTypography.caption.copyWith(
                        fontSize: 10,
                        color: AppColors.textOnPrimaryMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Main extends StatelessWidget {
  const _Main({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 26, 32, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: AppTypography.screenTitle.copyWith(fontSize: 24),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTypography.caption.copyWith(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const _SearchBox(),
              const SizedBox(width: 10),
              _OutlineButton(label: 'تصدير'),
              const SizedBox(width: 10),
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.mintTint,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border),
                ),
                alignment: Alignment.center,
                child: Text(
                  'م',
                  style: AppTypography.captionStrong.copyWith(
                    fontSize: 13,
                    color: AppColors.accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.search_rounded, size: 16, color: AppColors.textMuted),
          const SizedBox(width: 6),
          Text(
            'دوّر على شركة أو رقم',
            style: AppTypography.caption.copyWith(
              fontSize: 11.5,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _OutlineButton extends StatelessWidget {
  const _OutlineButton({required this.label, this.filled = false});

  final String label;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: filled ? AppColors.primary : AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: filled ? AppColors.primary : AppColors.border,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: AppTypography.captionStrong.copyWith(
          fontSize: 12,
          color: filled ? AppColors.textOnPrimary : AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.child,
    this.title,
    this.action,
    this.padding = const EdgeInsets.all(18),
  });

  final Widget child;
  final String? title;
  final String? action;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (title != null) ...<Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    title!,
                    style: AppTypography.sectionTitle.copyWith(fontSize: 13.5),
                  ),
                ),
                if (action != null)
                  Text(
                    action!,
                    style: AppTypography.captionStrong.copyWith(
                      fontSize: 11,
                      color: AppColors.accent,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
          ],
          child,
        ],
      ),
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({
    required this.value,
    required this.label,
    required this.hint,
    this.highlight = false,
  });

  final String value;
  final String label;
  final String hint;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: highlight ? AppColors.primary : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: highlight ? AppColors.primary : AppColors.divider,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: AppTypography.caption.copyWith(
              fontSize: 11.5,
              color: highlight
                  ? AppColors.textOnPrimaryMuted
                  : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppTypography.metric.copyWith(
              fontSize: 24,
              color: highlight
                  ? AppColors.textOnPrimary
                  : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            hint,
            style: AppTypography.caption.copyWith(
              fontSize: 10.5,
              color: highlight
                  ? AppColors.textOnPrimaryMuted
                  : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

/// 1. نظرة عامة
class ConsoleOverviewMockup extends StatelessWidget {
  const ConsoleOverviewMockup({super.key});

  static const List<(String, double)> _growth = <(String, double)>[
    ('يوليو', 0.42),
    ('أغسطس', 0.55),
    ('سبتمبر', 0.61),
    ('أكتوبر', 0.74),
    ('نوفمبر', 0.88),
    ('ديسمبر', 1),
  ];

  static const List<(String, int, double)> _plans = <(String, int, double)>[
    ('الأساسية', 12, 0.41),
    ('النمو', 11, 0.38),
    ('المؤسسات', 6, 0.21),
  ];

  static const List<(String, String, String, String)> _log =
      <(String, String, String, String)>[
        ('عدّلت سعر باقة النمو', 'من 3,000 لـ 3,500 ج', 'اليوم 2:40 م', 'باقة'),
        (
          'فعّلت حساب بيسان للعقارات',
          'بعد ما خلصت التجربة',
          'اليوم 11:15 ص',
          'حساب',
        ),
        (
          'دخلت كدعم لسكنا للتطوير',
          'بموافقة الشركة، 14 دقيقة',
          'أمس 5:20 م',
          'دعم',
        ),
        ('وقفت حساب دار مصر', 'فاتورة متأخرة 21 يوم', 'أمس 9:05 ص', 'إيقاف'),
      ];

  @override
  Widget build(BuildContext context) {
    return ConsoleShell(
      title: 'نظرة عامة',
      subtitle: 'حالة المنصة كلها النهارده: الشركات والاشتراكات والإيراد.',
      activeNav: const <String>['نظرة عامة'],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: _Kpi(
                  value: '38',
                  label: 'شركة مشتركة',
                  hint: '29 مدفوعة و9 تجربة',
                  highlight: true,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: _Kpi(
                  value: '98,500 ج',
                  label: 'إيراد الشهر',
                  hint: 'من 29 اشتراك',
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: _Kpi(
                  value: '9',
                  label: 'في فترة التجربة',
                  hint: '3 منهم بيخلصوا الأسبوع ده',
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: _Kpi(
                  value: '412',
                  label: 'مستخدم على المنصة',
                  hint: '57 رقم واتساب',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(
                  flex: 3,
                  child: _Panel(
                    title: 'الشركات الجديدة كل شهر',
                    action: 'آخر 6 شهور',
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        for (final (String, double) month in _growth)
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: <Widget>[
                                Text(
                                  '${(month.$2 * 9).round()}',
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 10.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  height: 230 * month.$2,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: month.$2 == 1
                                        ? AppColors.primary
                                        : AppColors.mintTint,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(8),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  month.$1,
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 10.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: _Panel(
                    title: 'توزيع الباقات',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        for (final (String, int, double) plan in _plans) ...[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  plan.$1,
                                  style: AppTypography.captionStrong.copyWith(
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              Text(
                                '${plan.$2} شركة',
                                style: AppTypography.caption.copyWith(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: plan.$3,
                              minHeight: 8,
                              backgroundColor: AppColors.progressTrack,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.accent,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],
                        const SizedBox(height: 6),
                        Text(
                          '29 شركة مدفوعة من 38',
                          style: AppTypography.caption.copyWith(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _Panel(
            title: 'آخر عمليات على المنصة',
            action: 'كل العمليات',
            child: Column(
              children: <Widget>[
                for (int i = 0; i < _log.length; i++) ...<Widget>[
                  if (i != 0) Divider(height: 18, color: AppColors.divider),
                  Row(
                    children: <Widget>[
                      SizedBox(
                        width: 58,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: _Tag(label: _log[i].$4),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 4,
                        child: Text(
                          _log[i].$1,
                          style: AppTypography.captionStrong.copyWith(
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: Text(
                          _log[i].$2,
                          style: AppTypography.caption.copyWith(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 90,
                        child: Text(
                          _log[i].$3,
                          textAlign: TextAlign.left,
                          style: AppTypography.caption.copyWith(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.mintChip,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: AppTypography.caption.copyWith(
          fontSize: 10,
          color: AppColors.accent,
        ),
      ),
    );
  }
}

/// 2. الشركات + تفاصيل شركة
class ConsoleCompaniesMockup extends StatelessWidget {
  const ConsoleCompaniesMockup({super.key});

  static const List<(String, String, int, int, String, String)> _rows =
      <(String, String, int, int, String, String)>[
        ('سكنا للتطوير العقاري', 'النمو', 24, 6, 'نشطة', '1 ديسمبر'),
        ('دار مصر للاستثمار', 'الأساسية', 8, 2, 'تجربة', '—'),
        ('بيسان للعقارات', 'المؤسسات', 61, 11, 'نشطة', '1 ديسمبر'),
        ('التحية للتسويق', 'النمو', 15, 4, 'نشطة', '28 نوفمبر'),
        ('مدينة مصر للتطوير', 'الأساسية', 6, 1, 'موقوفة', '3 نوفمبر'),
        ('النخبة للاستثمار', 'النمو', 19, 5, 'نشطة', '1 ديسمبر'),
        ('رواد البناء', 'الأساسية', 4, 1, 'تجربة', '—'),
        ('أرض الخير للتطوير', 'المؤسسات', 58, 9, 'نشطة', '27 نوفمبر'),
        ('مصر الجديدة للعقارات', 'الأساسية', 7, 2, 'نشطة', '1 ديسمبر'),
      ];

  /// Limits per plan, so the table can flag a company that went over.
  static const Map<String, (int, int)> _limits = <String, (int, int)>{
    'الأساسية': (5, 1),
    'النمو': (40, 8),
    'المؤسسات': (150, 20),
  };

  static bool _overUsers((String, String, int, int, String, String) row) =>
      row.$3 > _limits[row.$2]!.$1;

  static bool _overNumbers((String, String, int, int, String, String) row) =>
      row.$4 > _limits[row.$2]!.$2;

  @override
  Widget build(BuildContext context) {
    return ConsoleShell(
      title: 'الشركات',
      subtitle: 'كل شركة مشتركة على المنصة: باقتها واستخدامها وحالتها.',
      activeNav: const <String>['الشركات'],
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            flex: 3,
            child: _Panel(
              title: 'الشركات المشتركة',
              action: '38 شركة',
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      for (final String filter in const <String>[
                        'كل الشركات',
                        'نشطة',
                        'تجربة',
                        'موقوفة',
                      ])
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: filter == 'كل الشركات'
                                  ? AppColors.primary
                                  : AppColors.background,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: filter == 'كل الشركات'
                                    ? AppColors.primary
                                    : AppColors.border,
                              ),
                            ),
                            child: Text(
                              filter,
                              style: AppTypography.caption.copyWith(
                                fontSize: 10.5,
                                color: filter == 'كل الشركات'
                                    ? AppColors.textOnPrimary
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _TableHead(
                    cells: const <String>[
                      'الشركة',
                      'الباقة',
                      'مستخدمين',
                      'أرقام',
                      'الحالة',
                      'آخر دفعة',
                    ],
                  ),
                  for (int i = 0; i < _rows.length; i++) ...<Widget>[
                    Divider(height: 1, color: AppColors.divider),
                    Container(
                      color: i == 0
                          ? AppColors.mintTint.withValues(alpha: 0.5)
                          : null,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            flex: 4,
                            child: Text(
                              _rows[i].$1,
                              style: AppTypography.captionStrong.copyWith(
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              _rows[i].$2,
                              style: AppTypography.caption.copyWith(
                                fontSize: 11.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              '${_rows[i].$3}',
                              style: AppTypography.caption.copyWith(
                                fontSize: 11.5,
                                color: _overUsers(_rows[i])
                                    ? AppColors.sandText
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              '${_rows[i].$4}',
                              style: AppTypography.caption.copyWith(
                                fontSize: 11.5,
                                color: _overNumbers(_rows[i])
                                    ? AppColors.sandText
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  _StatusChip(label: _rows[i].$5),
                                  if (_overUsers(_rows[i]) ||
                                      _overNumbers(_rows[i])) ...<Widget>[
                                    const SizedBox(height: 4),
                                    const _OverChip(),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              _rows[i].$6,
                              style: AppTypography.caption.copyWith(
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      '9 من 38 شركة في الصفحة دي · 5 صفحات',
                      style: AppTypography.caption.copyWith(
                        fontSize: 10.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            flex: 2,
            child: _Panel(
              title: 'تفاصيل سكنا للتطوير العقاري',
              action: 'مفعّلة',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const _DetailRow(label: 'المجال', value: 'عقارات'),
                  const _DetailRow(label: 'الباقة', value: 'النمو'),
                  const _UsageBar(
                    label: 'المستخدمين',
                    value: '24 من 40',
                    fill: 0.6,
                  ),
                  const _UsageBar(
                    label: 'أرقام واتساب',
                    value: '6 من 8',
                    fill: 0.75,
                  ),
                  const _DetailRow(
                    label: 'الاشتراك',
                    value: 'مدفوع لحد 1 يناير',
                  ),
                  const SizedBox(height: 16),
                  const _OutlineButton(label: 'تغيير الباقة', filled: true),
                  const SizedBox(height: 8),
                  const _OutlineButton(label: 'مد فترة التجربة'),
                  const SizedBox(height: 8),
                  const _OutlineButton(label: 'دخول كدعم'),
                  const SizedBox(height: 6),
                  Text(
                    'بموافقة الشركة وبيتسجل في سجل العمليات.',
                    style: AppTypography.caption.copyWith(
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const _OutlineButton(label: 'إيقاف الحساب'),
                  const SizedBox(height: 12),
                  Divider(color: AppColors.divider),
                  const SizedBox(height: 8),
                  Text(
                    'سجل الشركة',
                    style: AppTypography.captionStrong.copyWith(fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  _HistoryLine(text: 'غيّرت الباقة من الأساسية للنمو'),
                  _HistoryLine(text: 'مديت التجربة 14 يوم'),
                  _HistoryLine(text: 'دخلت كدعم 3 مرات الشهر ده'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverChip extends StatelessWidget {
  const _OverChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.sandChip,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.sandText.withValues(alpha: 0.35)),
      ),
      child: Text(
        'عدّت الحد',
        style: AppTypography.caption.copyWith(
          fontSize: 9.5,
          color: AppColors.sandText,
        ),
      ),
    );
  }
}

class _TableHead extends StatelessWidget {
  const _TableHead({required this.cells});

  final List<String> cells;

  @override
  Widget build(BuildContext context) {
    const List<int> flex = <int>[4, 2, 2, 2, 3, 2];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < cells.length; i++)
            Expanded(
              flex: flex[i],
              child: Text(
                cells[i],
                style: AppTypography.caption.copyWith(
                  fontSize: 10.5,
                  color: AppColors.textMuted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final bool active = label == 'نشطة';
    final bool trial = label == 'تجربة';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: active
            ? AppColors.mintChip
            : trial
            ? AppColors.sandChip
            : AppColors.neutralTint,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: AppTypography.caption.copyWith(
          fontSize: 10,
          color: active
              ? AppColors.accent
              : trial
              ? AppColors.sandText
              : AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _UsageBar extends StatelessWidget {
  const _UsageBar({
    required this.label,
    required this.value,
    required this.fill,
  });

  final String label;
  final String value;
  final double fill;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                label,
                style: AppTypography.caption.copyWith(
                  fontSize: 11.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                value,
                style: AppTypography.captionStrong.copyWith(fontSize: 11.5),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: fill,
              minHeight: 7,
              backgroundColor: AppColors.progressTrack,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: <Widget>[
          Text(
            label,
            style: AppTypography.caption.copyWith(
              fontSize: 11.5,
              color: AppColors.textSecondary,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: AppTypography.captionStrong.copyWith(fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}

class _HistoryLine extends StatelessWidget {
  const _HistoryLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: <Widget>[
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.accent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTypography.caption.copyWith(
                fontSize: 10.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 3. الباقات والأسعار
class ConsolePlansMockup extends StatelessWidget {
  const ConsolePlansMockup({super.key});

  @override
  Widget build(BuildContext context) {
    return ConsoleShell(
      title: 'الباقات والأسعار',
      subtitle: 'أنت اللي بتحدد السعر والحدود والمميزات، والتعديل بيتطبق على الاشتراكات الجديدة.',
      activeNav: const <String>['الباقات'],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: const <Widget>[
                Expanded(
                  child: _PlanCard(
                    name: 'الأساسية',
                    price: '1,500',
                    companies: '12 شركة',
                    users: '5',
                    numbers: '1',
                    messages: '2,000',
                    features: <String>[
                      'متابعة العملاء والمراحل',
                      'صندوق رسايل واتساب',
                      'تقارير أساسية',
                    ],
                    mutedFeatures: <String>['الرد التلقائي', 'توزيع تلقائي'],
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _PlanCard(
                    name: 'النمو',
                    price: '3,500',
                    companies: '11 شركة',
                    users: '40',
                    numbers: '8',
                    messages: '20,000',
                    highlight: true,
                    features: <String>[
                      'كل حاجة في الأساسية',
                      'الرد التلقائي ومساعد السيلز',
                      'توزيع تلقائي وأهداف',
                      'تقارير كاملة',
                    ],
                    mutedFeatures: <String>['أكثر من فرع'],
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _PlanCard(
                    name: 'المؤسسات',
                    price: '7,000',
                    companies: '6 شركات',
                    users: '150',
                    numbers: '20',
                    messages: '100,000',
                    features: <String>[
                      'كل حاجة في النمو',
                      'أكثر من فرع',
                      'صلاحيات مخصصة',
                      'مدير حساب',
                    ],
                    mutedFeatures: <String>[],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _Panel(
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: AppColors.accent,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'أي تعديل في السعر أو الحدود بيتطبق على الاشتراكات الجديدة. الشركات الحالية بتكمل بسعرها لحد التجديد، والتجديد بياخد السعر الجديد.',
                    style: AppTypography.caption.copyWith(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const _OutlineButton(label: 'حفظ التعديلات', filled: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.name,
    required this.price,
    required this.companies,
    required this.users,
    required this.numbers,
    required this.messages,
    required this.features,
    required this.mutedFeatures,
    this.highlight = false,
  });

  final String name;
  final String price;
  final String companies;
  final String users;
  final String numbers;
  final String messages;
  final List<String> features;
  final List<String> mutedFeatures;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: highlight ? AppColors.primary : AppColors.divider,
          width: highlight ? 1.6 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  name,
                  style: AppTypography.sectionTitle.copyWith(fontSize: 15),
                ),
              ),
              if (highlight)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'الأكتر طلبًا',
                    style: AppTypography.caption.copyWith(
                      fontSize: 9.5,
                      color: AppColors.textOnPrimary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            companies,
            style: AppTypography.caption.copyWith(
              fontSize: 10.5,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'السعر الشهري',
                    style: AppTypography.caption.copyWith(
                      fontSize: 10.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Text(
                  price,
                  style: AppTypography.metricSmall.copyWith(fontSize: 16),
                ),
                const SizedBox(width: 4),
                Text(
                  'ج',
                  style: AppTypography.caption.copyWith(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(Icons.edit_outlined, size: 14, color: AppColors.accent),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _LimitRow(label: 'مستخدمين', value: users),
          _LimitRow(label: 'أرقام واتساب', value: numbers),
          _LimitRow(label: 'رسايل شهريًا', value: messages),
          const SizedBox(height: 10),
          Divider(color: AppColors.divider),
          const SizedBox(height: 10),
          for (final String feature in features)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.check_circle_rounded,
                    size: 14,
                    color: AppColors.accent,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      feature,
                      style: AppTypography.caption.copyWith(fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          for (final String feature in mutedFeatures)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.remove_circle_outline_rounded,
                    size: 14,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      feature,
                      style: AppTypography.caption.copyWith(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 10),
          const _OutlineButton(label: 'تعديل المميزات'),
        ],
      ),
    );
  }
}

class _LimitRow extends StatelessWidget {
  const _LimitRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: <Widget>[
          Text(
            label,
            style: AppTypography.caption.copyWith(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: AppTypography.captionStrong.copyWith(fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}
