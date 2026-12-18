import 'package:material_ui/material_ui.dart';

import 'package:sakna_crm/core/theme/app_colors.dart';
import 'package:sakna_crm/core/theme/app_spacing.dart';
import 'package:sakna_crm/core/theme/app_typography.dart';
import 'package:sakna_crm/core/widgets/app_card.dart';
import 'package:sakna_crm/core/widgets/app_page_header.dart';
import 'package:sakna_crm/core/widgets/app_status_chip.dart';

class PlansMockup extends StatelessWidget {
  const PlansMockup({
    this.scrollOffset = 0,
    this.yearly = false,
    this.startAtPro = false,
    this.onlyPro = false,
    super.key,
  });

  final double scrollOffset;
  final bool yearly;

  /// Mockup only: starts the plan row at the professional card.
  final bool startAtPro;

  /// Mockup only: shows the professional card alone, as it appears when the
  /// row is scrolled to its end.
  final bool onlyPro;

  static const List<PlanCard> plans = <PlanCard>[
    PlanCard(
      name: 'أساسي',
      monthly: 2500,
      yearly: 25000,
      limits: <String>['5 مستخدمين', '2,000 عميل', '5,000 رسالة/شهر'],
    ),
    PlanCard(
      name: 'نمو',
      monthly: 5000,
      yearly: 50000,
      limits: <String>['15 مستخدم', '10,000 عميل', '20,000 رسالة/شهر'],
      features: <String>['أتمتة وبث'],
      popular: true,
    ),
    PlanCard(
      name: 'احترافي',
      monthly: 9000,
      yearly: 90000,
      limits: <String>['مستخدمين بلا حد', 'عملاء بلا حد', 'رسائل بلا حد'],
      features: <String>['ذكاء اصطناعي', 'تكاملات', 'دعم أولوية'],
      contactOnly: true,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        controller: ScrollController(initialScrollOffset: scrollOffset),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
              barTitle: 'حسابي',
              eyebrow: 'الإعدادات',
              headline: 'الاشتراك والباقات',
              description: 'باقتك الحالية، والباقات المتاحة، والخصم السنوي.',
              leadingIcon: Icons.chevron_left_rounded,
              onLeading: () {},
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                26,
                AppSpacing.page,
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const CurrentPlanCard(),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: <Widget>[
                      Text('الباقات', style: AppTypography.sectionTitle),
                      const Spacer(),
                      PeriodSwitch(yearly: yearly),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  SizedBox(
                    height: 300,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      reverse: startAtPro,
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      itemCount: onlyPro ? 1 : plans.length,
                      separatorBuilder: (BuildContext _, int __) =>
                          const SizedBox(width: 10),
                      itemBuilder: (BuildContext context, int index) =>
                          PlanCardView(
                            plan: onlyPro ? plans.last : plans[index],
                            yearly: yearly,
                          ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const DiscountCard(),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'الأسعار والحدود محفوظة في قاعدة البيانات، وبيعدّلها مسؤول المنصة.',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CurrentPlanCard extends StatelessWidget {
  const CurrentPlanCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppSpacing.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              AppStatusChip(
                label: 'باقتك الحالية',
                background: AppColors.headerChip,
                foreground: AppColors.textOnPrimary,
              ),
              const Spacer(),
              Text(
                'تجربة مجانية',
                style: AppTypography.captionStrong.copyWith(
                  color: AppColors.textOnPrimaryMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '30 يوم',
            style: AppTypography.metric.copyWith(color: AppColors.textOnPrimary),
          ),
          const SizedBox(height: 2),
          Text(
            'باقي 21 يوم · تنتهي 17 يناير 2027',
            style: AppTypography.caption.copyWith(
              color: AppColors.textOnPrimaryMuted,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: 0.3,
              minHeight: AppSpacing.progressBarHeight,
              backgroundColor: AppColors.headerSegment,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.mint),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              _HeroButton(label: 'اشترك دلوقتي', filled: true),
              const SizedBox(width: 8),
              _HeroButton(label: 'مقارنة الباقات', filled: false),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroButton extends StatelessWidget {
  const _HeroButton({required this.label, required this.filled});

  final String label;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: filled ? AppColors.mint : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: filled
              ? null
              : Border.all(color: AppColors.headerDivider, width: 1),
        ),
        child: Text(
          label,
          style: AppTypography.button.copyWith(
            fontSize: 12,
            color: filled ? AppColors.primary : AppColors.textOnPrimary,
          ),
        ),
      ),
    );
  }
}

class PeriodSwitch extends StatelessWidget {
  const PeriodSwitch({required this.yearly, super.key});

  final bool yearly;

  /// Mockup only: starts the plan row at the professional card.

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.neutralTint,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: <Widget>[
          _Pill(label: 'شهري', active: !yearly),
          _Pill(label: 'سنوي', active: yearly),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.active});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: active ? AppColors.surface : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: active ? AppTypography.captionStrong : AppTypography.caption,
      ),
    );
  }
}

class DiscountCard extends StatelessWidget {
  const DiscountCard({super.key});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: <Widget>[
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: AppColors.mintTint,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.card_giftcard_rounded,
              size: 16,
              color: AppColors.secondary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'الخصم السنوي: شهرين مجانًا',
                  style: AppTypography.cardTitle,
                ),
                const SizedBox(height: 2),
                Text(
                  'تدفع 10 شهور وتحصل على 12.',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PlanCard {
  const PlanCard({
    required this.name,
    required this.monthly,
    required this.yearly,
    required this.limits,
    this.features = const <String>[],
    this.popular = false,
    this.contactOnly = false,
  });

  final String name;
  final int monthly;
  final int yearly;
  final List<String> limits;
  final List<String> features;
  final bool popular;
  final bool contactOnly;
}

class PlanCardView extends StatelessWidget {
  const PlanCardView({required this.plan, required this.yearly, super.key});

  final PlanCard plan;
  final bool yearly;

  /// Mockup only: starts the plan row at the professional card.

  static String money(int value) {
    final String digits = value.toString();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final int price = yearly ? plan.yearly : plan.monthly;

    return Container(
      width: 176,
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.md),
        border: Border.all(
          color: plan.popular ? AppColors.secondary : AppColors.border,
          width: plan.popular ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(plan.name, style: AppTypography.cardTitle),
              const Spacer(),
              if (plan.popular)
                AppStatusChip(
                  label: 'الأكثر اختيارًا',
                  background: AppColors.mintChip,
                  foreground: AppColors.secondary,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                money(price),
                style: AppTypography.metric.copyWith(fontSize: 21),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  yearly ? 'ج/سنة' : 'ج/شهر',
                  style: AppTypography.caption,
                ),
              ),
            ],
          ),
          if (yearly)
            Text(
              'بدل ${money(plan.monthly * 12)} ج/سنة — شهرين مجانًا',
              style: AppTypography.caption.copyWith(color: AppColors.secondary),
            ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 8),
          for (final String limit in plan.limits)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.check_circle_rounded,
                    size: 14,
                    color: AppColors.secondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(limit, style: AppTypography.caption),
                  ),
                ],
              ),
            ),
          for (final String feature in plan.features)
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.auto_awesome_rounded,
                    size: 14,
                    color: AppColors.purpleText,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(feature, style: AppTypography.caption),
                  ),
                ],
              ),
            ),
          const Spacer(),
          Container(
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: plan.popular ? AppColors.primary : AppColors.mintTint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              plan.contactOnly ? 'تواصل معنا' : 'اشترك',
              style: AppTypography.button.copyWith(
                fontSize: 12,
                color: plan.popular
                    ? AppColors.textOnPrimary
                    : AppColors.secondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
