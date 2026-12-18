import 'package:material_ui/material_ui.dart';

import 'package:sakna_crm/core/theme/app_colors.dart';
import 'package:sakna_crm/core/theme/app_spacing.dart';
import 'package:sakna_crm/core/theme/app_typography.dart';
import 'package:sakna_crm/core/widgets/app_card.dart';
import 'package:sakna_crm/core/widgets/app_status_chip.dart';

/// Mockup only: the plans step at the end of the signup wizard.
class SignupPlansMockup extends StatelessWidget {
  const SignupPlansMockup({this.scrollOffset = 0, this.yearly = false, super.key});

  final double scrollOffset;
  final bool yearly;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        controller: ScrollController(initialScrollOffset: scrollOffset),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const _WizardHeader(),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                18,
                AppSpacing.page,
                AppSpacing.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text('اختار باقتك', style: AppTypography.screenTitle),
                  const SizedBox(height: 4),
                  Text(
                    'تقدر تبدأ بالتجربة المجانية وتغيّر الباقة في أي وقت.',
                    style: AppTypography.body,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const _TrialChoice(),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: <Widget>[
                      Text('الباقات', style: AppTypography.sectionTitle),
                      const Spacer(),
                      _Switch(yearly: yearly),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  SizedBox(
                    height: 330,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      itemCount: _choices.length,
                      separatorBuilder: (BuildContext _, int __) =>
                          const SizedBox(width: 10),
                      itemBuilder: (BuildContext context, int index) =>
                          _PlanChoice(
                            choice: _choices[index],
                            yearly: yearly,
                          ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      for (int i = 0; i < _choices.length; i++)
                        Container(
                          width: i == 0 ? 16 : 6,
                          height: 6,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: i == 0
                                ? AppColors.secondary
                                : AppColors.divider,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _Summary(yearly: yearly),
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    height: AppSpacing.buttonHeight,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      'ابدأ التجربة المجانية',
                      style: AppTypography.button.copyWith(
                        color: AppColors.textOnPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: AppSpacing.buttonHeight,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      'اختار باقة بعدين',
                      style: AppTypography.button.copyWith(
                        color: AppColors.textSecondary,
                      ),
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

class _WizardHeader extends StatelessWidget {
  const _WizardHeader();

  @override
  Widget build(BuildContext context) {
    final double top = MediaQuery.paddingOf(context).top;

    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.page,
        top + 6,
        AppSpacing.page,
        16,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: AppColors.textSecondary,
              ),
              const Spacer(),
              Text(
                'خطوة 3 من 3',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              const _Step(label: 'الباقات', active: true),
              const _StepLine(done: true),
              const _Step(label: 'حسابك', done: true),
              const _StepLine(done: true),
              const _Step(label: 'بيانات الشركة', done: true),
            ],
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.label, this.done = false, this.active = false});

  final String label;
  final bool done;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final Color color = active || done ? AppColors.secondary : AppColors.textMuted;
    return Column(
      children: <Widget>[
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? AppColors.secondary : AppColors.mintTint,
            shape: BoxShape.circle,
          ),
          child: done
              ? Icon(Icons.check_rounded, size: 13, color: AppColors.secondary)
              : Text(
                  active ? '3' : '',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textOnPrimary,
                  ),
                ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            fontSize: 10,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _StepLine extends StatelessWidget {
  const _StepLine({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 16, left: 6, right: 6),
        color: done ? AppColors.secondary : AppColors.divider,
      ),
    );
  }
}

class _TrialChoice extends StatelessWidget {
  const _TrialChoice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.mintTint,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.secondary, width: 1.5),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: AppColors.secondary,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_rounded, size: 13, color: AppColors.surface),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text('تجربة مجانية', style: AppTypography.cardTitle),
                    const SizedBox(width: 6),
                    AppStatusChip(
                      label: '30 يوم',
                      background: AppColors.mintChip,
                      foreground: AppColors.secondary,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'من غير كارت بنك · تلغي في أي وقت',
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

class _Switch extends StatelessWidget {
  const _Switch({required this.yearly});

  final bool yearly;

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

class _PlanChoice extends StatelessWidget {
  const _PlanChoice({required this.choice, required this.yearly});

  final _Choice choice;
  final bool yearly;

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
    final int price = yearly ? choice.yearly : choice.monthly;

    return Container(
      width: 248,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: choice.popular ? AppColors.secondary : AppColors.border,
          width: choice.popular ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(choice.name, style: AppTypography.cardTitle),
              const SizedBox(width: 6),
              if (choice.popular)
                AppStatusChip(
                  label: 'الأكثر اختيارًا',
                  background: AppColors.mintChip,
                  foreground: AppColors.secondary,
                ),
              const Spacer(),
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border, width: 1.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                money(price),
                style: AppTypography.metric.copyWith(fontSize: 26),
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
          const SizedBox(height: 2),
          Text(
            yearly
                ? 'بدل ${money(choice.monthly * 12)} ج/سنة — شهرين مجانًا'
                : 'تدفع شهريًا وتلغي في أي وقت',
            style: AppTypography.caption.copyWith(
              color: yearly ? AppColors.secondary : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 10),
          for (final String limit in choice.limits)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.check_circle_rounded,
                    size: 15,
                    color: AppColors.secondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(limit, style: AppTypography.caption),
                  ),
                ],
              ),
            ),
          const Spacer(),
          Container(
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: choice.popular ? AppColors.primary : AppColors.mintTint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'اختار ${choice.name}',
              style: AppTypography.button.copyWith(
                fontSize: 12,
                color: choice.popular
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

class _Summary extends StatelessWidget {
  const _Summary({required this.yearly});

  final bool yearly;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text('اللي هيتحسب النهارده', style: AppTypography.caption),
              const Spacer(),
              Text('0 ج', style: AppTypography.cardTitle),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: <Widget>[
              Text('أول دفعة', style: AppTypography.caption),
              const Spacer(),
              Text(
                'بعد 30 يوم — ${yearly ? 'بالسعر السنوي' : 'بالسعر الشهري'}',
                style: AppTypography.captionStrong,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Choice {
  const _Choice({
    required this.name,
    required this.monthly,
    required this.yearly,
    required this.limits,
    this.popular = false,
  });

  final String name;
  final int monthly;
  final int yearly;
  final List<String> limits;
  final bool popular;
}

const List<_Choice> _choices = <_Choice>[
  _Choice(
    name: 'أساسي',
    monthly: 2500,
    yearly: 25000,
    limits: <String>['5 مستخدمين', '2,000 عميل', '5,000 رسالة شهرياً'],
  ),
  _Choice(
    name: 'نمو',
    monthly: 5000,
    yearly: 50000,
    limits: <String>['15 مستخدم', '10,000 عميل', '20,000 رسالة/شهر'],
    popular: true,
  ),
  _Choice(
    name: 'احترافي',
    monthly: 9000,
    yearly: 90000,
    limits: <String>['مستخدمين وعملاء بلا حد', 'ذكاء اصطناعي وتكاملات'],
  ),
];
