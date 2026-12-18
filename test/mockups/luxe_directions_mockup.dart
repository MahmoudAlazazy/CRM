import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// Mockup only: three art directions for the splash and onboarding screens.
/// Nothing here is wired into the app.

enum LuxeDirection { cinematic, photographic, threed }

const String kDisplay = 'ReemKufi';
const String kSerif = 'Amiri';
const String kSerifBold = 'AmiriBold';
const String kBody = 'Cairo';

const Color kGold = Color(0xFFC9A227);
const Color kGoldLight = Color(0xFFEBD79C);
const Color kCream = Color(0xFFF7EFE6);
const Color kDeep = Color(0xFF1C060C);
const Color kBurgundy = Color(0xFF5E1728);
const Color kInk = Color(0xFF2A1218);

const String kOnboardingTitle = 'كل محادثاتك في مكان واحد';
const String kOnboardingBody =
    'واتساب والرسائل والتعليقات بتوصل في صندوق واحد، وترد على العميل من شاشة واحدة من غير ما تتنقل بين تطبيقات.';

class LuxeSplash extends StatelessWidget {
  const LuxeSplash({required this.direction, this.photo, super.key});

  final LuxeDirection direction;
  final ui.Image? photo;

  @override
  Widget build(BuildContext context) {
    return switch (direction) {
      LuxeDirection.cinematic => const _CinematicSplash(),
      LuxeDirection.photographic => _PhotoSplash(photo: photo),
      LuxeDirection.threed => const _ThreeDSplash(),
    };
  }
}

class LuxeOnboarding extends StatelessWidget {
  const LuxeOnboarding({required this.direction, this.photo, super.key});

  final LuxeDirection direction;
  final ui.Image? photo;

  @override
  Widget build(BuildContext context) {
    return switch (direction) {
      LuxeDirection.cinematic => const _CinematicOnboarding(),
      LuxeDirection.photographic => _PhotoOnboarding(photo: photo),
      LuxeDirection.threed => const _ThreeDOnboarding(),
    };
  }
}

// ------------------------------------------------------------------ bits ----

class _Halo extends StatelessWidget {
  const _Halo({required this.size, required this.color});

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
          stops: const <double>[0, 1],
        ),
      ),
    );
  }
}

class _LabelChip extends StatelessWidget {
  const _LabelChip({required this.label, required this.onDark});

  final String label;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 14,
      left: 14,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: onDark
              ? const Color(0x66000000)
              : const Color(0xCCFFFFFF),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: onDark ? const Color(0x4DC9A227) : const Color(0x33000000),
            width: 0.8,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: kBody,
            fontSize: 9.5,
            height: 1.2,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
            color: onDark ? const Color(0xFFEBD79C) : const Color(0xFF5E1728),
          ),
        ),
      ),
    );
  }
}

class _GoldRule extends StatelessWidget {
  const _GoldRule({this.width = 64, this.opacity = 0.5});

  final double width;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 1,
      color: kGold.withValues(alpha: opacity),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({
    required this.active,
    required this.color,
    required this.track,
  });

  final int active;
  final Color color;
  final Color track;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        for (int i = 0; i < 3; i++)
          Container(
            width: i == active ? 20 : 6,
            height: 6,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: i == active ? color : track,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}

class _ChatData {
  const _ChatData(this.channel, this.icon);

