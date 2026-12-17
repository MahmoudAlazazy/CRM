import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/employee_profile.dart';

/// Check-in and check-out taken from the phone.
class AttendanceLogCard extends StatelessWidget {
  const AttendanceLogCard({required this.entries, super.key});

  final List<AttendanceEntry> entries;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                AppStrings.staffAttendance,
                style: AppTypography.cardTitle.copyWith(fontSize: 13.5),
              ),
              const Spacer(),
              Text(
                AppStrings.staffAttendanceSource,
                style: AppTypography.caption.copyWith(
                  fontSize: 10.5,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          for (int i = 0; i < entries.length; i++) ...<Widget>[
            if (i > 0) const Divider(height: 1, color: AppColors.divider),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                children: <Widget>[
                  SizedBox(
                    width: 60,
                    child: Text(
                      entries[i].day,
                      style: AppTypography.bodyStrong.copyWith(fontSize: 12),
                    ),
                  ),
                  _Stamp(
                    label: AppStrings.staffCheckIn,
                    value: entries[i].checkIn,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  _Stamp(
                    label: AppStrings.staffCheckOut,
                    value: entries[i].checkOut ?? AppStrings.staffStillIn,
                    muted: entries[i].checkOut == null,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp({required this.label, required this.value, this.muted = false});

  final String label;
  final String value;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(
          label,
          style: AppTypography.caption.copyWith(
            fontSize: 10.5,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          value,
          style: AppTypography.captionStrong.copyWith(
            fontSize: 11.5,
            color: muted ? AppColors.textMuted : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
