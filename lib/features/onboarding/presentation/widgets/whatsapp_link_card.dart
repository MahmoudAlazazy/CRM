import 'package:material_ui/material_ui.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/arabic_digits.dart';
import '../../../../core/widgets/app_card.dart';
import 'qr_pattern.dart';

/// The device-linking card: QR, the three WhatsApp steps and the simulate
/// action.
class WhatsappLinkCard extends StatelessWidget {
  const WhatsappLinkCard({
    required this.isLinked,
    required this.onSimulate,
    super.key,
  });

  final bool isLinked;
  final VoidCallback onSimulate;

  static const List<String> _steps = <String>[
    AppStrings.whatsappStepOne,
    AppStrings.whatsappStepTwo,
    AppStrings.whatsappStepThree,
  ];

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Expanded(
                child: Text(
                  AppStrings.whatsappCardTitle,
                  style: AppTypography.cardTitle,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.sandTint,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  AppStrings.whatsappCardBadge,
                  style: AppTypography.chip.copyWith(
                    fontSize: 10,
                    color: AppColors.sandText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Center(
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.field),
                border: Border.all(color: AppColors.border),
              ),
              child: const QrPattern(),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.neutralTint,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                AppStrings.whatsappQrNote,
                style: AppTypography.caption.copyWith(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (int index = 0; index < _steps.length; index++)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                children: <Widget>[
                  Container(
                    height: 20,
                    width: 20,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.mintTint,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      ArabicDigits.of(index + 1),
                      style: AppTypography.chip.copyWith(
                        fontSize: 10,
                        color: AppColors.secondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      _steps[index],
                      style: AppTypography.body.copyWith(fontSize: 11.5),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 2),
          Material(
            color: isLinked ? AppColors.mintTint : AppColors.surface,
            borderRadius: AppRadius.fieldBorder,
            child: InkWell(
              onTap: onSimulate,
              borderRadius: AppRadius.fieldBorder,
              child: Container(
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: AppRadius.fieldBorder,
                  border: Border.all(color: AppColors.secondary),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isLinked
                          ? AppStrings.whatsappLinked
                          : AppStrings.whatsappSimulate,
                      style: AppTypography.button.copyWith(
                        fontSize: 12.5,
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