  final String channel;
  final IconData icon;
}

const List<_ChatData> _chats = <_ChatData>[
  _ChatData('واتساب', Icons.chat_bubble_rounded),
  _ChatData('مكالمة', Icons.phone_rounded),
  _ChatData('رسالة', Icons.mail_rounded),
];

// -------------------------------------------------------------- splash A ----

class _CinematicSplash extends StatelessWidget {
  const _CinematicSplash();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDeep,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[Color(0xFF30101B), Color(0xFF4C1223), Color(0xFF150508)],
                stops: <double>[0, 0.45, 1],
              ),
            ),
          ),
          Positioned(
            top: -150,
            right: -110,
            child: _Halo(size: 440, color: kGold.withValues(alpha: 0.20)),
          ),
          Positioned(
            bottom: -140,
            left: -120,
            child: _Halo(size: 400, color: kBurgundy.withValues(alpha: 0.55)),
          ),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: kGold.withValues(alpha: 0.20),
                    width: 0.8,
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  radius: 0.9,
                  colors: <Color>[
                    const Color(0x00000000),
                    const Color(0x00000000),
                    kDeep.withValues(alpha: 0.75),
                  ],
                  stops: const <double>[0, 0.55, 1],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: <Widget>[
                const Spacer(flex: 6),
                SizedBox(
                  width: 78,
                  height: 78,
                  child: CustomPaint(painter: _LineMark()),
                ),
                const SizedBox(height: 26),
                ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (Rect bounds) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[Color(0xFFFDF6EC), Color(0xFFE9D8C2)],
                  ).createShader(bounds),
                  child: const Text(
                    'سكنا',
                    style: TextStyle(
                      fontFamily: kSerifBold,
                      fontSize: 96,
                      height: 1.0,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'للتطوير العقاري',
                  style: TextStyle(
                    fontFamily: kSerif,
                    fontSize: 15,
                    height: 1.6,
                    letterSpacing: 1.5,
                    color: kGoldLight.withValues(alpha: 0.92),
                  ),
                ),
                const SizedBox(height: 32),
                const _GoldRule(width: 84, opacity: 0.45),
                const SizedBox(height: 22),
                Text(
                  'إدارة العملاء والوحدات والمحادثات',
                  style: TextStyle(
                    fontFamily: kBody,
                    fontSize: 12,
                    height: 1.7,
                    letterSpacing: 0.3,
                    color: kCream.withValues(alpha: 0.55),
                  ),
                ),
                const Spacer(flex: 7),
                Container(
                  width: 54,
                  height: 2,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: <Color>[Color(0x00C9A227), kGoldLight, Color(0x00C9A227)],
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'الإصدار ١٫٠',
                  style: TextStyle(
                    fontFamily: kBody,
                    fontSize: 9.5,
                    letterSpacing: 1,
                    color: kCream.withValues(alpha: 0.32),
                  ),
                ),
                const SizedBox(height: 18),
              ],
            ),
          ),
          const _LabelChip(label: 'الاتجاه ١ · سينمائي غامق', onDark: true),
        ],
      ),
    );
  }
}

