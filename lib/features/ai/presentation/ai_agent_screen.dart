import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_info_panel.dart';
import '../../../core/widgets/app_status_chip.dart';
import '../../../core/widgets/app_switch_row.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../data/mock_ai_data.dart';

/// Guide screen: الرد الآلي — when it answers, what it asks, and a live trial.
class AiAgentScreen extends StatefulWidget {
  const AiAgentScreen({super.key});

  @override
  State<AiAgentScreen> createState() => _AiAgentScreenState();
}

class _AiAgentScreenState extends State<AiAgentScreen> {
  bool _enabled = true;
  final List<bool> _triggers = <bool>[true, true, false];
  int _step = 1;

  @override
  Widget build(BuildContext context) {
    final List<(String, bool)> lines = <(String, bool)>[
      for (int i = 0; i < _step; i++) ...MockAiData.trialSteps[i],
    ];

    return PermissionGate(
      screen: AppScreen.aiAgent,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppTopBar(
              title: AppStrings.aiAgentTitle,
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
                      AppStrings.aiAgentBody,
                      style: AppTypography.caption.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: AppSwitchRow(
                        label: AppStrings.aiAgentSwitch,
                        subtitle: AppStrings.aiAgentSwitchHint,
                        value: _enabled,
                        onChanged: (bool value) =>
                            setState(() => _enabled = value),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(
                            AppStrings.aiAgentWhen,
                            style: AppTypography.captionStrong.copyWith(
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppStrings.aiAgentWhenHint,
                            style: AppTypography.caption.copyWith(
                              fontSize: 10.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                          for (
                            int i = 0;
                            i < MockAiData.triggers.length;
                            i++
                          ) ...<Widget>[
                            const SizedBox(height: 10),
                            AppSwitchRow(
                              label: MockAiData.triggers[i],
                              value: _triggers[i],
                              onChanged: (bool value) =>
                                  setState(() => _triggers[i] = value),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(
                            AppStrings.aiAgentQuestions,
                            style: AppTypography.captionStrong.copyWith(
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: <Widget>[
                              for (final String question
                                  in MockAiData.qualificationQuestions)
                                AppStatusChip(
                                  label: question,
                                  background: AppColors.mintTint,
                                  foreground: AppColors.accent,
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            AppStrings.aiAgentQuestionsHint,
                            style: AppTypography.caption.copyWith(
                              fontSize: 10.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(
                            AppStrings.aiAgentHandoff,
                            style: AppTypography.captionStrong.copyWith(
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppStrings.aiAgentHandoffHint,
                            style: AppTypography.caption.copyWith(
                              fontSize: 10.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  AppStrings.aiAgentTrial,
                                  style: AppTypography.captionStrong.copyWith(
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              Text(
                                AppStrings.aiAgentTrialStep(_step),
                                style: AppTypography.caption.copyWith(
                                  fontSize: 10,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          for (final (String text, bool fromAgent) in lines)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Align(
                                alignment: fromAgent
                                    ? AlignmentDirectional.centerStart
                                    : AlignmentDirectional.centerEnd,
                                child: Container(
                                  constraints: const BoxConstraints(
                                    maxWidth: 240,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: fromAgent
                                        ? AppColors.mintTint
                                        : AppColors.neutralTint,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    text,
                                    style: AppTypography.caption.copyWith(
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(height: 4),
                          AppOutlinedButton(
                            label: AppStrings.aiAgentNext,
                            icon: Icons.play_arrow_rounded,
                            onPressed: _step < MockAiData.trialSteps.length
                                ? () => setState(() => _step++)
                                : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const AppInfoPanel(
                      icon: Icons.info_outline_rounded,
                      title: AppStrings.aiAgentLogged,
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
