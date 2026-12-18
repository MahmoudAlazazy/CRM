import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:sakna_crm/core/theme/app_colors.dart';
import 'package:sakna_crm/core/theme/app_palette.dart';
import 'package:sakna_crm/core/theme/app_typography.dart';

// Big titles need air for Arabic ascenders and descenders.
const double _titleHeight = 1.55;

/// Three art directions for the auth screens, drawn only to be looked at.
///
/// A: the blob owns the top half and the white sheet grows out of its wave.
/// B: a small blob ornament, a huge title on white, and a card with deep shadow.
/// C: the whole screen is sky and the white sheet rises into it with a wave.

const double _w = 390;
const double _h = 844;

class _Wave extends CustomClipper<Path> {
  const _Wave({this.amplitude = 0.06, this.flip = false});

  final double amplitude;
  final bool flip;

  @override
  Path getClip(Size size) {
    final double w = size.width;
    final double h = size.height;
    final double a = h * amplitude;
    final Path path = Path();
    if (!flip) {
      path
        ..moveTo(0, 0)
        ..lineTo(w, 0)
        ..lineTo(w, h - a * 1.4)
        ..cubicTo(w * 0.74, h - a * 0.2, w * 0.46, h + a * 0.4, w * 0.24, h - a * 1.1)
        ..cubicTo(w * 0.12, h - a * 1.7, w * 0.06, h - a * 1.2, 0, h - a * 1.9)
        ..close();
    } else {
      path
        ..moveTo(0, h)
        ..lineTo(w, h)
        ..lineTo(w, a * 1.6)
        ..cubicTo(w * 0.7, a * 0.4, w * 0.4, a * 2.0, w * 0.2, a * 0.9)
        ..cubicTo(w * 0.1, a * 0.4, w * 0.05, a * 1.2, 0, a * 0.7)
        ..close();
    }
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.hint, this.obscure = false});

  final String label;
  final String hint;
  final bool obscure;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(label, style: AppTypography.label.copyWith(fontSize: 11.5)),
        const SizedBox(height: 8),
        Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            obscure ? '••••••••' : hint,
            style: AppTypography.body.copyWith(
              color: AppColors.textMuted,
              fontSize: 12.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _Button extends StatelessWidget {
  const _Button({required this.label, this.gold = false});

  final String label;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: gold ? AppColors.gold : AppColors.secondary,
        borderRadius: BorderRadius.circular(14),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: (gold ? AppColors.gold : AppColors.primary)
                .withValues(alpha: 0.28),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Text(
        label,
        style: AppTypography.button.copyWith(
          fontSize: 14,
          color: gold ? AppColors.textPrimary : AppColors.textOnPrimary,
        ),
      ),
    );
  }
}

Widget _phone(Widget child) => Directionality(
      textDirection: TextDirection.rtl,
      child: SizedBox(
        width: _w,
        height: _h,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: ColoredBox(color: AppColors.background, child: child),
        ),
      ),
    );

// ---------------------------------------------------------------- direction A

Widget directionALogin() => _phone(
      Stack(
        children: <Widget>[
          // The blob owns the top half; the sheet grows out of its wave.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 430,
            child: ClipPath(
              clipper: const _Wave(amplitude: 0.07),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[AppColors.headerChip, AppColors.primary],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(26, 92, 26, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('سكنا',
                          style: AppTypography.eyebrow.copyWith(
                            fontSize: 12,
                            color: AppColors.gold,
                          )),
                      const SizedBox(height: 10),
                      Text('كل عميل.\nخطوة جاية واضحة.',
                          style: AppTypography.heroTitle.copyWith(
                            fontSize: 34,
                            height: _titleHeight,
                            color: AppColors.textOnPrimary,
                          )),
                      const SizedBox(height: 10),
                      Text('ادخل بحساب الشغل وابدأ يومك.',
                          style: AppTypography.bodyOnPrimary.copyWith(
                            fontSize: 12,
                          )),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 336,
            left: 18,
            right: 18,
            child: Container(
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.18),
                    blurRadius: 28,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text('تسجيل الدخول',
                      style: AppTypography.screenTitle.copyWith(fontSize: 20)),
                  const SizedBox(height: 14),
                  const _Field(label: 'البريد الإلكتروني', hint: 'sales@example.com'),
                  const SizedBox(height: 12),
                  const _Field(
                      label: 'كلمة المرور', hint: '••••••••', obscure: true),
                  const SizedBox(height: 16),
                  const _Button(label: 'دخول'),
                  const SizedBox(height: 12),
                  Text('نسيت كلمة المرور؟',
                      textAlign: TextAlign.center,
                      style: AppTypography.button.copyWith(
                        fontSize: 12,
                        color: AppColors.secondary,
                      )),
                  const SizedBox(height: 6),
                  Text('سجّل شركتك',
                      textAlign: TextAlign.center,
                      style: AppTypography.caption.copyWith(
                        fontSize: 11.5,
                        color: AppColors.textSecondary,
                      )),
                ],
              ),
            ),
          ),
        ],
      ),
    );