/// A hairline house drawn with a single gold stroke.
class _LineMark extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint stroke = Paint()
      ..color = kGoldLight.withValues(alpha: 0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeJoin = StrokeJoin.miter
      ..strokeCap = StrokeCap.square;

    final Path roof = Path()
      ..moveTo(w * 0.06, h * 0.46)
      ..lineTo(w * 0.5, h * 0.1)
      ..lineTo(w * 0.94, h * 0.46);
    canvas.drawPath(roof, stroke);

    final Path walls = Path()
      ..moveTo(w * 0.16, h * 0.42)
      ..lineTo(w * 0.16, h * 0.92)
      ..lineTo(w * 0.84, h * 0.92)
      ..lineTo(w * 0.84, h * 0.42);
    canvas.drawPath(walls, stroke);

    canvas.drawRect(
      Rect.fromLTWH(w * 0.42, h * 0.62, w * 0.16, h * 0.3),
      stroke,
    );

    canvas.drawCircle(
      Offset(w * 0.5, h * 0.03),
      1.8,
      Paint()..color = kGold,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------- onboarding A ----

class _CinematicOnboarding extends StatelessWidget {
  const _CinematicOnboarding();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDeep,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[Color(0xFF2C0E18), Color(0xFF43101F), Color(0xFF150508)],
                stops: <double>[0, 0.4, 1],
              ),
            ),
          ),
          Positioned(
            top: -120,
            right: -100,
            child: _Halo(size: 380, color: kGold.withValues(alpha: 0.16)),
          ),
          Positioned(
            bottom: -160,
            left: -120,
            child: _Halo(size: 420, color: kBurgundy.withValues(alpha: 0.5)),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(26, 10, 26, 0),
                  child: Row(
                    children: <Widget>[
                      const Spacer(),
                      Text(
                        'تخطي',
                        style: TextStyle(
                          fontFamily: kBody,
                          fontSize: 12,
                          letterSpacing: 0.4,
                          color: kCream.withValues(alpha: 0.45),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 26),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const SizedBox(
                          height: 300,
                          child: Center(child: _GlassStack()),
                        ),
                        const SizedBox(height: 34),
                        Text(
                          kOnboardingTitle,
                          style: const TextStyle(
                            fontFamily: kSerifBold,
                            fontSize: 34,
                            height: 1.5,
                            color: kCream,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          kOnboardingBody,
                          style: TextStyle(
                            fontFamily: kBody,
                            fontSize: 13,
                            height: 1.9,
                            color: kCream.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(26, 8, 26, 26),
                  child: Column(
                    children: <Widget>[
                      const _Dots(
                        active: 0,
                        color: kGoldLight,
                        track: Color(0x33F7EFE6),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        height: 56,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: <Color>[Color(0xFFF8EFE2), Color(0xFFE2D0B8)],
                          ),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: kGold.withValues(alpha: 0.55),
                            width: 0.9,
                          ),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.4),
                              blurRadius: 28,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(
                              'التالي',
                              style: TextStyle(
                                fontFamily: kBody,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                                color: kDeep,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Icon(
                              Icons.arrow_back_rounded,
                              size: 17,
                              color: kDeep,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const _LabelChip(label: 'الاتجاه ١ · سينمائي غامق', onDark: true),
        ],
      ),
    );
  }
}

class _GlassStack extends StatelessWidget {
  const _GlassStack();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      height: 300,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned(
            top: 8,
            child: _GlassRow(width: 250, index: 0, replied: true),
          ),
          Positioned(
            top: 106,
            child: _GlassRow(width: 274, index: 1, replied: false),
          ),
          Positioned(
            top: 204,
            child: _GlassRow(width: 242, index: 2, replied: true),
          ),
          Positioned(
            top: 74,
            left: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0x14C9A227),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: kGold.withValues(alpha: 0.35),
                  width: 0.8,
                ),
              ),
              child: Row(
                children: <Widget>[
                  const Icon(Icons.done_all_rounded, size: 12, color: kGoldLight),
                  const SizedBox(width: 5),
                  Text(
                    'تم الرد',
                    style: TextStyle(
                      fontFamily: kBody,
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: kGoldLight.withValues(alpha: 0.95),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassRow extends StatelessWidget {
  const _GlassRow({
    required this.width,
    required this.index,
    required this.replied,
  });

  final double width;
  final int index;
  final bool replied;

  @override
  Widget build(BuildContext context) {
    final _ChatData chat = _chats[index];
    return Container(
      width: width,
      padding: const EdgeInsets.fromLTRB(12, 13, 12, 13),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[Color(0x1AF7EFE6), Color(0x0DF7EFE6)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x24F7EFE6), width: 0.8),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: kGold.withValues(alpha: 0.45), width: 0.9),
              color: const Color(0x14C9A227),
            ),
            child: Icon(chat.icon, size: 14, color: kGoldLight),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text(
                      chat.channel,
                      style: TextStyle(
                        fontFamily: kBody,
                        fontSize: 9.5,
                        letterSpacing: 0.3,
                        color: kCream.withValues(alpha: 0.72),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 46,
                      height: 5,
                      decoration: BoxDecoration(
                        color: const Color(0x1FF7EFE6),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Container(
                  width: 120,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0x14F7EFE6),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ],
            ),
          ),
          if (replied)
            Text(
              'رد',
              style: TextStyle(
                fontFamily: kBody,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: kGold.withValues(alpha: 0.9),
              ),
            ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------- splash B ----

class _PhotoSplash extends StatelessWidget {
  const _PhotoSplash({this.photo});

  final ui.Image? photo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCream,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 470,
            child: _Photo(image: photo),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 470,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    const Color(0xB31C060C),
                    const Color(0x331C060C),
                    const Color(0x00FFFFFF),
                    kCream.withValues(alpha: 0.65),
                  ],
                  stops: const <double>[0, 0.3, 0.62, 1],
                ),
              ),
            ),
          ),
          Positioned(
            top: 396,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: kCream,
                borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Color(0x2E1C060C),
                    blurRadius: 40,
                    offset: Offset(0, -12),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Spacer(),
                  Center(
                    child: Container(
                      width: 42,
                      height: 3,
                      decoration: BoxDecoration(
                        color: kGold.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  Text(
                    'سكنا',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: kSerifBold,
                      fontSize: 74,
                      height: 1.05,
                      color: kInk,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: Text(
                      'للتطوير العقاري',
                      style: TextStyle(
                        fontFamily: kSerif,
                        fontSize: 15,
                        letterSpacing: 1.6,
                        color: kBurgundy.withValues(alpha: 0.82),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Center(child: _GoldRule(width: 56, opacity: 0.65)),
                  const SizedBox(height: 22),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 42),
                    child: Text(
                      'إدارة العملاء والوحدات والمحادثات',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: kBody,
                        fontSize: 12.5,
                        height: 1.9,
                        color: kInk.withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Center(
                    child: Container(
                      width: 60,
                      height: 2,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: <Color>[Color(0x00C9A227), kGold, Color(0x00C9A227)],
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          const _LabelChip(label: 'الاتجاه ٢ · معماري فوتوغرافي', onDark: false),
        ],
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({this.image, this.fit = BoxFit.cover});

  final ui.Image? image;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (image == null) {
      return const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[Color(0xFF6E5A4B), Color(0xFF3A2A24)],
          ),
        ),
      );
    }
    return RawImage(image: image, fit: fit, filterQuality: FilterQuality.high);
  }
}

// ---------------------------------------------------------- onboarding B ----

class _PhotoOnboarding extends StatelessWidget {
  const _PhotoOnboarding({this.photo});

  final ui.Image? photo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCream,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 400,
            child: _Photo(image: photo),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 400,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    const Color(0x991C060C),
                    const Color(0x1A1C060C),
                    kCream.withValues(alpha: 0.9),
                  ],
                  stops: const <double>[0, 0.42, 1],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(26, 10, 26, 0),
                  child: Row(
                    children: <Widget>[
                      const Spacer(),
                      Text(
                        'تخطي',
                        style: TextStyle(
                          fontFamily: kBody,
                          fontSize: 12,
                          color: kCream.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 26),
                const SizedBox(
                  height: 244,
                  child: Center(child: _PhotoCards()),
                ),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: kCream,
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(30)),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: Color(0x261C060C),
                          blurRadius: 34,
                          offset: Offset(0, -10),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.fromLTRB(26, 24, 26, 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                      Text(
                        kOnboardingTitle,
                        style: const TextStyle(
                          fontFamily: kSerifBold,
                          fontSize: 30,
                          height: 1.45,
                          color: kInk,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        kOnboardingBody,
                        style: TextStyle(
                          fontFamily: kBody,
                          fontSize: 13,
                          height: 1.85,
                          color: kInk.withValues(alpha: 0.62),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const _Dots(
                        active: 0,
                        color: kBurgundy,
                        track: Color(0xFFE4D6C8),
                      ),
                      const Spacer(),
                      Container(
                        height: 54,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: <Color>[Color(0xFF742034), kBurgundy],
                          ),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: kBurgundy.withValues(alpha: 0.28),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(
                              'التالي',
                              style: TextStyle(
                                fontFamily: kBody,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: kCream,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Icon(
                              Icons.arrow_back_rounded,
                              size: 17,
                              color: kCream,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  ),
                ),
              ],
            ),
          ),
          const _LabelChip(label: 'الاتجاه ٢ · معماري فوتوغرافي', onDark: false),
        ],
      ),
    );
  }
}

class _PhotoCards extends StatelessWidget {
  const _PhotoCards();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      height: 250,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned(top: 0, child: _IvoryRow(width: 248, index: 0, replied: true)),
          Positioned(top: 82, child: _IvoryRow(width: 272, index: 1, replied: false)),
          Positioned(top: 164, child: _IvoryRow(width: 240, index: 2, replied: true)),
        ],
      ),
    );
  }
}

class _IvoryRow extends StatelessWidget {
  const _IvoryRow({
    required this.width,
    required this.index,
    required this.replied,
  });

  final double width;
  final int index;
  final bool replied;

  @override
  Widget build(BuildContext context) {
    final _ChatData chat = _chats[index];
    return Container(
      width: width,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDFA),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x14000000), width: 0.6),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: kInk.withValues(alpha: 0.16),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFF3E7DA),
              border: Border.all(color: kGold.withValues(alpha: 0.35), width: 0.8),
            ),
            child: Icon(chat.icon, size: 14, color: kBurgundy),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  chat.channel,
                  style: TextStyle(
                    fontFamily: kBody,
                    fontSize: 9.5,
                    color: kInk.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 116,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9DCCC),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ],
            ),
          ),
          if (replied)
            Text(
              'رد',
              style: TextStyle(
                fontFamily: kBody,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: kBurgundy,
              ),
            ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------- splash C ----

class _ThreeDSplash extends StatelessWidget {
  const _ThreeDSplash();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCream,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[Color(0xFFFDF9F3), Color(0xFFF3E7DB), Color(0xFFEADCCC)],
                stops: <double>[0, 0.55, 1],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: <Widget>[
                const Spacer(flex: 4),
                SizedBox(
                  width: 356,
                  height: 336,
                  child: CustomPaint(painter: _ModelPainter()),
                ),
                const SizedBox(height: 4),
                ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (Rect bounds) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[Color(0xFF9A7628), Color(0xFFD8B96B), Color(0xFF8C6A22)],
                    stops: <double>[0, 0.5, 1],
                  ).createShader(bounds),
                  child: const Text(
                    'سكنا',
                    style: TextStyle(
                      fontFamily: kDisplay,
                      fontSize: 76,
                      height: 1.1,
                      letterSpacing: 2,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'للتطوير العقاري',
                  style: TextStyle(
                    fontFamily: kSerif,
                    fontSize: 14,
                    letterSpacing: 1.6,
                    color: kBurgundy.withValues(alpha: 0.75),
                  ),
                ),
                const SizedBox(height: 22),
                Center(child: _GoldRule(width: 60, opacity: 0.7)),
                const SizedBox(height: 18),
                Text(
                  'إدارة العملاء والوحدات والمحادثات',
                  style: TextStyle(
                    fontFamily: kBody,
                    fontSize: 12,
                    height: 1.8,
                    color: kInk.withValues(alpha: 0.55),
                  ),
                ),
                const Spacer(flex: 5),
                Container(
                  width: 56,
                  height: 2,
                  decoration: BoxDecoration(
                    color: kGold.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          const _LabelChip(label: 'الاتجاه ٣ · ثلاثي الأبعاد فخم', onDark: false),
        ],
      ),
    );
  }
}

