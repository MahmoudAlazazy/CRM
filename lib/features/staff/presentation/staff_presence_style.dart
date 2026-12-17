import 'package:material_ui/material_ui.dart';

import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../domain/employee_profile.dart';

/// Chip colours for the four presence states the dashboard shows.
class PresenceStyle {
  const PresenceStyle({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  static PresenceStyle of(EmployeePresence presence) {
    switch (presence) {
      case EmployeePresence.available:
        return PresenceStyle(
          label: AppStrings.staffAvailable,
          background: AppColors.mintChip,
          foreground: AppColors.secondary,
        );
      case EmployeePresence.busy:
        return PresenceStyle(
          label: AppStrings.staffBusy,
          background: AppColors.sandChip,
          foreground: AppColors.sandText,
        );
      case EmployeePresence.onBreak:
        return PresenceStyle(
          label: AppStrings.staffBreak,
          background: AppColors.blueTint,
          foreground: AppColors.blueText,
        );
      case EmployeePresence.offline:
        return PresenceStyle(
          label: AppStrings.staffOffline,
          background: AppColors.neutralTint,
          foreground: AppColors.textSecondary,
        );
    }
  }
}
