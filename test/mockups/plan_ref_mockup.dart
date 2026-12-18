import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'package:sakna_crm/core/theme/app_colors.dart';
import 'package:sakna_crm/core/theme/app_palette.dart';
import 'package:sakna_crm/core/theme/app_theme.dart';

/// Mockup only: the reference plan card, measured to its own proportions and
/// drawn in our light sky palette. Canvas 322×570, card 250×485 at y=75.

const Color kName = Color(0xFF0B3B5A);
const Color kFeature = Color(0xFF8A8A8A);
const Color kGoldBarTop = Color(0xFFE7D3A1);
const Color kGoldBarBottom = Color(0xFFC9A227);
const Color kDarkEnd = Color(0xFFA8842B);
const Color kBlobTop = Color(0xFF2E86AE);
const Color kBlobBottom = Color(0xFF12557A);
const Color kBlobShadow = Color(0xFF0B4260);

class PlanRefMockup extends StatelessWidget {
  const PlanRefMockup({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.build(AppPalette.sky),
      child: Builder(
        builder: (BuildContext context) {
          AppColors.apply(AppPalette.sky);
          return Material(
            color: const Color(0xFFE9E9E9),
            child: SizedBox(
            width: 322,
            height: 570,
            child: Stack(
              children: <Widget>[
                Positioned(
                  top: 75,
                  left: 36,
                  child: _Card(),
                ),
              ],
            ),
            ),
          );
        },
      ),
    );
  }
}

class _Card extends StatelessWidget {
  static const double w = 250;
  static const double h = 485;
  static const double radius = 22;

  // Vertical stops measured on the reference card.
  static const double blobTop = 0.128 * h; // 62
  static const double blobHeight = (0.43 - 0.128) * h; // 146

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: w,
      height: h,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          // Card body
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(radius),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.16),
                    blurRadius: 18,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
            ),
          ),
          // Name on white, 4.5% from the top
          Positioned(
            top: 0.045 * h,
            left: 0,
            right: 0,
            child: Text(
              'نمو',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Cairo',
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: kName,
                decoration: TextDecoration.none,
              ),
            ),
          ),
          // Blob: full card width, rounded top like the card
          Positioned(
            top: blobTop,
            left: 0,
            right: 0,
            height: blobHeight,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(radius)),
              child: Stack(
                children: <Widget>[
                  // A soft shadow of the same hue, just under the wave.
                  Positioned.fill(
                    child: Transform.translate(
                      offset: const Offset(-2, 6),
                      child: ImageFiltered(
                        imageFilter: ui.ImageFilter.blur(sigmaX: 7, sigmaY: 7),
                        child: ClipPath(
                          clipper: _RefWave(),
                          child: const ColoredBox(color: kBlobShadow),
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: ClipPath(
                      clipper: _RefWave(),
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: <Color>[kBlobTop, kBlobBottom],
                          ),
                        ),
                        child: Align(
                          alignment: const Alignment(0, -0.52),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Text(
                                '5,000',
                                style: const TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 50,
                                  height: 1,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'ج.م شهريًا',
                                style: TextStyle(
                                  fontFamily: 'Cairo',
                                  fontSize: 9,
                                  color: Colors.white.withValues(alpha: 0.85),
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Features, 46% → 75% of the card
          Positioned(
            top: 0.46 * h,
            left: 18,
            right: 18,
            height: 0.29 * h,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                for (final String feature in <String>[
                  '15 مستخدم',
                  '10,000 عميل',
                  '20,000 رسالة شهريًا',
                  'أتمتة وبث',
                  'تقارير ولوحة تحكم',
                  'دعم على الواتساب',
                ])
                  Text(
                    feature,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 9.5,
                      color: kFeature,
                      decoration: TextDecoration.none,
                    ),
                  ),
              ],
            ),
          ),
          // The bar: 79% → 90%, wider than the card, square, dark ends.
          Positioned(
            top: 0.79 * h,
            left: -12,
            right: -12,
            height: 0.11 * h,
            child: Row(
              children: <Widget>[
                const _End(),
                Expanded(
                  child: Container(
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[kGoldBarTop, kGoldBarBottom],
                      ),
                    ),
                    child: const Text(
                      'ابدأ التجربة',
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: kName,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ),
                const _End(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _End extends StatelessWidget {
  const _End();

  @override
  Widget build(BuildContext context) {
    // A shade darker than the bar, just a little taller, 7px wide.
    return Container(
      width: 7,
      height: 0.116 * _Card.h,
      decoration: const BoxDecoration(
        color: Color(0xFFA8842B),
        borderRadius: BorderRadius.vertical(top: Radius.circular(2), bottom: Radius.circular(2)),
      ),
    );
  }
}

/// The reference wave: high on the right, dipping low on the left, the gap
/// between the two about a quarter of the blob's height.
class _RefWave extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final double w = size.width;
    final double h = size.height;
    return Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.50)
      // from the right edge, sweeping down to the low point at ~22% of the width
      ..cubicTo(w * 0.72, h * 0.54, w * 0.44, h * 0.60, w * 0.22, h * 0.78)
      // then easing back up to the left edge
      ..cubicTo(w * 0.11, h * 0.84, w * 0.06, h * 0.68, 0, h * 0.62)
      ..lineTo(0, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