/// Two architectural volumes on a plinth, lit softly from the top left.
class _ModelPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width / 320;
    canvas.scale(s);

    // Long soft ground shadow.
    final Paint shadow = Paint()
      ..color = kInk.withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(168, 268), width: 240, height: 34),
      shadow,
    );

    // Plinth.
    _box(
      canvas,
      left: 44,
      top: 236,
      width: 236,
      height: 26,
      depth: 10,
      topColor: const Color(0xFFFFFCF7),
      frontColor: const Color(0xFFE6D6C4),
      sideColor: const Color(0xFFD3BEA8),
    );

    // Back volume.
    _box(
      canvas,
      left: 158,
      top: 108,
      width: 96,
      height: 128,
      depth: 18,
      topColor: const Color(0xFFFFFDF9),
      frontColor: const Color(0xFFF0E3D4),
      sideColor: const Color(0xFFD9C4AE),
    );

    // Front volume.
    _box(
      canvas,
      left: 62,
      top: 152,
      width: 100,
      height: 84,
      depth: 18,
      topColor: const Color(0xFFFFFEFA),
      frontColor: const Color(0xFFF6EBDD),
      sideColor: const Color(0xFFDCC8B2),
    );

    // Burgundy reveal on the front volume: door and window.
    final Paint glass = Paint()..color = kBurgundy.withValues(alpha: 0.88);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(96, 188, 24, 48),
        const Radius.circular(2),
      ),
      glass,
    );
    canvas.drawRect(const Rect.fromLTWH(132, 176, 18, 22), glass);

    final Paint goldLine = Paint()
      ..color = kGold.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    canvas.drawRect(const Rect.fromLTWH(132, 176, 18, 22), goldLine);
    canvas.drawLine(const Offset(96, 188), const Offset(120, 188), goldLine);

    // Warm glow behind the volumes, soft-edged so no panel edge shows.
    final Paint glow = Paint()
      ..shader = ui.Gradient.radial(
        const Offset(120, 150),
        190,
        <Color>[Colors.white.withValues(alpha: 0.5), Colors.white.withValues(alpha: 0)],
      );
    canvas.drawRect(const Rect.fromLTWH(0, 0, 320, 340), glow);
  }

  void _box(
    Canvas canvas, {
    required double left,
    required double top,
    required double width,
    required double height,
    required double depth,
    required Color topColor,
    required Color frontColor,
    required Color sideColor,
  }) {
    final double dx = depth * 0.62;
    final double dy = depth * 0.62;

    final Path side = Path()
      ..moveTo(left + width, top)
      ..lineTo(left + width + dx, top - dy)
      ..lineTo(left + width + dx, top - dy + height)
      ..lineTo(left + width, top + height)
      ..close();
    canvas.drawPath(
      side,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(left + width, top),
          Offset(left + width + dx, top + height),
          <Color>[sideColor, const Color(0xFFC3AC95)],
        ),
    );

    final Path front = Path()
      ..addRect(Rect.fromLTWH(left, top, width, height));
    canvas.drawPath(
      front,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(left, top),
          Offset(left + width, top + height),
          <Color>[topColor, frontColor],
        ),
    );

    final Path roof = Path()
      ..moveTo(left, top)
      ..lineTo(left + dx, top - dy)
      ..lineTo(left + width + dx, top - dy)
      ..lineTo(left + width, top)
      ..close();
    canvas.drawPath(
      roof,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(left, top - dy),
          Offset(left + width, top),
          <Color>[const Color(0xFFFFFFFF), topColor],
        ),
    );

    final Paint gold = Paint()
      ..color = kGold.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;
    canvas.drawPath(roof, gold);
    canvas.drawLine(Offset(left + width, top), Offset(left + width, top + height), gold);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------- onboarding C ----

