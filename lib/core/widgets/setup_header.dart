import 'package:material_ui/material_ui.dart';

import '../strings/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_icon_button.dart';
import 'building_pattern.dart';

/// Green header used by every setup step: brand row, step progress and hero.
///
/// Steps share this instead of building a header of their own.
class SetupHeader extends StatelessWidget {
  const SetupHeader({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.step,
    this.stepTitle,
    this.onBack,
    this.topAction,
    this.badgeIcon,
    this.centered = false,
    super.key,
  });

  /// Number of steps in the setup flow.
  static const int totalSteps = 8;

  final String eyebrow;
  final String title;
  final String subtitle;

  /// 1-based step number; null hides the progress strip (first screen).
  final int? step;
  final String? stepTitle;
  final VoidCallback? onBack;

  /// Replaces the back button when the screen has no previous step.
  final Widget? topAction;

  /// Optional round icon above the title (the "ready" summary).
  final IconData? badgeIcon;

  /// Centers the hero copy (the "ready" summary).
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final double topInset = MediaQuery.paddingOf(context).top;

    return Container(
      color: AppColors.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.only(top: topInset),
            child: SizedBox(
              height: 48,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.page,
                ),
                child: Row(
                  children: <Widget>[
                    const Spacer(),
                    if (onBack != null)
                      AppIconButton(
                        icon: Icons.chevron_left_rounded,
                        onPressed: onBack,
                        size: 40,
                        background: Colors.transparent,
                        foreground: AppColors.textOnPrimary,
                        border: AppColors.headerChip,
                      )
                    else
                      ?topAction,
                  ],
                ),
              ),
            ),
          ),
          Container(height: 1, color: AppColors.headerDivider),
          if (step != null) _StepProgress(step: step!, title: stepTitle ?? ''),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.sm,
              AppSpacing.page,
              AppSpacing.lg,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                const PositionedDirectional(
                  start: -AppSpacing.page,
                  bottom: -AppSpacing.md,
                  child: Opacity(
                    opacity: 0.5,
                    child: BuildingPattern(size: Size(150, 84)),
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FractionallySizedBox(
                    widthFactor: centered ? 1 : 0.86,
                    child: _HeroCopy(
                      eyebrow: eyebrow,
                      title: title,
                      subtitle: subtitle,
                      badgeIcon: badgeIcon,
                      centered: centered,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    this.badgeIcon,
    this.centered = false,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final IconData? badgeIcon;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final CrossAxisAlignment alignment = centered
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start;
    final TextAlign textAlign = centered ? TextAlign.center : TextAlign.start;

    return Column(
      crossAxisAlignment: alignment,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (badgeIcon != null) ...<Widget>[
          Container(
            height: 42,
            width: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.headerChip,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(badgeIcon, size: 20, color: AppColors.textOnPrimary),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        Text(
          eyebrow,
          textAlign: textAlign,
          style: AppTypography.eyebrow.copyWith(fontSize: 11.5),
        ),
        const SizedBox(height: 2),
        Text(
          title,
          textAlign: textAlign,
          style: AppTypography.heroTitle.copyWith(fontSize: 25),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          textAlign: textAlign,
          style: AppTypography.bodyOnPrimary.copyWith(fontSize: 11.5),
        ),
      ],
    );
  }
}

class _StepProgress extends StatelessWidget {
  const _StepProgress({required this.step, required this.title});

  final int step;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.sm,
        AppSpacing.page,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                title,
                style: AppTypography.captionStrong.copyWith(
                  color: AppColors.textOnPrimary,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              Text(
                AppStrings.setupStepLabel(step, SetupHeader.totalSteps),
                style: AppTypography.caption.copyWith(
                  color: AppColors.textOnPrimaryMuted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: <Widget>[
              for (int index = 0; index < SetupHeader.totalSteps; index++)
                Expanded(
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      end: index == SetupHeader.totalSteps - 1 ? 0 : 4,
                    ),
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: index < step
                            ? AppColors.gold
                            : AppColors.headerSegment,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
