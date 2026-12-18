import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_scope.dart';
import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_status_chip.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/app_text_prompt.dart';
import '../../staff/presentation/employee_profile_screen.dart';

/// Guide screen: الموظفين — every user, their role, team and state.
class SettingsStaffScreen extends StatelessWidget {
  const SettingsStaffScreen({super.key});

  static const List<(String, String, String, String, String)> _staff =
      <(String, String, String, String, String)>[
        ('محمود محمد', 'صاحب الشركة', 'الإدارة', 'نشط', 'دلوقتي'),
        ('سارة علي', 'مدير', 'الإدارة', 'نشط', 'من 5 دقايق'),
        ('أحمد حسن', 'مدير فريق', 'فريق أ', 'نشط', 'من ساعة'),
        ('منى إبراهيم', 'سيلز', 'فريق أ', 'نشط', 'من 20 دقيقة'),
        ('كريم فؤاد', 'سيلز', 'فريق ب', 'دعوة مبعوتة', 'لسه مادخلش'),
        ('هدى سمير', 'مساعد', 'فريق ب', 'موقوف', 'من 3 أيام'),
      ];

  Future<void> _invite(BuildContext context) async {
    final Future<void> Function(String, String)? inviteStaff =
        AppScope.of(context).inviteStaff;
    if (inviteStaff == null) {
      return;
    }
    final Map<String, String>? values = await askForValues(
      context,
      title: AppStrings.settingsInviteStaff,
      labels: <String>['بريد الموظف', 'الدور'],
      hints: <String>['name@company.com', 'sales'],
      confirmLabel: 'ابعت الدعوة',
    );
    if (values == null || (values['بريد الموظف'] ?? '').isEmpty) {
      return;
    }
    try {
      await inviteStaff(
        values['بريد الموظف']!,
        (values['الدور'] ?? '').trim().isEmpty ? 'sales' : values['الدور']!,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اتبعتت الدعوة على بريده.')),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مقدرناش نبعت الدعوة دلوقتي. جرّب تاني.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.settingsStaff,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.settingsBarTitle,
            eyebrow: AppStrings.settingsEyebrow,
            headline: AppStrings.settingsStaff,
            description: AppStrings.settingsStaffBody,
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
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: AppPrimaryButton(
                            label: AppStrings.settingsInviteStaff,
                            icon: Icons.person_add_alt_rounded,
                            onPressed: () => _invite(context),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: AppOutlinedButton(
                            label: AppStrings.settingsTeams,
                            icon: Icons.groups_outlined,
                            onPressed: () => showDialog<void>(
                              context: context,
                              builder: (BuildContext dialogContext) => AlertDialog(
                                title: const Text(AppStrings.settingsTeams),
                                content: const Text(
                                  'الفرق (مجموعات مندوبين تحت مدير واحد) محتاجة جدول teams '
                                  'وعضويات مرتبطة بيه، ولسه مش موجودة على السيرفر. '
                                  'الأدوار والصلاحيات شغالة من «الأدوار والصلاحيات»، والدعوات من «ادعُ موظف».',
                                ),
                                actions: <Widget>[
                                  TextButton(
                                    onPressed: () => Navigator.of(dialogContext).pop(),
                                    child: const Text('تمام'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 2,
                      ),
                      child: Column(
                        children: <Widget>[
                          for (int i = 0; i < _staff.length; i++) ...<Widget>[
                            _StaffRow(member: _staff[i]),
                            if (i != _staff.length - 1)
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: AppColors.divider,
                              ),
                          ],
                        ],
                      ),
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

class _StaffRow extends StatelessWidget {
  const _StaffRow({required this.member});

  final (String, String, String, String, String) member;

  @override
  Widget build(BuildContext context) {
    final bool active = member.$4 == 'نشط';
    final bool invited = member.$4 == 'دعوة مبعوتة';

    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const EmployeeProfileScreen()),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: <Widget>[
            Container(
              height: 34,
              width: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.mintTint,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                member.$1.characters.first,
                style: AppTypography.captionStrong.copyWith(
                  fontSize: 13,
                  color: AppColors.accent,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    member.$1,
                    style: AppTypography.captionStrong.copyWith(fontSize: 12),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${member.$2} · ${member.$3} · ${member.$5}',
                    style: AppTypography.caption.copyWith(
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            AppStatusChip(
              label: member.$4,
              background: active
                  ? AppColors.mintChip
                  : invited
                  ? AppColors.blueTint
                  : AppColors.neutralTint,
              foreground: active
                  ? AppColors.accent
                  : invited
                  ? AppColors.blueText
                  : AppColors.textMuted,
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_left_rounded,
              size: 16,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
