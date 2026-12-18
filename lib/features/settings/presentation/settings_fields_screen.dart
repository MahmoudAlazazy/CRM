import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/di/app_scope.dart';
import '../../../core/widgets/app_text_prompt.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_status_chip.dart';
import '../../../core/widgets/app_page_header.dart';

/// Guide screen: الحقول المخصصة — extra data recorded for every customer.
class SettingsFieldsScreen extends StatelessWidget {
  const SettingsFieldsScreen({super.key});

  static const List<(String, String, String, bool)> _fields =
      <(String, String, String, bool)>[
        ('الميزانية', 'رقم', '', true),
        ('المنطقة', 'قائمة', 'التجمع، الشيخ زايد، المعادي', true),
        ('نوع الوحدة', 'قائمة', 'شقة، فيلا، مكتب', false),
        ('طريقة الدفع', 'قائمة', 'كاش، تقسيط', true),
        ('الغرض', 'قائمة', 'سكن، استثمار', false),
        ('ميعاد المتابعة', 'تاريخ', '', false),
      ];

  Future<void> _addField(BuildContext context) async {
    final Future<void> Function(String)? createField =
        AppScope.of(context).createField;
    if (createField == null) {
      return;
    }
    final Map<String, String>? values = await askForValues(
      context,
      title: AppStrings.settingsNewField,
      labels: <String>['اسم الحقل'],
      hints: <String>['مثال: الميزانية'],
    );
    if (values == null || (values['اسم الحقل'] ?? '').isEmpty) {
      return;
    }
    try {
      await createField(values['اسم الحقل']!);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اتضاف الحقل.')),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مقدرناش نضيف الحقل دلوقتي.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.settingsFields,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.settingsBarTitle,
            eyebrow: AppStrings.settingsEyebrow,
            headline: AppStrings.settingsFields,
            description: AppStrings.settingsFieldsBody,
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
                    AppPrimaryButton(
                      label: AppStrings.settingsNewField,
                      icon: Icons.add_rounded,
                      onPressed: () => _addField(context),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    for (final (String, String, String, bool) field in _fields)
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
                                      field.$1,
                                      style: AppTypography.captionStrong
                                          .copyWith(fontSize: 12),
                                    ),
                                  ),
                                  if (field.$4)
                                    AppStatusChip(
                                      label: AppStrings.settingsFieldRequired,
                                      background: AppColors.sandChip,
                                      foreground: AppColors.sandText,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: <Widget>[
                                  Text(
                                    AppStrings.settingsFieldType,
                                    style: AppTypography.caption.copyWith(
                                      fontSize: 10.5,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    field.$2,
                                    style: AppTypography.captionStrong.copyWith(
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                              if (field.$3.isNotEmpty) ...<Widget>[
                                const SizedBox(height: 4),
                                Text(
                                  field.$3,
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
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
