import 'package:material_ui/material_ui.dart';

import 'package:sakna_crm/core/theme/app_colors.dart';
import 'package:sakna_crm/core/theme/app_typography.dart';

/// Mockup only: the splash screen and the three onboarding screens.
///
/// Nothing here is wired into the app; it exists to show the look before any
/// code is written.

const Color _deep = Color(0xFF6E1D2F);
const Color _brand = Color(0xFF8E2A3E);
const Color _gold = Color(0xFFD9A05B);
const Color _cream = Color(0xFFFBF5F2);
const Color _blush = Color(0xFFF6E9EC);
const Color _ink = Color(0xFF3A1018);

// ---------------------------------------------------------------- splash ----

class SplashMockup extends StatelessWidget {
  const SplashMockup({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      body: Container(
        constraints: const BoxConstraints.expand(),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFFFDF8F5), Color(0xFFF8ECEF), Color(0xFFFBF3EF)],
            stops: <double>[0, 0.55, 1],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Positioned(
              top: -110,
              right: -70,
              child: _Glow(size: 300, color: _brand.withValues(alpha: 0.10)),
            ),
            Positioned(
              bottom: -60,
              left: -90,
              child: _Glow(size: 260, color: _gold.withValues(alpha: 0.10)),
            ),
            Positioned(
              top: 210,
              left: -120,
              child: _Glow(size: 220, color: _brand.withValues(alpha: 0.05)),
            ),
            SafeArea(
              child: Column(
                children: <Widget>[
                  const Spacer(flex: 5),
                  const LogoMark(size: 108),
                  const SizedBox(height: 28),
                  Text(
                    'سكنا',
                    style: AppTypography.display.copyWith(
                      fontSize: 44,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                      letterSpacing: 1,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'إدارة العملاء والوحدات والمحادثات',
                    style: AppTypography.body.copyWith(
                      fontSize: 13.5,
                      color: const Color(0xFF8A6A70),
                      letterSpacing: 0.2,
                    ),
                  ),
                  const Spacer(flex: 6),
                  const _Loader(),
                  const SizedBox(height: 22),
                  Text(
                    'سكنا للتطوير العقاري',
                    style: AppTypography.body.copyWith(
                      fontSize: 11,
                      color: const Color(0xFFA98A90),
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Loader extends StatelessWidget {
  const _Loader();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 104,
      height: 4,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFEBD9DC),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: FractionallySizedBox(
            widthFactor: 0.42,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _brand,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const SizedBox(height: 4),
            ),
          ),
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: <Color>[color, color.withValues(alpha: 0)],
        ),
      ),
    );
  }
}

/// The Sakna mark: a burgundy squircle carrying a white house outline.
class LogoMark extends StatelessWidget {
  const LogoMark({this.size = 96, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.31),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[_brand, _deep],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: _deep.withValues(alpha: 0.16),
            blurRadius: size * 0.50,
            spreadRadius: -size * 0.08,
            offset: Offset(0, size * 0.09),
          ),
          BoxShadow(
            color: _deep.withValues(alpha: 0.07),
            blurRadius: size * 0.95,
            spreadRadius: -size * 0.10,
            offset: Offset(0, size * 0.16),
          ),
        ],
      ),
      child: CustomPaint(painter: _HouseGlyph()),
    );
  }
}

class _HouseGlyph extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double left = w * 0.25;
    final double right = w * 0.75;
    final double apex = h * 0.27;
    final double eave = h * 0.47;
    final double base = h * 0.755;

    final Paint stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.078
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final Path house = Path()
      ..moveTo(w / 2, apex)
      ..lineTo(right, eave)
      ..lineTo(right, base)
      ..lineTo(left, base)
      ..lineTo(left, eave)
      ..close();
    canvas.drawPath(house, stroke);

    final Paint fill = Paint()..color = Colors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.435, h * 0.585, w * 0.13, h * 0.17),
        Radius.circular(w * 0.03),
      ),
      fill,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ------------------------------------------------------------ onboarding ----

class OnboardingMockup extends StatelessWidget {
  const OnboardingMockup({required this.index, super.key});

  /// 0, 1 or 2.
  final int index;

  static const List<String> titles = <String>[
    'كل محادثاتك في مكان واحد',
    'من أول رسالة لحد إغلاق الصفقة',
    'تقارير تقولك الحقيقة',
  ];

