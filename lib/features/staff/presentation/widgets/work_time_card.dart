import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/employee_profile.dart';

/// Today's split between available, busy and break time.
class WorkTimeCard extends StatelessWidget {
  const WorkTimeCard({required this.profile, super.key});

  final EmployeeProfile profile;

  @override
  Widget build(BuildContext context) {
    final int total = profile.workedMinutes == 0 ? 1 : profile.workedMinutes;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                AppStrings.staffWorkTime,
                style: AppTypography.cardTitle.copyWith(fontSize: 13.5),
              ),
              const Spacer(),
              Text(
                AppStrings.duration(profile.workedMinutes),
                style: AppTypography.captionStrong.copyWith(
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Row(
              children: <Widget>[
                _Segment(
                  minutes: profile.availableMinutes,
                  total: total,
                  color: AppColors.secondary,
                ),
                _Segment(
                  minutes: profile.busyMinutes,
                  total: total,
                  color: AppColors.gold,
                ),
                _Segment(
                  minutes: profile.breakMinutes,
                  total: total,
                  color: AppColors.progressTrack,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _Legend(
            color: AppColors.secondary,
            label: AppStrings.staffAvailable,
            value: AppStrings.duration(profile.availableMinutes),
          ),
          const SizedBox(height: 7),
          _Legend(
            color: AppColors.gold,
            label: AppStrings.staffBusy,
            value: AppStrings.duration(profile.busyMinutes),
          ),
          const SizedBox(height: 7),
          _Legend(
            color: AppColors.progressTrack,
            label: AppStrings.staffBreak,
            value: AppStrings.duration(profile.breakMinutes),
          ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.minutes,
    required this.total,
    required this.color,
  });

  final int minutes;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: minutes == 0 ? 0 : minutes,
      child: Container(height: 8, color: color),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          height: 8,
          width: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 7),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            fontSize: 11.5,
            color: AppColors.textSecondary,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: AppTypography.captionStrong.copyWith(fontSize: 11.5),
        ),
      ],
    );
  }
}
