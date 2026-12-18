import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'package:sakna_crm/core/theme/app_colors.dart';
import 'package:sakna_crm/core/theme/app_palette.dart';
import 'package:sakna_crm/core/theme/app_theme.dart';
import 'package:sakna_crm/core/widgets/setup_header.dart';

/// Mockup only: the plan card the user pointed at, redrawn in our light sky
/// look. Three small variations of the wave and the price block.

enum WaveVariant { a, b, c }

const Color kWaveTop = Color(0xFF2A7FA8);
const Color kWaveBottom = Color(0xFF14587E);
const Color kGold = Color(0xFFC9A227);
const Color kGoldSoft = Color(0xFFE7D3A1);
const Color kInk = Color(0xFF0B3B5A);
const Color kMuted = Color(0xFF4A7893);

class PlanWaveMockup extends StatelessWidget {
  const PlanWaveMockup({required this.variant, super.key});

  final WaveVariant variant;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.build(AppPalette.sky),
      child: Builder(
        builder: (BuildContext context) {
          AppColors.apply(AppPalette.sky);
          return Scaffold(
            backgroundColor: AppColors.background,
            body: Column(
              children: <Widget>[
                const SetupHeader(
                  step: 8,
                  stepTitle: 'الباقات',
                  eyebrow: 'قبل الأخيرة',
                  title: 'اختار باقتك',
                  subtitle: 'تبدأ بتجربة ٣٠ يوم، وتقدر تغيّر في أي وقت.',
                ),
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
                      child: _WaveCard(variant: variant),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _WaveCard extends StatelessWidget {
  const _WaveCard({required this.variant});

  final WaveVariant variant;

  static const List<String> _features = <String>[
    '15 مستخدم',
    '10,000 عميل',
    '20,000 رسالة شهريًا',
    'أتمتة وبث',
    'تقارير ولوحة تحكم',
    'دعم على الواتساب',
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 330,
      height: 560,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          // The card itself
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: kInk.withValues(alpha: 0.14),
                    blurRadius: 28,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: Column(
                children: <Widget>[
                  const SizedBox(height: 22),
                  // Name sits on the white card, above the blob.
                  const Text(
                    'نمو',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: kInk,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // The blob, with a darker copy behind it for depth.
                  SizedBox(
                    height: variant == WaveVariant.b ? 168 : 150,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        Positioned.fill(
                          left: 6,
                          right: 6,
                          top: 16,
                          bottom: -8,
                          child: ClipPath(
                            clipper: _WaveClipper(variant: variant),
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Color(0xFF0B3B57),
                              ),
                            ),
                          ),
                        ),
                        Positioned.fill(
                          left: 8,
                          right: 8,
                          bottom: 10,
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                            child: ClipPath(
                            clipper: _WaveClipper(variant: variant),
                            child: Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: <Color>[Color(0xFF2E86AE), Color(0xFF12557A)],
                                ),
                              ),
                              child: _BlobContent(variant: variant),
                            ),
                          ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  for (final String feature in _features)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 15),
                      child: Text(
                        feature,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          height: 1.25,
                          color: kInk,
                        ),
                      ),
                    ),
                  const Spacer(),
                  Text(
                    'تجربة 30 يوم من غير كارت بنك',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 10,
                      color: kMuted.withValues(alpha: 0.85),
                    ),
                  ),
                  // White strip under the bar, like the reference.
                  const SizedBox(height: 92),
                ],
              ),
            ),
          ),
          // The bar: gold in the middle, dark brackets welded to its ends.
          Positioned(
            left: 8,
            right: 8,
            bottom: 56,
            child: SizedBox(
              height: 52,
              child: Row(
                children: <Widget>[
                  const _Bracket(),
                  Expanded(
                    child: Container(
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[kGoldSoft, kGold],
                        ),
                      ),
                      child: const Text(
                        'ابدأ التجربة',
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: kInk,
                        ),
                      ),
                    ),
                  ),
                  const _Bracket(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The dark end piece the reference has on both sides of the bar.
class _Bracket extends StatelessWidget {
  const _Bracket();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 64,
      decoration: BoxDecoration(
        color: const Color(0xFF1F2B33),
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}

class _BlobContent extends StatelessWidget {
  const _BlobContent({required this.variant});

  final WaveVariant variant;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 34, 20, 0),
      child: Column(
        children: <Widget>[
          if (variant == WaveVariant.b)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                const Text(
                  '5,000',
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 42,
                    height: 1,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6, right: 6),
                  child: Text(
                    'ج.م / شهر',
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 11,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ),
              ],
            )
          else ...<Widget>[
            const Text(
              '5,000',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 40,
                height: 1,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'ج.م شهريًا',
              style: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 10.5,
                letterSpacing: 0.3,
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ),
          ],
          if (variant == WaveVariant.c) ...<Widget>[
            const SizedBox(height: 10),
            Container(width: 34, height: 2, color: kGoldSoft),
          ],
        ],
      ),
    );
  }
}

class _WaveClipper extends CustomClipper<Path> {
  const _WaveClipper({required this.variant});

  final WaveVariant variant;

  @override
  Path getClip(Size size) {
    final double w = size.width;
    final double h = size.height;
    final Path path = Path()..moveTo(0, 0)..lineTo(w, 0);

    switch (variant) {
      case WaveVariant.a:
        // The reference: high on the right, dipping past the middle to the left.
        path.lineTo(w, h * 0.52);
        path.cubicTo(w * 0.62, h * 0.62, w * 0.58, h * 0.98, w * 0.34, h * 0.96);
        path.cubicTo(w * 0.18, h * 0.95, w * 0.16, h * 0.70, 0, h * 0.78);
      case WaveVariant.b:
        // Tilted the other way, with a longer sweep.
        path.lineTo(w, h * 0.70);
        path.cubicTo(w * 0.70, h * 0.72, w * 0.62, h * 0.40, w * 0.36, h * 0.44);
        path.cubicTo(w * 0.18, h * 0.47, w * 0.14, h * 0.66, 0, h * 0.60);
      case WaveVariant.c:
        // A shallow wave with a single soft dip near the left third.
        path.lineTo(w, h * 0.58);
        path.cubicTo(w * 0.70, h * 0.58, w * 0.52, h * 0.92, w * 0.28, h * 0.84);
        path.cubicTo(w * 0.14, h * 0.79, w * 0.10, h * 0.72, 0, h * 0.74);
    }
    path.lineTo(0, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant _WaveClipper oldClipper) => oldClipper.variant != variant;
}
