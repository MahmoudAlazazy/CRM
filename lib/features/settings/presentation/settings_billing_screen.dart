import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_client.dart';
import 'dart:async';

import 'package:url_launcher/url_launcher.dart';

import '../../../core/di/app_scope.dart';
import '../../console/data/api_console_repository.dart';
import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/plan_card.dart';
import '../domain/billing_overview.dart';
import '../domain/usecases/get_billing_overview.dart';
import '../domain/usecases/request_plan.dart';
import '../../../core/widgets/safe_ratio.dart';

/// Guide screen: الاشتراك — the current plan, the renewal and this month's usage.
///
/// Every number here comes from `GET /billing`: the plan name, the counters and
/// their limits, and the catalogue. A plan change is a request the platform
/// owner approves, never a silent switch.
class SettingsBillingScreen extends StatefulWidget {
  const SettingsBillingScreen({super.key});

  @override
  State<SettingsBillingScreen> createState() => _SettingsBillingScreenState();
}

class _SettingsBillingScreenState extends State<SettingsBillingScreen> {
  BillingOverview? _overview;
  String? _error;
  String? _notice;
  bool _loading = true;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final GetBillingOverview? useCase = AppScope.of(context).getBillingOverview;
    if (useCase == null) {
      setState(() {
        _loading = false;
        _error = AppStrings.billingUnavailable;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final BillingOverview overview = await useCase();
      if (!mounted) return;
      setState(() {
        _overview = overview;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    } on ApiUnreachable catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.message;
        _loading = false;
      });
    }
  }

  /// Online mode: opens Paymob's checkout. Falls back to a request when the
  /// platform has not switched payments on.
  Future<void> _payNow(BillingPlan plan, bool yearly) async {
    final ApiConsoleRepository? console = AppScope.of(context).console;
    if (console == null) return;
    setState(() {
      _sending = true;
      _error = null;
      _notice = null;
    });
    try {
      final String url = await console.checkout(
        planCode: plan.code,
        billingCycle: yearly ? 'yearly' : 'monthly',
      );
      if (!mounted) return;
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      setState(() => _notice = 'كمّل الدفع في الصفحة اللي فتحت. الاشتراك بيتفعّل بعد تأكيد الدفع.');
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'الدفع الأونلاين مش متاح دلوقتي.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _requestPlan(BillingPlan plan, bool yearly) async {
    final RequestPlan? useCase = AppScope.of(context).requestPlan;
    if (useCase == null) {
      setState(() => _error = AppStrings.billingUnavailable);
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
      _notice = null;
    });
    try {
      await useCase(
        planCode: plan.code,
        billingCycle: yearly ? 'yearly' : 'monthly',
      );
      if (!mounted) return;
      setState(() => _notice = AppStrings.billingRequestSent(plan.name));
      Navigator.of(context).maybePop();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } on ApiUnreachable catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  String _priceLabel(BillingOverview overview) {
    if (overview.isTrial) return 'مجانًا';
    final BillingPlan? plan = overview.currentPlan;
    return plan == null ? '—' : '${plan.monthlyPrice}';
  }

  String _periodLabel(BillingOverview overview) {
    if (overview.isTrial) return 'تجربة ${overview.daysLeft ?? 0} يوم';
    final BillingPlan? plan = overview.currentPlan;
    return '${plan?.currency ?? 'ج.م'} / شهر';
  }

  /// How the platform takes money right now; read from the server.
  String _paymentMode = 'manual';
  bool _onlineAvailable = false;

  Future<void> _loadPaymentMode() async {
    final ApiConsoleRepository? console = AppScope.of(context).console;
    if (console == null) return;
    try {
      final (String mode, bool online) = await console.paymentMode();
      if (!mounted) return;
      setState(() {
        _paymentMode = mode;
        _onlineAvailable = online;
      });
    } catch (_) {
      // Manual stays the safe default when the setting cannot be read.
    }
  }

  Future<void> _openPlans() async {
    final BillingOverview? overview = _overview;
    if (overview == null || overview.plans.isEmpty) {
      setState(() => _error = AppStrings.billingNoPlans);
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (BuildContext context) => _PlanSheet(
        plans: overview.plans,
        currentCode: overview.planCode,
        sending: _sending,
        online: _paymentMode == 'online' && _onlineAvailable,
        onRequest: _requestPlan,
        onPay: _payNow,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.settingsBilling,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
              barTitle: AppStrings.settingsBarTitle,
              eyebrow: AppStrings.settingsEyebrow,
              headline: AppStrings.settingsBilling,
              leadingIcon: Icons.chevron_left_rounded,
              onLeading: () => Navigator.of(context).maybePop(),
            ),
            Expanded(child: _body(context)),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final BillingOverview? overview = _overview;
    if (overview == null) {
      return _errorBlock();
    }
    unawaited(_loadPaymentMode());
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.page,
        AppSpacing.sm,
        AppSpacing.page,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SizedBox(
            height: 300,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: PlanCard(
                name: overview.planName,
                priceLabel: _priceLabel(overview),
                periodLabel: _periodLabel(overview),
                limits: overview.planLimits,
                footnote: overview.isTrial
                    ? AppStrings.billingTrialNote(overview.daysLeft ?? 0)
                    : AppStrings.billingActive,
                actionLabel: AppStrings.settingsBillingUpgrade,
                selected: true,
                compact: true,
                onTap: _openPlans,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            overview.isTrial
                ? AppStrings.billingTrialNote(overview.daysLeft ?? 0)
                : AppStrings.billingActive,
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(fontSize: 11),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            AppStrings.settingsBillingUsage,
            style: AppTypography.sectionTitle.copyWith(fontSize: 14),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppCard(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (int i = 0; i < overview.usage.length; i++) ...<Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          overview.usage[i].label,
                          style: AppTypography.caption.copyWith(fontSize: 11),
                        ),
                      ),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          overview.usage[i].text,
                          style: AppTypography.captionStrong.copyWith(
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: safeShare(overview.usage[i].ratio),
                      minHeight: 6,
                      backgroundColor: AppColors.progressTrack,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.accent,
                      ),
                    ),
                  ),
                  if (i != overview.usage.length - 1) const SizedBox(height: 10),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const SizedBox(height: AppSpacing.xs),
          Text(
            _paymentMode == 'online'
                ? (_onlineAvailable
                    ? 'الدفع متاح من التطبيق — اختار باقة وادفع.'
                    : 'الدفع الأونلاين مش متاح دلوقتي. اختار باقة وهنبعت طلب لفريق المنصة.')
                : 'كل اشتراك بيتبعت كطلب، وفريق المنصة بيراجعه ويأكده.',
            style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
          ),
          if (_notice != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Text(
              _notice!,
              style: AppTypography.caption.copyWith(color: AppColors.primary),
            ),
          ],
          if (_error != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Text(
              _error!,
              style: AppTypography.caption.copyWith(color: AppColors.danger),
            ),
          ],
        ],
      ),
    );
  }

  Widget _errorBlock() {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.page),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            _error ?? AppStrings.billingUnavailable,
            textAlign: TextAlign.center,
            style: AppTypography.body,
          ),
          const SizedBox(height: AppSpacing.sm),
          AppOutlinedButton(
            label: AppStrings.billingRetry,
            onPressed: _load,
          ),
        ],
      ),
    );
  }
}

