import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_client.dart';
import '../../../core/di/app_scope.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_info_panel.dart';
import '../../../core/widgets/setup_header.dart';
import '../../../core/widgets/setup_scaffold.dart';
import '../domain/onboarding_draft.dart';
import '../domain/plan_option.dart';
import '../domain/setup_options.dart';
import '../domain/usecases/get_plans.dart';
import 'ready_screen.dart';
import '../../../core/widgets/plan_card.dart';

/// Setup step: choose the plan. The catalogue comes from the server (prices and
/// limits are rows), the trial is selected by default, and picking a paid plan
/// only opens a request — the company stays on the trial until the platform
/// owner decides.
class PlansScreen extends StatefulWidget {
  const PlansScreen({required this.draft, required this.options, super.key});

  final OnboardingDraft draft;
  final SetupOptions options;

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
  final PageController _pages = PageController(viewportFraction: 0.84);

  Future<List<PlanOption>>? _plans;
  bool _yearly = false;
  String _selected = 'trial';
  int _index = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _plans ??= _load();
  }

  /// What went wrong, in the words the API layer already chose.
  static String _failureText(Object? error) {
    if (error is ApiUnreachable) {
      return error.message;
    }
    if (error is ApiException && error.isWaking) {
      return 'السيرفر بيصحى دلوقتي، بياخد لحد دقيقة. جرّب تاني بعد شوية.';
    }
    return 'مش قادرين نجيب الباقات دلوقتي. جرّب تاني بعد شوية.';
  }

  Future<List<PlanOption>> _load() async {
    final GetPlans? getPlans = AppScope.of(context).getPlans;
    if (getPlans == null) {
      throw const FormatException('plans are not wired');
    }
    return getPlans();
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  String get _selectedName => _catalogue
      .where((PlanOption plan) => plan.code == _selected)
      .map((PlanOption plan) => plan.name)
      .firstOrNull ??
      '';

  List<PlanOption> _catalogue = const <PlanOption>[];

  void _continue() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReadyScreen(
          draft: widget.draft.copyWith(
            planCode: _selected,
            planName: _selectedName,
            billingCycle: _yearly ? 'yearly' : 'monthly',
          ),
          options: widget.options,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<PlanOption>>(
      future: _plans,
      builder: (BuildContext context, AsyncSnapshot<List<PlanOption>> snapshot) {
        final List<PlanOption> plans = snapshot.data ?? const <PlanOption>[];
        _catalogue = plans;
        if (snapshot.hasError) {
          return SetupScaffold(
            header: const SetupHeader(
              step: 7,
              stepTitle: AppStrings.plansStepTitle,
              eyebrow: AppStrings.plansEyebrow,
              title: AppStrings.plansTitle,
              subtitle: AppStrings.plansSubtitle,
            ),
            footerLabel: 'حاول تاني',
            onFooter: () {
              final Future<List<PlanOption>> retry = _load();
              setState(() {
                _plans = retry;
              });
            },
            children: <Widget>[
              AppInfoPanel(
                icon: Icons.error_outline_rounded,
                title: _failureText(snapshot.error),
              ),
            ],
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return SetupScaffold(
            header: const SetupHeader(
              step: 7,
              stepTitle: AppStrings.plansStepTitle,
              eyebrow: AppStrings.plansEyebrow,
              title: AppStrings.plansTitle,
              subtitle: AppStrings.plansSubtitle,
            ),
            footerLabel: AppStrings.plansAction,
            footerLoading: true,
            onFooter: () {},
            children: const <Widget>[],
          );
        }

        return SetupScaffold(
          header: SetupHeader(
            step: 7,
            stepTitle: AppStrings.plansStepTitle,
            eyebrow: AppStrings.plansEyebrow,
            title: AppStrings.plansTitle,
            subtitle: AppStrings.plansSubtitle,
            onBack: _onBack,
          ),
          footerLabel: AppStrings.plansAction,
          onFooter: _continue,
          children: <Widget>[
            _PeriodSwitch(
              yearly: _yearly,
              onChanged: (bool value) => setState(() => _yearly = value),
            ),
            SizedBox(
              height: 396,
              child: PageView.builder(
                controller: _pages,
                itemCount: plans.length,
                onPageChanged: (int index) => setState(() {
                  _index = index;
                  _selected = plans[index].code;
                }),
                itemBuilder: (BuildContext context, int index) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  child: PlanCard(
                    name: plans[index].name,
                    priceLabel: plans[index].isTrial
                        ? 'مجانًا'
                        : '${plans[index].priceFor(yearly: _yearly)}',
                    periodLabel: plans[index].isTrial
                        ? 'تجربة ${plans[index].trialDays} يوم'
                        : _yearly
                            ? 'ج.م / سنة'
                            : 'ج.م / شهر',
                    limits: plans[index].limits,
                    footnote: plans[index].isTrial
                        ? 'تجربة ${plans[index].trialDays} يوم من غير كارت بنك'
                        : 'تجربة ${plans[index].trialDays} يوم قبل أي دفع',
                    actionLabel: _selected == plans[index].code
                        ? 'مختار'
                        : 'اختار الباقة',
                    selected: _selected == plans[index].code,
                    onTap: () => setState(() => _selected = plans[index].code),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            _Dots(count: plans.length, active: _index),
            const SizedBox(height: 12),
            Text(
              _summary(plans),
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
            ),
          ],
        );
      },
    );
  }

  void _onBack() => Navigator.of(context).maybePop();

  String _summary(List<PlanOption> plans) {
    if (_selected == 'trial') {
      final PlanOption? trial =
          plans.where((PlanOption plan) => plan.code == 'trial').firstOrNull;
      final int days = trial?.trialDays ?? 30;
      return 'هتبدأ بتجربة مجانية $days يوم، من غير كارت بنك، وتقدر تختار باقة في أي وقت.';
    }
    final PlanOption? plan =
        plans.where((PlanOption item) => item.code == _selected).firstOrNull;
    if (plan == null) return '';
    return 'الباقة المختارة: ${plan.name} — الطلب بيروح لمسؤول المنصة، وحسابك يفضل على التجربة لحد ما يوافق.';
  }
}

class _PeriodSwitch extends StatelessWidget {
  const _PeriodSwitch({required this.yearly, required this.onChanged});

  final bool yearly;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: AppColors.neutralTint,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _Pill(
              label: AppStrings.plansMonthly,
              active: !yearly,
              onTap: () => onChanged(false),
            ),
            _Pill(
              label: AppStrings.plansYearly,
              active: yearly,
              onTap: () => onChanged(true),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: AppTypography.captionStrong.copyWith(
            color: active ? AppColors.primary : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.yearly,
    required this.selected,
    required this.onTap,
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
        padding: const EdgeInsets.all(AppSpacing.cardPadding),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.md),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  plan.name,
                  style: AppTypography.sectionTitle.copyWith(color: AppColors.textPrimary),
                ),
                const Spacer(),
                if (selected)
                  Icon(Icons.check_circle_rounded, size: 18, color: AppColors.primary),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              plan.tagline,
              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  plan.isTrial
                      ? 'مجانًا'
                      : '${plan.priceFor(yearly: yearly)}',
                  style: AppTypography.metric.copyWith(color: AppColors.textPrimary),
                ),
                if (!plan.isTrial) ...<Widget>[
                  const SizedBox(width: 4),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      yearly ? 'ج.م / سنة' : 'ج.م / شهر',
                      style: AppTypography.caption.copyWith(color: AppColors.textMuted),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),
            for (final String limit in plan.limits)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: <Widget>[
                    Icon(Icons.check_rounded, size: 14, color: AppColors.accent),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        limit,
                        style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                      ),
                    ),
                  ],
                ),
              ),
            const Spacer(),
            if (plan.isTrial)
              Text(
                'ابدأ بيها دلوقتي',
                style: AppTypography.captionStrong.copyWith(color: AppColors.primary),
              ),
          ],
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.active});

  final int count;
  final int active;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        for (int i = 0; i < count; i++)
          Container(
            width: i == active ? 18 : 6,
            height: 6,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: i == active ? AppColors.primary : AppColors.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}