class _ThreeDOnboarding extends StatelessWidget {
  const _ThreeDOnboarding();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCream,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[Color(0xFFFDF9F3), Color(0xFFF4E9DD), Color(0xFFEDE0D1)],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(26, 10, 26, 0),
                  child: Row(
                    children: <Widget>[
                      const Spacer(),
                      Text(
                        'تخطي',
                        style: TextStyle(
                          fontFamily: kBody,
                          fontSize: 12,
                          color: kInk.withValues(alpha: 0.45),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 26),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const SizedBox(
                          height: 300,
                          child: Center(child: _IvoryStack()),
                        ),
                        const SizedBox(height: 34),
                        Text(
                          kOnboardingTitle,
                          style: const TextStyle(
                            fontFamily: kDisplay,
                            fontSize: 29,
                            height: 1.45,
                            color: kInk,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          kOnboardingBody,
                          style: TextStyle(
                            fontFamily: kBody,
                            fontSize: 13,
                            height: 1.9,
                            color: kInk.withValues(alpha: 0.58),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(26, 8, 26, 26),
                  child: Column(
                    children: <Widget>[
                      const _Dots(
                        active: 0,
                        color: kBurgundy,
                        track: Color(0xFFE0D2C2),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        height: 56,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: <Color>[Color(0xFF742034), kBurgundy],
                          ),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: kGold.withValues(alpha: 0.35),
                            width: 0.9,
                          ),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: kBurgundy.withValues(alpha: 0.3),
                              blurRadius: 28,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(
                              'التالي',
                              style: TextStyle(
                                fontFamily: kBody,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                                color: kCream,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Icon(
                              Icons.arrow_back_rounded,
                              size: 17,
                              color: kCream,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const _LabelChip(label: 'الاتجاه ٣ · ثلاثي الأبعاد فخم', onDark: false),
        ],
      ),
    );
  }
}

class _IvoryStack extends StatelessWidget {
  const _IvoryStack();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      height: 300,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned(
            top: 4,
            child: _Card3D(width: 246, index: 0, replied: true, lift: 0.16),
          ),
          Positioned(
            top: 102,
            child: _Card3D(width: 272, index: 1, replied: false, lift: 0.22),
          ),
          Positioned(
            top: 200,
            child: _Card3D(width: 240, index: 2, replied: true, lift: 0.16),
          ),
        ],
      ),
    );
  }
}

class _Card3D extends StatelessWidget {
  const _Card3D({
    required this.width,
    required this.index,
    required this.replied,
    required this.lift,
  });

  final double width;
  final int index;
  final bool replied;
  final double lift;

  @override
  Widget build(BuildContext context) {
    final _ChatData chat = _chats[index];
    return Container(
      width: width,
      padding: const EdgeInsets.fromLTRB(12, 13, 12, 13),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFFFFFF), Color(0xFFFBF4EC)],
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white, width: 1),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: kInk.withValues(alpha: lift),
            blurRadius: 30,
            spreadRadius: -4,
            offset: const Offset(0, 16),
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.9),
            blurRadius: 6,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[Color(0xFF8A3247), kBurgundy],
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: kBurgundy.withValues(alpha: 0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(chat.icon, size: 15, color: kCream),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  chat.channel,
                  style: TextStyle(
                    fontFamily: kBody,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w600,
                    color: kInk.withValues(alpha: 0.62),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 116,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEADCCB),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ],
            ),
          ),
          if (replied)
            Text(
              'رد',
              style: TextStyle(
                fontFamily: kBody,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: kBurgundy.withValues(alpha: 0.9),
              ),
            ),
        ],
      ),
    );
  }
}
