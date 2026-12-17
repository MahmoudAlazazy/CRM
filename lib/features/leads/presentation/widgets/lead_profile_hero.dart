import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../../../core/widgets/building_pattern.dart';
import '../../domain/lead_profile.dart';
import '../lead_stage_style.dart';

/// Green header of the lead profile: status, name, source and avatar.
class LeadProfileHero extends StatelessWidget {
  const LeadProfileHero({required this.profile, super.key});

  final LeadProfile profile;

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
            child: BuildingPattern(size: Size(190, 108)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.xs,
              AppSpacing.page,
              23,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      AppStatusChip(
                        label: profile.lead.stage.label,
                        background: AppColors.headerChip,
                        foreground: AppColors.mint,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        profile.lead.name,
                        textAlign: TextAlign.start,
                        style: AppTypography.heroTitle.copyWith(fontSize: 24),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        profile.heroSubtitle,
                        textAlign: TextAlign.start,
                        style: AppTypography.bodyOnPrimary.copyWith(
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                AppInitialAvatar(
                  initial: profile.lead.initial,
                  background: profile.lead.stage.avatarBackground,
                  foreground: profile.lead.stage.avatarForeground,
                  size: AppSpacing.heroAvatarSize,
                  radius: 18,
                  border: Border.all(
                    color: AppColors.textOnPrimary.withValues(alpha: 0.35),
                    width: 1.5,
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
