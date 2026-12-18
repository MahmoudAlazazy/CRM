import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/plan_option.dart';

/// The approved plan card: a tall white card, the name on white above a sky
/// blob with a wavy bottom and a darker layer under it, the features centred,
/// and a gold bar with dark ends that runs past the card's sides.
class PlanWaveCard extends StatelessWidget {
  const PlanWaveCard({
    required this.plan,
    required this.yearly,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final PlanOption plan;
  final bool yearly;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? AppColors.gold : AppColors.border,
            width: selected ? 1.4 : 1,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.14),
              blurRadius: 24,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: Column(
          children: <Widget>[
            const SizedBox(height: 18),
            Text(
              plan.name,
              style: AppTypography.cardTitle.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 132,
              child: Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  // A light layer under the wave: depth without weight.
                  Positioned.fill(
                    left: 6,
                    right: 6,
                    top: 12,
                    bottom: -6,
                    child: ImageFiltered(
                      imageFilter: ui.ImageFilter.blur(sigmaX: 7, sigmaY: 7),
                      child: ClipPath(
                        clipper: _WaveClipper(),
                        child: ColoredBox(
                          color: AppColors.primary.withValues(alpha: 0.45),
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    left: 10,
                    right: 10,
                    bottom: 8,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                      child: ClipPath(
                        clipper: _WaveClipper(),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: <Color>[
                                AppColors.headerChip,
                                AppColors.primary,
                              ],
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.only(top: 26),
                            child: Column(
                              children: <Widget>[
                                Text(
                                  plan.isTrial ? 'مجانًا' : '${plan.priceFor(yearly: yearly)}',
                                  style: AppTypography.metric.copyWith(
                                    fontSize: 30,
                                    height: 1,
                                    color: AppColors.textOnPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  plan.isTrial
                                      ? 'تجربة ${plan.trialDays} يوم'
                                      : yearly
                                          ? 'ج.م / سنة'
                                          : 'ج.م / شهر',
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 10.5,
                                    color: AppColors.textOnPrimaryMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            for (final String limit in plan.limits)
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: Text(
                  limit,
                  textAlign: TextAlign.center,
                  style: AppTypography.caption.copyWith(
                    fontSize: 11.5,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            const Spacer(),
            Text(
              plan.isTrial
                  ? 'تجربة ${plan.trialDays} يوم من غير كارت بنك'
                  : 'تجربة ${plan.trialDays} يوم قبل أي دفع',
              style: AppTypography.caption.copyWith(
                fontSize: 9.5,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 10),
            // The bar that runs past the card's sides, with dark ends.
            SizedBox(
              height: 46,
              child: Row(
                children: <Widget>[
                  _Bracket(),
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[
                            AppColors.gold.withValues(alpha: 0.55),
                            AppColors.gold,
                          ],
                        ),
                      ),
                      child: Center(
                        child: Text(
                          selected ? 'مختار' : 'اختار الباقة',
                          style: AppTypography.button.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  _Bracket(),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

/// The dark end piece the design has on both sides of the bar.
class _Bracket extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 7,
      height: 50,
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final double w = size.width;
    final double h = size.height;
    final Path path = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.50)
      ..cubicTo(w * 0.72, h * 0.54, w * 0.44, h * 0.60, w * 0.22, h * 0.78)
      ..cubicTo(w * 0.11, h * 0.84, w * 0.06, h * 0.68, 0, h * 0.62)
      ..lineTo(0, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
