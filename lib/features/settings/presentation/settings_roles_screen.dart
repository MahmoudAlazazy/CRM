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
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/app_text_prompt.dart';

/// Guide screen: الأدوار والصلاحيات — who may do what, as a grid.
class SettingsRolesScreen extends StatefulWidget {
  const SettingsRolesScreen({super.key});

  @override
  State<SettingsRolesScreen> createState() => _SettingsRolesScreenState();
}

class _SettingsRolesScreenState extends State<SettingsRolesScreen> {
  static const List<String> _roles = <String>[
    'صاحب الشركة',
    'المدير',
    'مدير الفريق',
    'السيلز',
  ];

  static const List<(String, List<bool>)> _permissions = <(String, List<bool>)>[
    ('يشوف كل العملاء', <bool>[true, true, false, false]),
    ('يشوف عملاء فريقه', <bool>[true, true, true, false]),
    ('يشوف عملائه بس', <bool>[false, false, false, true]),
    ('يشوف رقم العميل', <bool>[true, true, true, true]),
    ('يصدّر العملاء', <bool>[true, true, false, false]),
    ('يمسح عميل', <bool>[true, false, false, false]),
    ('يبعت رسائل جماعية', <bool>[true, true, false, false]),
  ];

  late final List<List<bool>> _values = <List<bool>>[
    for (final (String, List<bool>) row in _permissions) List<bool>.of(row.$2),
  ];

  Future<void> _addRole(BuildContext context) async {
    final Future<void> Function(String, String?)? createRole =
        AppScope.of(context).createRole;
    if (createRole == null) {
      return;
    }
    final Map<String, String>? values = await askForValues(
      context,
      title: AppStrings.settingsNewRole,
      labels: <String>['اسم الدور', 'الوصف'],
      hints: <String>['مثال: مدير تسويق', 'اختياري'],
    );
    if (values == null || (values['اسم الدور'] ?? '').isEmpty) {
      return;
    }
    try {
      await createRole(values['اسم الدور']!, values['الوصف']);
      if (!context.mounted) return;
      setState(() {
        _roles.add(values['اسم الدور']!);
        for (final List<bool> row in _values) {
          row.add(false);
        }
      });
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مقدرناش نحفظ الدور دلوقتي. جرّب تاني.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.settingsRoles,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.settingsBarTitle,
            eyebrow: AppStrings.settingsEyebrow,
            headline: AppStrings.settingsRoles,
            description: AppStrings.settingsRolesBody,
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
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              const Spacer(),
                              for (final String role in _roles)
                                SizedBox(
                                  width: 62,
                                  child: Text(
                                    role,
                                    textAlign: TextAlign.center,
                                    style: AppTypography.caption.copyWith(
                                      fontSize: 9.5,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          for (int i = 0; i < _permissions.length; i++) ...[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    _permissions[i].$1,
                                    style: AppTypography.caption.copyWith(
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                                for (int j = 0; j < _roles.length; j++)
                                  SizedBox(
                                    width: 62,
                                    child: GestureDetector(
                                      // حزمة صاحب الشركة ثابتة: العمود للعرض بس.
                                      onTap: j == 0
                                          ? null
                                          : () => setState(
                                              () => _values[i][j] =
                                                  !_values[i][j],
                                            ),
                                      child: Icon(
                                        _values[i][j]
                                            ? Icons.check_circle_rounded
                                            : Icons
                                                  .radio_button_unchecked_rounded,
                                        size: 17,
                                        color: _values[i][j]
                                            ? AppColors.accent
                                            : AppColors.progressTrack,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppOutlinedButton(
                      label: AppStrings.settingsNewRole,
                      icon: Icons.add_rounded,
                      onPressed: () => _addRole(context),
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
