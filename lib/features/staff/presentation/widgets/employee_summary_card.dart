import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_status_chip.dart';
import '../../domain/employee_profile.dart';
import '../staff_presence_style.dart';

/// Name, role, presence and last login, as a white card on the page.
class EmployeeSummaryCard extends StatelessWidget {
  const EmployeeSummaryCard({required this.profile, super.key});

  final EmployeeProfile profile;

  @override
  Widget build(BuildContext context) {
    final PresenceStyle presence = PresenceStyle.of(profile.presence);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              AppInitialAvatar(
                initial: profile.name.substring(0, 1),
                background: AppColors.mintTint,
                foreground: AppColors.secondary,
                size: 42,
                radius: 13,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      profile.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.cardTitle,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      '${profile.role} · ${profile.team}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              AppStatusChip(
                label: presence.label,
                background: presence.background,
                foreground: presence.foreground,
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(height: 1),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Text(
                AppStrings.staffLastLogin,
                style: AppTypography.caption.copyWith(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                profile.lastLogin,
                style: AppTypography.captionStrong.copyWith(fontSize: 11.5),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