  static const List<String> bodies = <String>[
    'واتساب والرسائل والتعليقات بتوصل في صندوق واحد، وترد على العميل من شاشة واحدة من غير ما تتنقل بين تطبيقات.',
    'سجّل العميل، اربطه بالوحدة، واحجز المعاينة. المتابعات والتذكيرات ماشية لوحدها ومحدش بيتنسى.',
    'شوف أداء كل مندوب وكل مصدر للعملاء، وأتمت الخطوات المتكررة لفريقك من غير شيتات إكسل.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Positioned(
            top: 30,
            right: -110,
            child: _Glow(size: 280, color: _brand.withValues(alpha: 0.07)),
          ),
          SafeArea(
            child: Column(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 6, 24, 0),
                  child: Row(
                    children: <Widget>[
                      const Spacer(),
                      Text(
                        'تخطي',
                        style: AppTypography.body.copyWith(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF8A6A70),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        SizedBox(
                          height: 330,
                          child: Center(
                            child: switch (index) {
                              0 => const _ChannelsArt(),
                              1 => const _DealArt(),
                              _ => const _ReportsArt(),
                            },
                          ),
                        ),
                        const SizedBox(height: 26),
                        Text(
                          titles[index],
                          style: AppTypography.screenTitle.copyWith(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            height: 1.35,
                            color: _ink,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          bodies[index],
                          style: AppTypography.body.copyWith(
                            fontSize: 14,
                            height: 1.8,
                            color: const Color(0xFF7A5A60),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                  child: Column(
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          for (int i = 0; i < 3; i++)
                            Container(
                              width: i == index ? 22 : 7,
                              height: 7,
                              margin: const EdgeInsets.symmetric(horizontal: 3.5),
                              decoration: BoxDecoration(
                                color: i == index
                                    ? _brand
                                    : const Color(0xFFE7D2D6),
                                borderRadius: BorderRadius.circular(7),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      _PrimaryButton(label: index == 2 ? 'ابدأ' : 'التالي'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      decoration: BoxDecoration(
        color: _brand,
        borderRadius: BorderRadius.circular(16),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: _deep.withValues(alpha: 0.16),
            blurRadius: 22,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            label,
            style: AppTypography.body.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            label == 'ابدأ' ? Icons.check_rounded : Icons.arrow_back_rounded,
            size: 19,
            color: Colors.white,
          ),
        ],
      ),
    );
  }
}

/// The soft disc every illustration sits on.
class _Stage extends StatelessWidget {
  const _Stage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 330,
      height: 330,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Container(
            width: 292,
            height: 292,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[Color(0xFFF7E7EA), Color(0xFFFDF8F5)],
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

Widget _card({required Widget child, required double width}) {
  return Container(
    width: width,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: _deep.withValues(alpha: 0.08),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: child,
  );
}

class _Bar extends StatelessWidget {
  const _Bar({required this.width, this.height = 7, this.color});

  final double width;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color ?? const Color(0xFFF1E7E7),
        borderRadius: BorderRadius.circular(height),
      ),
    );
  }
}

// -------------------------------------------------------------- art one ----

class _ChannelsArt extends StatelessWidget {
  const _ChannelsArt();

  @override
  Widget build(BuildContext context) {
    return _Stage(
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned(
            top: 34,
            child: _ChatRow(
              width: 258,
              tint: const Color(0xFFE8EEF5),
              ink: const Color(0xFF3D5C74),
              icon: Icons.chat_bubble_rounded,
              channel: 'واتساب',
              replied: true,
            ),
          ),
          Positioned(
            top: 128,
            child: _ChatRow(
              width: 282,
              tint: const Color(0xFFF6E9EC),
              ink: _brand,
              icon: Icons.phone_rounded,
              channel: 'مكالمة',
              replied: false,
            ),
          ),
          Positioned(
            top: 222,
            child: _ChatRow(
              width: 250,
              tint: const Color(0xFFFBEFDC),
              ink: const Color(0xFF8A6A1F),
              icon: Icons.mail_rounded,
              channel: 'رسالة',
              replied: true,
            ),
          ),
          Positioned(
            top: 96,
            left: 2,
            child: _FloatingPill(icon: Icons.done_all_rounded, label: 'تم الرد'),
          ),
        ],
      ),
    );
  }
}

class _ChatRow extends StatelessWidget {
  const _ChatRow({
    required this.width,
    required this.tint,
    required this.ink,
    required this.icon,
    required this.channel,
    required this.replied,
  });

  final double width;
  final Color tint;
  final Color ink;
  final IconData icon;
  final String channel;
  final bool replied;

  @override
  Widget build(BuildContext context) {
    return _card(
      width: width,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Row(
          children: <Widget>[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
              child: Icon(icon, size: 16, color: ink),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const _Bar(width: 62, height: 8, color: Color(0xFFEDE2E2)),
                      const SizedBox(width: 7),
                      Text(
                        channel,
                        style: AppTypography.body.copyWith(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          color: ink,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const _Bar(width: 140, height: 6),
                ],
              ),
            ),
            if (replied) ...<Widget>[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFF6E9EC),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  'رد',
                  style: AppTypography.body.copyWith(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: _brand,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FloatingPill extends StatelessWidget {
  const _FloatingPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: _deep.withValues(alpha: 0.10),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 13, color: const Color(0xFF2E7D5B)),
          const SizedBox(width: 5),
          Text(
            label,
            style: AppTypography.body.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF2E7D5B),
            ),
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------- art two ----

class _DealArt extends StatelessWidget {
  const _DealArt();

  @override
  Widget build(BuildContext context) {
    return _Stage(
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned(
            top: 30,
            child: _card(
              width: 240,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      height: 112,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        gradient: const LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: <Color>[Color(0xFFF6E9EC), Color(0xFFE8EEF5)],
                        ),
                      ),
                      child: Stack(
                        children: <Widget>[
                          Center(
                            child: SizedBox(
                              width: 64,
                              height: 64,
                              child: CustomPaint(
                                painter: _HouseLine(
                                  color: _brand.withValues(alpha: 0.5),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 9,
                            right: 9,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'متاح',
                                style: AppTypography.body.copyWith(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF2E7D5B),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const _Bar(width: 148, height: 9, color: Color(0xFFEDE2E2)),
                    const SizedBox(height: 9),
                    Row(
                      children: <Widget>[
                        Text(
                          '1,850,000 ج',
                          style: AppTypography.body.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: _ink,
                          ),
                        ),
                        const Spacer(),
                        const _Bar(width: 86, height: 7),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 202,
            left: 0,
            child: Container(
              width: 172,
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: _deep.withValues(alpha: 0.10),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6E9EC),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(
                      Icons.event_available_rounded,
                      size: 15,
                      color: _brand,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'معاينة',
                        style: AppTypography.body.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: _ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'الخميس 4:00 م',
                        style: AppTypography.body.copyWith(
                          fontSize: 9,
                          color: const Color(0xFF8A6A70),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 236,
            right: 0,
            child: _FloatingPill(
              icon: Icons.check_rounded,
              label: 'تم التواصل',
            ),
          ),
        ],
      ),
    );
  }
}

class _HouseLine extends CustomPainter {
  _HouseLine({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.055
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final Path house = Path()
      ..moveTo(w / 2, h * 0.14)
      ..lineTo(w * 0.93, h * 0.44)
      ..lineTo(w * 0.93, h * 0.88)
      ..lineTo(w * 0.07, h * 0.88)
      ..lineTo(w * 0.07, h * 0.44)
      ..close();
    canvas.drawPath(house, stroke);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.39, h * 0.62, w * 0.22, h * 0.26),
        Radius.circular(w * 0.04),
      ),
      stroke,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ------------------------------------------------------------ art three ----

class _ReportsArt extends StatelessWidget {
  const _ReportsArt();

  @override
  Widget build(BuildContext context) {
    return _Stage(
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned(
            top: 26,
            child: _card(
              width: 258,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const _Bar(width: 78, height: 8, color: Color(0xFFEDE2E2)),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE7F1EC),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Text(
                            '+18%',
                            style: AppTypography.body.copyWith(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF2E7D5B),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 84,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          for (final double v in <double>[1, 0.78, 0.62, 0.5, 0.42])
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                child: FractionallySizedBox(
                                  heightFactor: v,
                                  alignment: Alignment.bottomCenter,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: v == 1
                                          ? _brand
                                          : const Color(0xFFF3DFE3),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(height: 1, color: const Color(0xFFF2E6E8)),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 206,
            child: Container(
              width: 252,
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: _deep.withValues(alpha: 0.10),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Text(
                        'أتمتة المتابعة',
                        style: AppTypography.body.copyWith(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF8A6A70),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'مفعّلة',
                        style: AppTypography.body.copyWith(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2E7D5B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: <Widget>[
                      _Node(
                        color: const Color(0xFFF6E9EC),
                        icon: Icons.bolt_rounded,
                      ),
                      Expanded(child: _Connector()),
                      _Node(
                        color: const Color(0xFFFBEFDC),
                        icon: Icons.send_rounded,
                      ),
                      Expanded(child: _Connector()),
                      _Node(
                        color: const Color(0xFFE7F1EC),
                        icon: Icons.check_rounded,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            top: 294,
            right: 10,
            child: _FloatingPill(icon: Icons.groups_rounded, label: '4 مندوبين'),
          ),
        ],
      ),
    );
  }
}

class _Connector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 2,
      margin: const EdgeInsets.symmetric(horizontal: 5),
      color: const Color(0xFFE7D2D6),
    );
  }
}

class _Node extends StatelessWidget {
  const _Node({required this.color, required this.icon});

  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 15, color: _brand),
    );
  }
}
