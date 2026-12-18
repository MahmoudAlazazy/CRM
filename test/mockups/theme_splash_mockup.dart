import 'package:material_ui/material_ui.dart';

import 'package:sakna_crm/core/theme/app_palette.dart';

/// Mockup only: direction A (cinematic) driven by the app palette, so the
/// splash and onboarding repaint with whichever theme the user picked.
/// Nothing here is wired into the app yet.

const String kDisplay = 'ReemKufi';
const String kSerif = 'Amiri';
const String kSerifBold = 'AmiriBold';
const String kBody = 'Cairo';

const String kOnboardingTitle = 'كل محادثاتك في مكان واحد';
const String kOnboardingBody =
    'واتساب والرسائل والتعليقات بتوصل في صندوق واحد، وترد على العميل من شاشة واحدة من غير ما تتنقل بين تطبيقات.';

Color _mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;
Color _lighten(Color c, double t) => _mix(c, const Color(0xFFFFFFFF), t);
Color _darken(Color c, double t) => _mix(c, const Color(0xFF000000), t);

/// Every colour the direction-A screens need, derived from one palette.
class ThemeSkin {
  ThemeSkin(this.palette)
    : dark = palette.background.computeLuminance() < 0.25;

  final AppPalette palette;
  final bool dark;

  late final Color bgTop = dark
      ? _mix(palette.surface, palette.primary, 0.45)
      : _lighten(palette.background, 0.55);
  late final Color bgMid = dark
      ? _darken(palette.primary, 0.08)
      : palette.background;
  late final Color bgBottom = dark
      ? _darken(palette.primary, 0.58)
      : _mix(palette.background, palette.primary, 0.16);

  late final Color glowA = palette.gold.withValues(alpha: dark ? 0.20 : 0.18);
  late final Color glowB = dark
      ? palette.secondary.withValues(alpha: 0.55)
      : palette.primary.withValues(alpha: 0.10);

  late final Color frame = dark
      ? palette.gold.withValues(alpha: 0.22)
      : palette.primary.withValues(alpha: 0.14);

  late final List<Color> wordGradient = dark
      ? <Color>[_lighten(palette.textPrimary, 0.0), _mix(palette.textPrimary, palette.gold, 0.45)]
      : <Color>[palette.primary, _mix(palette.primary, palette.gold, 0.55)];

  late final Color mark = dark
      ? palette.gold.withValues(alpha: 0.92)
      : palette.primary.withValues(alpha: 0.8);

  late final Color accent = dark ? palette.gold : palette.primary;
  late final Color title = dark ? _lighten(palette.textPrimary, 0.05) : palette.textPrimary;
  late final Color body = dark
      ? palette.textPrimary.withValues(alpha: 0.60)
      : palette.textSecondary;
  late final Color faint = dark
      ? palette.textMuted.withValues(alpha: 0.55)
      : palette.textMuted.withValues(alpha: 0.75);

  late final Color card = dark ? _mix(palette.surface, palette.primary, 0.15) : palette.surface;
  late final Color cardBorder = dark
      ? palette.border.withValues(alpha: 0.55)
      : palette.border;
  late final Color cardShadow = dark
      ? const Color(0xFF000000).withValues(alpha: 0.45)
      : palette.primary.withValues(alpha: 0.14);

  late final Color chipBg = dark ? palette.mintChip : palette.mintChip;
  late final Color chipText = dark ? _lighten(palette.accent, 0.55) : palette.accent;

  late final List<Color> buttonGradient = dark
      ? <Color>[_lighten(palette.gold, 0.55), _mix(palette.gold, palette.background, 0.15)]
      : <Color>[palette.primary, _darken(palette.primary, 0.25)];
  late final Color buttonText = dark ? _darken(palette.primary, 0.2) : palette.textOnPrimary;

  String get label => '${palette.label} · ${dark ? 'غامق' : 'فاتح'}';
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

class _GoldRule extends StatelessWidget {
  const _GoldRule({this.width = 64, required this.color});

  final double width;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(width: width, height: 1, color: color);
  }
}

class _LabelChip extends StatelessWidget {
  const _LabelChip({required this.label, required this.skin});

  final String label;
  final ThemeSkin skin;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 10,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
          decoration: BoxDecoration(
            color: skin.dark
                ? const Color(0xFF000000).withValues(alpha: 0.28)
                : const Color(0xFFFFFFFF).withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: skin.frame, width: 0.8),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: kBody,
              fontSize: 9.5,
              height: 1.2,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
              color: skin.dark ? _lighten(skin.palette.gold, 0.5) : skin.palette.primary,
            ),
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.active, required this.color, required this.track});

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

/// Hairline house drawn with a single stroke.
class _LineMark extends CustomPainter {
  const _LineMark(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Paint stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeJoin = StrokeJoin.miter
      ..strokeCap = StrokeCap.square;

    canvas.drawPath(
      Path()
        ..moveTo(w * 0.06, h * 0.46)
        ..lineTo(w * 0.5, h * 0.1)
        ..lineTo(w * 0.94, h * 0.46),
      stroke,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.16, h * 0.42)
        ..lineTo(w * 0.16, h * 0.92)
        ..lineTo(w * 0.84, h * 0.92)
        ..lineTo(w * 0.84, h * 0.42),
      stroke,
    );
    canvas.drawRect(Rect.fromLTWH(w * 0.42, h * 0.62, w * 0.16, h * 0.3), stroke);
    canvas.drawCircle(Offset(w * 0.5, h * 0.03), 1.8, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _LineMark oldDelegate) => oldDelegate.color != color;
}

class _Backdrop extends StatelessWidget {
  const _Backdrop({required this.skin, required this.child});