/// The catalogue, one card per plan, with the request action on each.
class _PlanSheet extends StatelessWidget {
  const _PlanSheet({
    required this.plans,
    required this.currentCode,
    required this.sending,
    required this.online,
    required this.onRequest,
    required this.onPay,
  });

  final List<BillingPlan> plans;
  final String currentCode;
  final bool sending;

  /// True when the platform takes money online and Paymob is configured.
  final bool online;
  final void Function(BillingPlan plan, bool yearly) onRequest;
  final void Function(BillingPlan plan, bool yearly) onPay;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.page,
          AppSpacing.md,
          AppSpacing.page,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              AppStrings.billingChoosePlan,
              style: AppTypography.sectionTitle.copyWith(fontSize: 16),
            ),
            const SizedBox(height: AppSpacing.sm),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (final BillingPlan plan in plans) ...<Widget>[
                      AppCard(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    plan.name,
                                    style: AppTypography.cardTitle.copyWith(
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${plan.monthlyPrice} ${plan.currency}',
                                  style: AppTypography.captionStrong.copyWith(
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                            if (plan.tagline.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 2),
                              Text(
                                plan.tagline,
                                style: AppTypography.caption.copyWith(
                                  fontSize: 11,
                                ),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.xs),
                            if (plan.code == currentCode)
                              Text(
                                AppStrings.billingCurrentPlan,
                                style: AppTypography.caption.copyWith(
                                  fontSize: 11,
                                  color: AppColors.accent,
                                ),
                              )
                            else
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: AppPrimaryButton(
                                      label: online ? 'ادفع الآن' : AppStrings.billingRequestMonthly,
                                      isLoading: sending,
                                      onPressed: () => online
                                          ? onPay(plan, false)
                                          : onRequest(plan, false),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: AppOutlinedButton(
                                      label: AppStrings.billingRequestYearly,
                                      onPressed: sending
                                          ? null
                                          : () => online
                                              ? onPay(plan, true)
                                              : onRequest(plan, true),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
