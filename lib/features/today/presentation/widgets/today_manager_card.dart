import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Mint panel with the manager's note for today.
class TodayManagerCard extends StatelessWidget {
  const TodayManagerCard({
    required this.message,
    required this.sender,
    super.key,
  });

  final String message;
  final String sender;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: const BoxDecoration(
        color: AppColors.mint,
        borderRadius: AppRadius.cardBorder,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                height: 30,
                width: 30,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.campaign_outlined,
                  size: 16,
                  color: AppColors.secondary,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                AppStrings.todayManagerMessage,
                style: AppTypography.bodyStrong.copyWith(fontSize: 12.5),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            message,
            style: AppTypography.caption.copyWith(
              fontSize: 11.5,
              height: 1.6,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            sender,
            style: AppTypography.caption.copyWith(
              fontSize: 10.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
