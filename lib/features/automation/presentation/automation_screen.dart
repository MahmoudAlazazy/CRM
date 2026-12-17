import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_status_chip.dart';
import '../../../core/widgets/app_switch_row.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../data/mock_workflow_data.dart';
import '../domain/workflow.dart';

/// Guide screen: الأوتوميشن — the rules, the selected rule's steps and the
/// building blocks a rule is made of.
class AutomationScreen extends StatefulWidget {
  const AutomationScreen({super.key});

  @override
  State<AutomationScreen> createState() => _AutomationScreenState();
}

class _AutomationScreenState extends State<AutomationScreen> {
  int _selected = 0;
  late final List<bool> _enabled = <bool>[
    for (final WorkflowRule rule in MockWorkflowData.rules) rule.enabled,
  ];

  @override
  Widget build(BuildContext context) {
    final WorkflowRule rule = MockWorkflowData.rules[_selected];

    return PermissionGate(
      screen: AppScreen.automation,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppTopBar(
              title: AppStrings.automationTitle,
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
                    Text(
                      AppStrings.automationBody,
                      style: AppTypography.caption.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      AppStrings.automationRules,
                      style: AppTypography.sectionTitle.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      child: Column(
                        children: <Widget>[
                          for (
                            int i = 0;
                            i < MockWorkflowData.rules.length;
                            i++
                          ) ...<Widget>[
                            _RuleRow(
                              rule: MockWorkflowData.rules[i],
                              enabled: _enabled[i],
                              selected: i == _selected,
                              onChanged: (bool value) =>
                                  setState(() => _enabled[i] = value),
                              onTap: () => setState(() => _selected = i),
                            ),
                            if (i != MockWorkflowData.rules.length - 1)
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: AppColors.divider,
                              ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      AppStrings.automationSelectedRule(rule.name),
                      style: AppTypography.sectionTitle.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    for (final WorkflowStep step in rule.steps)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: AppCard(
                          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                          child: Row(
                            children: <Widget>[
                              AppStatusChip(
                                label: step.kind,
                                background: AppColors.mintTint,
                                foreground: AppColors.accent,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      step.title,
                                      style: AppTypography.captionStrong
                                          .copyWith(fontSize: 11.5),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      step.detail,
                                      style: AppTypography.caption.copyWith(
                                        fontSize: 10,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    AppOutlinedButton(
                      label: AppStrings.automationAddStep,
                      icon: Icons.add_rounded,
                      onPressed: () {},
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      AppStrings.automationTemplates,
                      style: AppTypography.sectionTitle.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    for (final String template in MockWorkflowData.templates)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: AppRadius.fieldBorder,
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  template,
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 11.5,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.add_circle_outline_rounded,
                                size: 16,
                                color: AppColors.accent,
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.sm),
                    _Blocks(
                      title: AppStrings.automationStarts,
                      items: MockWorkflowData.triggers,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _Blocks(
                      title: AppStrings.automationConditions,
                      items: MockWorkflowData.conditions,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _Blocks(
                      title: AppStrings.automationActions,
                      items: MockWorkflowData.actions,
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

class _RuleRow extends StatelessWidget {
  const _RuleRow({
    required this.rule,
    required this.enabled,
    required this.selected,
    required this.onChanged,
    required this.onTap,
  });

  final WorkflowRule rule;
  final bool enabled;
  final bool selected;
  final ValueChanged<bool> onChanged;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(
              color: selected ? AppColors.accent : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    rule.name,
                    style: AppTypography.captionStrong.copyWith(
                      fontSize: 12,
                      color: selected
                          ? AppColors.accent
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    AppStrings.automationRuns(rule.runs),
                    style: AppTypography.caption.copyWith(
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            AppSwitch(value: enabled, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

class _Blocks extends StatelessWidget {
  const _Blocks({required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            title,
            style: AppTypography.captionStrong.copyWith(fontSize: 11.5),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: <Widget>[
              for (final String item in items)
                AppStatusChip(
                  label: item,
                  background: AppColors.neutralTint,
                  foreground: AppColors.textSecondary,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
