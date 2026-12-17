import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/app_card.dart';

/// Seats used by the team so far.
class TeamSeatsCard extends StatelessWidget {
  const TeamSeatsCard({required this.used, super.key});

  final int used;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.mint,
      shadows: AppShadows.none,
      border: Border.all(color: AppColors.mintChip),
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Row(
        children: <Widget>[
          Container(
            height: 38,
            width: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.mintTint,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.people_alt_outlined,
              size: 19,
              color: AppColors.secondary,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  AppStrings.teamSeatsTitle,
                  style: AppTypography.bodyStrong.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  AppStrings.teamSeatsSubtitle,
                  style: AppTypography.caption.copyWith(fontSize: 10.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                '${ArabicDigits.of(used)} ${AppStrings.teamSeatsUsedSuffix}',
                style: AppTypography.cardTitle.copyWith(fontSize: 13.5),
              ),
              const SizedBox(height: 2),
              Text(
                AppStrings.teamSeatsTotal,
                style: AppTypography.caption.copyWith(fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
