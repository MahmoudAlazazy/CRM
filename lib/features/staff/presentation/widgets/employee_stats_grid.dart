import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/employee_profile.dart';

/// The four numbers the guide lists for one employee.
class EmployeeStatsGrid extends StatelessWidget {
  const EmployeeStatsGrid({required this.profile, super.key});

  final EmployeeProfile profile;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _StatCard(
            icon: Icons.people_outline_rounded,
            tint: AppColors.mintTint,
            foreground: AppColors.secondary,
            value: ArabicDigits.of(profile.customers),
            label: AppStrings.staffCustomers,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCard(
            icon: Icons.bolt_rounded,
            tint: AppColors.sandTint,
            foreground: AppColors.sandText,
            value: AppStrings.replySpeed(profile.replySeconds),
            label: AppStrings.staffReplySpeed,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCard(
            icon: Icons.event_outlined,
            tint: AppColors.neutralTint,
            foreground: AppColors.textSecondary,
            value: ArabicDigits.of(profile.monthViewings),
            label: AppStrings.staffMonthViewings,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _StatCard(
            icon: Icons.handshake_outlined,
            tint: AppColors.mintTint,
            foreground: AppColors.secondary,
            value: ArabicDigits.of(profile.deals),
            label: AppStrings.staffDeals,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.tint,
    required this.foreground,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color tint;
  final Color foreground;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(9, 8, 9, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            height: 26,
            width: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 15, color: foreground),
          ),
          const SizedBox(height: 1),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.metric.copyWith(fontSize: 17),
          ),
          const SizedBox(height: 0.5),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(fontSize: 10),
          ),
        ],
      ),
    );
  }
}
