import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/app_card.dart';

/// Suggested customer stages for the chosen industry, numbered in order.
class StagesPreviewCard extends StatelessWidget {
  const StagesPreviewCard({required this.stages, super.key});

  final List<String> stages;

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = <Widget>[];
    for (int index = 0; index < stages.length; index += 2) {
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: Row(
            children: <Widget>[
              Expanded(
                child: _StageChip(number: index + 1, label: stages[index]),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: index + 1 < stages.length
                    ? _StageChip(number: index + 2, label: stages[index + 1])
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  AppStrings.stagesCardTitle,
                  style: AppTypography.cardTitle,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              ...rows,
              Text(
                AppStrings.stagesCardNote,
                style: AppTypography.caption.copyWith(fontSize: 10.5),
              ),
            ],
          ),
        ),
        PositionedDirectional(
          end: AppSpacing.md,
          top: -8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.sandTint,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              AppStrings.stagesCardBadge,
              style: AppTypography.chip.copyWith(
                fontSize: 10,
                color: AppColors.sandText,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StageChip extends StatelessWidget {
  const _StageChip({required this.number, required this.label});

  final int number;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.chip),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodyStrong.copyWith(fontSize: 11.5),
            ),
          ),
          const SizedBox(width: 6),
          Container(
            height: 20,
            width: 20,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.mintTint,
              shape: BoxShape.circle,
            ),
            child: Text(
              ArabicDigits.of(number),
              style: AppTypography.chip.copyWith(
                fontSize: 10,
                color: AppColors.secondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