Widget directionACode() => _phone(
      Stack(
        children: <Widget>[
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 360,
            child: ClipPath(
              clipper: const _Wave(amplitude: 0.07),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[AppColors.headerChip, AppColors.primary],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(26, 100, 26, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('استعادة الحساب',
                          style: AppTypography.eyebrow.copyWith(
                              fontSize: 12, color: AppColors.gold)),
                      const SizedBox(height: 10),
                      Text('كود التحقق',
                          style: AppTypography.heroTitle.copyWith(
                            fontSize: 32,
                            color: AppColors.textOnPrimary,
                          )),
                      const SizedBox(height: 8),
                      Text('بعتنالك ٦ أرقام على بريدك.',
                          style: AppTypography.bodyOnPrimary
                              .copyWith(fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 292,
            left: 18,
            right: 18,
            child: Container(
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.18),
                    blurRadius: 28,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text('الكود اتبعت على owner@sakna.dev',
                      style: AppTypography.caption.copyWith(fontSize: 11)),
                  const SizedBox(height: 14),
                  const _Field(label: 'كود التحقق', hint: '000000'),
                  const SizedBox(height: 12),
                  const _Field(
                      label: 'كلمة المرور الجديدة',
                      hint: '••••••••',
                      obscure: true),
                  const SizedBox(height: 16),
                  const _Button(label: 'تعيين كلمة المرور'),
                  const SizedBox(height: 10),
                  Text('ابعته تاني بعد 60 ثانية',
                      textAlign: TextAlign.center,
                      style: AppTypography.caption
                          .copyWith(fontSize: 11, color: AppColors.textMuted)),
                ],
              ),
            ),
          ),
        ],
      ),
    );

// ---------------------------------------------------------------- direction B

