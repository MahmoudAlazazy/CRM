import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_scope.dart';
import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_page_header.dart';
import '../domain/audit_row.dart';

/// Guide screen: سجل المراجعة — who changed what in the settings, and when.
class SettingsAuditScreen extends StatefulWidget {
  const SettingsAuditScreen({super.key});

  @override
  State<SettingsAuditScreen> createState() => _SettingsAuditScreenState();
}

class _SettingsAuditScreenState extends State<SettingsAuditScreen> {
  Future<List<AuditRow>>? _entries;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _entries ??= AppScope.of(context).loadAudit?.call() ??
        Future<List<AuditRow>>.value(const <AuditRow>[]);
  }

  static const List<(String, String, String, String)> _demoEntries =
      <(String, String, String, String)>[
        (
          'سارة علي',
          'غيّرت قاعدة توزيع المحادثات',
          'من التناوب لفريق أ إلى التوزيع بالأوزان',
          'النهارده 2:40 م',
        ),
        (
          'محمود محمد',
          'دعا موظف جديد',
          'كريم فؤاد — سيلز في فريق ب',
          'النهارده 11:15 ص',
        ),
        ('أحمد حسن', 'صدّر قائمة العملاء', '412 عميل', 'امبارح 5:20 م'),
        (
          'محمود محمد',
          'غيّر صلاحية',
          'مدير الفريق بقى يقدر يبعت رسائل جماعية',
          'امبارح 10:05 ص',
        ),
        (
          'سارة علي',
          'عدّلت مرحلة',
          'اسم "معاينة" اتغير لـ"زيارة وحدة"',
          '12 نوفمبر 4:30 م',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.settingsAudit,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.settingsBarTitle,
            eyebrow: AppStrings.settingsEyebrow,
            headline: AppStrings.settingsAudit,
            description: AppStrings.settingsAuditBody,
            leadingIcon: Icons.chevron_left_rounded,
            onLeading: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.sm,
                  AppSpacing.page,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    FutureBuilder<List<AuditRow>>(
                      future: _entries,
                      builder: (BuildContext context, AsyncSnapshot<List<AuditRow>> snapshot) {
                        final List<AuditRow> rows = snapshot.data ?? const <AuditRow>[];
                        if (snapshot.connectionState != ConnectionState.done) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        if (rows.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 18),
                            child: Center(child: Text('مفيش تغييرات متسجلة لسه.')),
                          );
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                    for (final AuditRow entry in rows)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: AppCard(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      entry.actor,
                                      style: AppTypography.captionStrong
                                          .copyWith(fontSize: 12),
                                    ),
                                  ),
                                  Text(
                                    entry.when,
                                    style: AppTypography.caption.copyWith(
                                      fontSize: 9.5,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                entry.what,
                                style: AppTypography.caption.copyWith(
                                  fontSize: 11,
                                ),
                              ),
                              if (entry.detail.isNotEmpty) ...<Widget>[
                                const SizedBox(height: 2),
                                Text(
                                  entry.detail,
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 10,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
