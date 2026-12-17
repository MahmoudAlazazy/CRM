import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/appointment.dart';

/// Arabic label for an appointment type.
String appointmentTypeLabel(AppointmentType type) => switch (type) {
  AppointmentType.viewing => AppStrings.typeViewingAgenda,
  AppointmentType.onlineMeeting => AppStrings.typeOnlineMeeting,
  AppointmentType.call => AppStrings.typeCallAgenda,
  AppointmentType.office => AppStrings.typeOfficeAgenda,
};

/// One row of the day's agenda: type icon, title, place and time.
class AppointmentTile extends StatelessWidget {
  const AppointmentTile({required this.appointment, this.onTap, super.key});

  final Appointment appointment;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (
      IconData icon,
      Color tint,
      Color foreground,
    ) = switch (appointment.type) {
      AppointmentType.viewing => (
        Icons.home_work_outlined,
        AppColors.sandTint,
        AppColors.sandText,
      ),
      AppointmentType.onlineMeeting => (
        Icons.videocam_outlined,
        AppColors.mintTint,
        AppColors.accent,
      ),
      AppointmentType.call => (
        Icons.call_outlined,
        AppColors.sandTint,
        AppColors.sandText,
      ),
      AppointmentType.office => (
        Icons.business_outlined,
        AppColors.blueTint,
        AppColors.blueText,
      ),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AppCard(
          padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
          child: Row(
            children: <Widget>[
              Container(
                height: 34,
                width: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 17, color: foreground),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      appointment.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.cardTitle.copyWith(fontSize: 13.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${appointment.leadName} · ${appointment.place}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Text(
                appointment.timeLabel,
                style: AppTypography.captionStrong.copyWith(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