Widget directionBLogin() => _phone(
      Stack(
        children: <Widget>[
          // A small blob ornament, not a hero.
          Positioned(
            top: -70,
            left: -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    AppColors.primary.withValues(alpha: 0.18),
                    AppColors.primary.withValues(alpha: 0.04),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 60,
            right: -40,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.gold.withValues(alpha: 0.20),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(26, 96, 26, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text('سكنا',
                    style: AppTypography.eyebrow.copyWith(
                        fontSize: 12, color: AppColors.secondary)),
                const SizedBox(height: 14),
                Text('ادخل،\nوكمّل من حيث ما وقفت.',
                    style: AppTypography.heroTitle.copyWith(
                      fontSize: 36,
                      height: _titleHeight,
                      color: AppColors.textPrimary,
                    )),
                const SizedBox(height: 10),
                Text('كل عملائك وميعادك في مكان واحد.',
                    style: AppTypography.body.copyWith(fontSize: 12)),
                const SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.border),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: AppColors.textPrimary.withValues(alpha: 0.14),
                        blurRadius: 34,
                        offset: const Offset(0, 20),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const _Field(
                          label: 'البريد الإلكتروني', hint: 'sales@example.com'),
                      const SizedBox(height: 12),
                      const _Field(
                          label: 'كلمة المرور',
                          hint: '••••••••',
                          obscure: true),
                      const SizedBox(height: 16),
                      const _Button(label: 'دخول', gold: true),
                      const SizedBox(height: 12),
                      Text('نسيت كلمة المرور؟',
                          textAlign: TextAlign.center,
                          style: AppTypography.button.copyWith(
                              fontSize: 12, color: AppColors.secondary)),
                    ],
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(bottom: 40),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Container(height: 1, color: AppColors.gold),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text('سجّل شركتك',
                            style: AppTypography.caption.copyWith(
                                fontSize: 11.5,
                                color: AppColors.textSecondary)),
                      ),
                      Expanded(
                        child: Container(height: 1, color: AppColors.gold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

Widget directionBCode() => _phone(
      Stack(
        children: <Widget>[
          Positioned(
            top: -80,
            right: -50,
            child: Container(
              width: 210,
              height: 210,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.10),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(26, 96, 26, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text('استعادة الحساب',
                    style: AppTypography.eyebrow.copyWith(
                        fontSize: 12, color: AppColors.secondary)),
                const SizedBox(height: 14),
                Text('الكود\nوالكلمة الجديدة.',
                    style: AppTypography.heroTitle.copyWith(
                      fontSize: 34,
                      height: _titleHeight,
                      color: AppColors.textPrimary,
                    )),
                const SizedBox(height: 10),
                Text('بعتنالك ٦ أرقام على owner@sakna.dev',
                    style: AppTypography.body.copyWith(fontSize: 12)),
                const SizedBox(height: 26),
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.border),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: AppColors.textPrimary.withValues(alpha: 0.14),
                        blurRadius: 34,
                        offset: const Offset(0, 20),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const _Field(label: 'كود التحقق', hint: '000000'),
                      const SizedBox(height: 12),
                      const _Field(
                          label: 'كلمة المرور الجديدة',
                          hint: '••••••••',
                          obscure: true),
                      const SizedBox(height: 16),
                      const _Button(label: 'تعيين كلمة المرور', gold: true),
                      const SizedBox(height: 10),
                      Text('ابعته تاني بعد 60 ثانية',
                          textAlign: TextAlign.center,
                          style: AppTypography.caption.copyWith(
                              fontSize: 11, color: AppColors.textMuted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

// ---------------------------------------------------------------- direction C

Widget _skySheet({required Widget hero, required Widget sheet}) => _phone(
      Stack(
        children: <Widget>[
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[AppColors.headerChip, AppColors.primary],
                ),
              ),
            ),
          ),
          Positioned(
            top: 70,
            left: 0,
            right: 0,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 26),
              child: hero,
            ),
          ),
          Positioned(
            top: 250,
            left: 0,
            right: 0,
            bottom: 0,
            child: ClipPath(
              clipper: const _Wave(amplitude: 0.05, flip: true),
              child: ColoredBox(
                color: AppColors.background,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(26, 70, 26, 0),
                  child: sheet,
                ),
              ),
            ),
          ),
        ],
      ),
    );

Widget directionCLogin() => _skySheet(
      hero: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('سكنا',
              style: AppTypography.eyebrow.copyWith(
                  fontSize: 12, color: AppColors.gold)),
          const SizedBox(height: 12),
          Text('دخول سريع،\nوشغل واضح.',
              style: AppTypography.heroTitle.copyWith(
                fontSize: 32,
                height: _titleHeight,
                color: AppColors.textOnPrimary,
              )),
        ],
      ),
      sheet: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('تسجيل الدخول',
              style: AppTypography.screenTitle.copyWith(
                  fontSize: 22, color: AppColors.textPrimary)),
          const SizedBox(height: 6),
          Text('ادخل بحساب الشغل.',
              style: AppTypography.body.copyWith(fontSize: 12)),
          const SizedBox(height: 22),
          const _Field(label: 'البريد الإلكتروني', hint: 'sales@example.com'),
          const SizedBox(height: 12),
          const _Field(label: 'كلمة المرور', hint: '••••••••', obscure: true),
          const SizedBox(height: 18),
          const _Button(label: 'دخول'),
          const SizedBox(height: 12),
          Text('نسيت كلمة المرور؟',
              textAlign: TextAlign.center,
              style: AppTypography.button
                  .copyWith(fontSize: 12, color: AppColors.secondary)),
        ],
      ),
    );

Widget directionCCode() => _skySheet(
      hero: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('استعادة الحساب',
              style: AppTypography.eyebrow.copyWith(
                  fontSize: 12, color: AppColors.gold)),
          const SizedBox(height: 12),
          Text('كود التحقق',
              style: AppTypography.heroTitle.copyWith(
                fontSize: 32,
                color: AppColors.textOnPrimary,
              )),
        ],
      ),
      sheet: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text('بعتنالك ٦ أرقام على owner@sakna.dev',
              style: AppTypography.caption.copyWith(fontSize: 11.5)),
          const SizedBox(height: 18),
          const _Field(label: 'كود التحقق', hint: '000000'),
          const SizedBox(height: 12),
          const _Field(
              label: 'كلمة المرور الجديدة', hint: '••••••••', obscure: true),
          const SizedBox(height: 18),
          const _Button(label: 'تعيين كلمة المرور'),
          const SizedBox(height: 12),
          Text('ابعته تاني بعد 60 ثانية',
              textAlign: TextAlign.center,
              style: AppTypography.caption
                  .copyWith(fontSize: 11, color: AppColors.textMuted)),
        ],
      ),
    );

/// Wraps a direction so the palette is the approved sky one while it renders.
Widget onSky(Widget child) => child;

void applySky() => AppColors.apply(AppPalette.sky);
