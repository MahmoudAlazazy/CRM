import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_info_panel.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../data/mock_ai_data.dart';
import '../domain/ai_models.dart';

/// Guide screen: استخدام الذكاء الاصطناعي — this month's figures.
class AiUsageScreen extends StatelessWidget {
  const AiUsageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.aiUsage,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppTopBar(
              title: AppStrings.aiUsageTitle,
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
                      AppStrings.aiUsageBody,
                      style: AppTypography.caption.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _FigureCard(
                            figure: MockAiData.figures[0],
                            highlight: true,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: _FigureCard(
                            figure: MockAiData.figures[1],
                            highlight: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _FigureCard(figure: MockAiData.figures[2]),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: _FigureCard(figure: MockAiData.figures[3]),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(
                            AppStrings.aiUsageFunnel,
                            style: AppTypography.captionStrong.copyWith(
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _FunnelRow(
                            label: AppStrings.aiUsageStarted,
                            value: '1,284',
                            fraction: 1,
                          ),
                          const SizedBox(height: 8),
                          _FunnelRow(
                            label: AppStrings.aiUsageQualified,
                            value: '410',
                            fraction: 0.32,
                          ),
                          const SizedBox(height: 8),
                          _FunnelRow(
                            label: AppStrings.aiUsageHanded,
                            value: '96',
                            fraction: 0.075,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const AppInfoPanel(
                      icon: Icons.shield_outlined,
                      title: AppStrings.aiUsageLogged,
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

class _FigureCard extends StatelessWidget {
  const _FigureCard({required this.figure, this.highlight = false});

  final UsageFigure figure;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            figure.value,
            style: AppTypography.metric.copyWith(
              fontSize: 22,
              color: highlight ? AppColors.accent : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            figure.label,
            style: AppTypography.captionStrong.copyWith(fontSize: 11),
          ),
          Text(
            figure.hint,
            style: AppTypography.caption.copyWith(
              fontSize: 9.5,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _FunnelRow extends StatelessWidget {
  const _FunnelRow({
    required this.label,
    required this.value,
    required this.fraction,
  });

  final String label;
  final String value;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                style: AppTypography.caption.copyWith(fontSize: 11),
              ),
            ),
            Text(
              value,
              style: AppTypography.captionStrong.copyWith(fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 6,
            backgroundColor: AppColors.progressTrack,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.accent),
          ),
        ),
      ],
    );
  }
}
