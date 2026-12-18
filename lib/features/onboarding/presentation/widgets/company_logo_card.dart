import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';

/// "شعار الشركة" row with the upload action.
///
/// The picture the owner picks is shown in the row itself, so the step proves
/// the pick worked before anything leaves the phone.
class CompanyLogoCard extends StatelessWidget {
  const CompanyLogoCard({
    required this.hasLogo,
    this.onPick,
    this.preview,
    super.key,
  });

  final bool hasLogo;

  /// Opens the photo picker. Null keeps the row read-only.
  final VoidCallback? onPick;

  /// The bytes of the picked picture, shown instead of the placeholder icon.
  final Uint8List? preview;

  @override
  Widget build(BuildContext context) {
    return AppCard(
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
            child: preview == null
                ? Icon(
                    Icons.apartment_rounded,
                    size: 19,
                    color: AppColors.secondary,
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: Image.memory(
                      preview!,
                      width: 38,
                      height: 38,
                      fit: BoxFit.cover,
                    ),
                  ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  AppStrings.companyLogoTitle,
                  style: AppTypography.bodyStrong.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  AppStrings.companyLogoEmpty,
                  style: AppTypography.caption.copyWith(fontSize: 10.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              onTap: onPick,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  AppStrings.companyLogoAction,
                  style: AppTypography.chip.copyWith(
                    fontSize: 11.5,
                    color: AppColors.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
