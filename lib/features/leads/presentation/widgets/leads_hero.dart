import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/building_pattern.dart';

/// Green block under the leads top bar.
class LeadsHero extends StatelessWidget {
  const LeadsHero({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.primary,
        borderRadius: AppRadius.headerBottom,
      ),
      child: Stack(
        children: <Widget>[
          const Positioned(
            left: 0,
            bottom: 0,
            child: BuildingPattern(size: Size(186, 104)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.sm,
              AppSpacing.page,
              26,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  AppStrings.leadsEyebrow,
                  textAlign: TextAlign.start,
                  style: AppTypography.eyebrow.copyWith(fontSize: 11),
                ),
                const SizedBox(height: 2),
                const Text(
                  AppStrings.leadsHeadline,
                  textAlign: TextAlign.start,
                  style: AppTypography.heroTitle,
                ),
                const SizedBox(height: 2),
                const Text(
                  AppStrings.leadsSubtitle,
                  textAlign: TextAlign.start,
                  style: AppTypography.bodyOnPrimary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
