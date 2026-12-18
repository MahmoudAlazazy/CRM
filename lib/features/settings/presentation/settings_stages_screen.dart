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
import '../../../core/widgets/app_page_header.dart';

/// Guide screen: المراحل — the sales stages in order, with their colours.
class SettingsStagesScreen extends StatefulWidget {
  const SettingsStagesScreen({super.key});

  @override
  State<SettingsStagesScreen> createState() => _SettingsStagesScreenState();
}

class _SettingsStagesScreenState extends State<SettingsStagesScreen> {
  static final List<(String, Color)> _stages = <(String, Color)>[
    ('ليد جديد', AppColors.blueText),
    ('تم التواصل', AppColors.textSecondary),
    ('مؤهّل', AppColors.sandText),
    ('معاينة', AppColors.purpleText),
    ('تفاوض', AppColors.secondary),
    ('تم التعاقد', AppColors.accent),
  ];

  static const List<String> _lossReasons = <String>[
    'السعر عالي',
    'مش لاقي وحدة مناسبة',
    'اشترى من مكان تاني',
    'مش جاهز دلوقتي',
  ];

  Future<void> _addStage(BuildContext context) async {
    final Future<void> Function(String)? createStage =
        AppScope.of(context).createStage;
    if (createStage == null) {
      return;
    }
    final Map<String, String>? values = await askForValues(
      context,
      title: AppStrings.settingsNewStage,
      labels: <String>['اسم المرحلة'],
      hints: <String>['مثال: متابعة أولى'],
    );
    if (values == null || (values['اسم المرحلة'] ?? '').isEmpty) {
      return;
    }
    try {
      await createStage(values['اسم المرحلة']!);
      if (!context.mounted) return;
      setState(() => _stages.add((values['اسم المرحلة']!, AppColors.gold)));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مقدرناش نضيف المرحلة دلوقتي. جرّب تاني.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.settingsStages,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.settingsBarTitle,
            eyebrow: AppStrings.settingsEyebrow,
            headline: AppStrings.settingsStages,
            description: AppStrings.settingsStagesBody,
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
                      padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
                      child: Column(
                        children: <Widget>[
                          for (int i = 0; i < _stages.length; i++) ...<Widget>[
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              child: Row(
                                children: <Widget>[
                                  Icon(
                                    Icons.drag_indicator_rounded,
                                    size: 16,
                                    color: AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 6),
                                  SizedBox(
                                    width: 14,
                                    child: Text(
                                      '${i + 1}',
                                      style: AppTypography.caption.copyWith(
                                        fontSize: 10.5,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Expanded(
                                    child: Text(
                                      _stages[i].$1,
                                      style: AppTypography.captionStrong
                                          .copyWith(fontSize: 12),
                                    ),
                                  ),
                                  Container(
                                    height: 20,
                                    width: 20,
                                    decoration: BoxDecoration(
                                      color: _stages[i].$2,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: AppColors.border,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (i != _stages.length - 1)
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: AppColors.divider,
                              ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppOutlinedButton(
                      label: AppStrings.settingsNewStage,
                      icon: Icons.add_rounded,
                      onPressed: () => _addStage(context),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      AppStrings.settingsLossReasons,
                      style: AppTypography.sectionTitle.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: <Widget>[
                          for (final String reason in _lossReasons)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.neutralTint,
                                borderRadius: AppRadius.chipBorder,
                              ),
                              child: Text(
                                reason,
                                style: AppTypography.chip.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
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
