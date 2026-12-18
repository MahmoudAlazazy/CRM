import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/plan_option.dart';

/// The approved plan card: a tall white card, the name on white above a
/// full-width sky blob whose wavy bottom is the only thing meeting the card's
/// sides, the features centred, and a gold bar with darker ends that runs past
/// the card's sides.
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

  /// Proportions taken from the approved reference card.
  static const double _blobTop = 0.128;
  static const double _blobBottom = 0.43;
  static const double _featuresTop = 0.46;
  static const double _featuresBottom = 0.75;
  static const double _barTop = 0.79;
  static const double _barHeight = 0.11;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double h = constraints.maxHeight;
          return Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              // The card
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: selected ? AppColors.gold : AppColors.border,
                      width: selected ? 1.4 : 1,
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.10),
                        blurRadius: 18,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: <Widget>[
                      SizedBox(height: h * 0.045),
                      Text(
                        plan.name,
                        style: AppTypography.cardTitle.copyWith(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: h * _blobTop - h * 0.045 - 22),
                      // Blob: the card's full width, no side margins.
                      SizedBox(
                        height: h * (_blobBottom - _blobTop),
                        width: double.infinity,
                        child: _Blob(plan: plan, yearly: yearly),
                      ),
                      SizedBox(height: h * _featuresTop - h * _blobBottom),
                      SizedBox(
                        height: h * (_featuresBottom - _featuresTop),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              for (final String limit in plan.limits)
                                Text(
                                  limit,
                                  textAlign: TextAlign.center,
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 10,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 26),
                        child: Text(
                          plan.isTrial
                              ? 'تجربة ${plan.trialDays} يوم من غير كارت بنك'
                              : 'تجربة ${plan.trialDays} يوم قبل أي دفع',
                          style: AppTypography.caption.copyWith(
                            fontSize: 9,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // The bar, running past the card's sides with darker ends.
              Positioned(
                top: h * _barTop,
                left: -12,
                right: -12,
                height: h * _barHeight,
                child: Row(
                  children: <Widget>[
                    _BarEnd(),
                    Expanded(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: <Color>[
                              AppColors.gold.withValues(alpha: 0.75),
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
                    _BarEnd(),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BarEnd extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // A shade darker than the bar, a couple of pixels taller, 7 wide.
    return Container(
      width: 7,
      decoration: BoxDecoration(
        color: Color.lerp(AppColors.gold, const Color(0xFF6B4E0F), 0.45),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

/// The blob: full width, rounded at the top like the card, wavy at the bottom,
/// with a soft shadow of its own hue just under the wave.
class _Blob extends StatelessWidget {
  const _Blob({required this.plan, required this.yearly});

  final PlanOption plan;
  final bool yearly;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        Positioned.fill(
          child: Transform.translate(
            offset: const Offset(-2, 5),
            child: ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
              child: ClipPath(
                clipper: _WaveClipper(),
                child: ColoredBox(
                  color: AppColors.primary.withValues(alpha: 0.55),
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
            child: ClipPath(
              clipper: _WaveClipper(),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[AppColors.headerChip, AppColors.primary],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Column(
                    children: <Widget>[
                      Text(
                        plan.isTrial ? 'مجانًا' : '${plan.priceFor(yearly: yearly)}',
                        style: AppTypography.metric.copyWith(
                          fontSize: 34,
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
                          fontSize: 10,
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
    );
  }
}

class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final double w = size.width;
    final double h = size.height;
    return Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.50)
      ..cubicTo(w * 0.72, h * 0.54, w * 0.44, h * 0.60, w * 0.22, h * 0.78)
      ..cubicTo(w * 0.11, h * 0.84, w * 0.06, h * 0.68, 0, h * 0.62)
      ..lineTo(0, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