  final ThemeSkin skin;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: skin.bgMid,
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[skin.bgTop, skin.bgMid, skin.bgBottom],
                stops: const <double>[0, 0.45, 1],
              ),
            ),
          ),
          Positioned(
            top: -150,
            right: -110,
            child: _Halo(size: 440, color: skin.glowA),
          ),
          Positioned(
            bottom: -140,
            left: -120,
            child: _Halo(size: 400, color: skin.glowB),
          ),
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: skin.frame, width: 0.8),
                ),
              ),
            ),
          ),
          if (skin.dark)
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: 0.9,
                    colors: <Color>[
                      const Color(0x00000000),
                      const Color(0x00000000),
                      _darken(skin.palette.primary, 0.6).withValues(alpha: 0.75),
                    ],
                    stops: const <double>[0, 0.55, 1],
                  ),
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- splash ----

class ThemeSplash extends StatelessWidget {
  const ThemeSplash({required this.skin, this.showLabel = true, super.key});

  final ThemeSkin skin;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    return _Backdrop(
      skin: skin,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          SafeArea(
            child: Column(
              children: <Widget>[
                const Spacer(flex: 6),
                SizedBox(
                  width: 78,
                  height: 78,
                  child: CustomPaint(painter: _LineMark(skin.mark)),
                ),
                const SizedBox(height: 26),
                ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (Rect bounds) => LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: skin.wordGradient,
                  ).createShader(bounds),
                  child: const Text(
                    'سكنا',
                    style: TextStyle(
                      fontFamily: kSerifBold,
                      fontSize: 96,
                      height: 1.0,
                      color: Color(0xFFFFFFFF),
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
                    color: skin.accent.withValues(alpha: 0.92),
                  ),
                ),
                const SizedBox(height: 32),
                _GoldRule(width: 84, color: skin.accent.withValues(alpha: 0.45)),
                const SizedBox(height: 22),
                Text(
                  'إدارة العملاء والوحدات والمحادثات',
                  style: TextStyle(
                    fontFamily: kBody,
                    fontSize: 12,
                    height: 1.7,
                    letterSpacing: 0.3,
                    color: skin.body,
                  ),
                ),
                const Spacer(flex: 7),
                Container(
                  width: 54,
                  height: 2,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: <Color>[
                        skin.accent.withValues(alpha: 0),
                        skin.accent,
                        skin.accent.withValues(alpha: 0),
                      ],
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
                    color: skin.faint,
                  ),
                ),
                const SizedBox(height: 18),
              ],
            ),
          ),
          if (showLabel) _LabelChip(label: skin.label, skin: skin),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------ onboarding ----

class ThemeOnboarding extends StatelessWidget {
  const ThemeOnboarding({required this.skin, super.key});

  final ThemeSkin skin;

  @override
  Widget build(BuildContext context) {
    return _Backdrop(
      skin: skin,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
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
                          color: skin.faint,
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
                        SizedBox(
                          height: 300,
                          child: Center(child: _MessageStack(skin: skin)),
                        ),
                        const SizedBox(height: 34),
                        Text(
                          kOnboardingTitle,
                          style: TextStyle(
                            fontFamily: kSerifBold,
                            fontSize: 34,
                            height: 1.5,
                            color: skin.title,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          kOnboardingBody,
                          style: TextStyle(
                            fontFamily: kBody,
                            fontSize: 13,
                            height: 1.9,
                            color: skin.body,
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
                      _Dots(
                        active: 0,
                        color: skin.accent,
                        track: skin.faint.withValues(alpha: 0.45),
                      ),
                      const SizedBox(height: 24),
                      Container(
                        height: 56,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: skin.buttonGradient),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: skin.accent.withValues(alpha: 0.55),
                            width: 0.9,
                          ),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: skin.dark
                                  ? const Color(0xFF000000).withValues(alpha: 0.45)
                                  : skin.palette.primary.withValues(alpha: 0.22),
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
                                color: skin.buttonText,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Icon(Icons.arrow_back_rounded, size: 17, color: skin.buttonText),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _LabelChip(label: skin.label, skin: skin),
        ],
      ),
    );
  }
}

class _MessageStack extends StatelessWidget {
  const _MessageStack({required this.skin});

  final ThemeSkin skin;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      height: 300,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned(top: 8, child: _MessageRow(skin: skin, width: 250, channel: 'واتساب', replied: true)),
          Positioned(top: 106, child: _MessageRow(skin: skin, width: 274, channel: 'رسالة', replied: false)),
          Positioned(top: 204, child: _MessageRow(skin: skin, width: 242, channel: 'مكالمة', replied: true)),
        ],
      ),
    );
  }
}

class _MessageRow extends StatelessWidget {
  const _MessageRow({
    required this.skin,
    required this.width,
    required this.channel,
    required this.replied,
  });

  final ThemeSkin skin;
  final double width;
  final String channel;
  final bool replied;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 82,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: skin.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: skin.cardBorder, width: 0.8),
        boxShadow: <BoxShadow>[
          BoxShadow(color: skin.cardShadow, blurRadius: 26, offset: const Offset(0, 12)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: skin.chipBg,
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Text(
                  channel,
                  style: TextStyle(
                    fontFamily: kBody,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: skin.chipText,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                replied ? 'تم الرد' : 'جديد',
                style: TextStyle(
                  fontFamily: kBody,
                  fontSize: 9,
                  color: replied ? skin.faint : skin.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Container(
            width: width * 0.55,
            height: 6,
            decoration: BoxDecoration(
              color: skin.title.withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 7),
          Container(
            width: width * 0.34,
            height: 6,
            decoration: BoxDecoration(
              color: skin.title.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ],
      ),
    );
  }
}
