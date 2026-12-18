import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_scope.dart';
import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_switch_row.dart';
import '../../../core/widgets/app_status_chip.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../account/presentation/account_screen.dart';
import '../data/api_console_repository.dart';
import '../data/mock_console_data.dart';
import '../domain/subscriber.dart';

/// Guide screen: الشركات المشتركة — the platform owner's company console.
class ConsoleCompaniesScreen extends StatefulWidget {
  const ConsoleCompaniesScreen({super.key});

  @override
  State<ConsoleCompaniesScreen> createState() => _ConsoleCompaniesScreenState();
}

class _ConsoleCompaniesScreenState extends State<ConsoleCompaniesScreen> {
  int _selected = 0;
  List<Subscriber> _companies = MockConsoleData.subscribers;
  bool _loading = true;
  bool _started = false;
  String _paymentMode = 'manual';
  bool _onlineAvailable = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _load();
    }
  }

  /// Reads the real companies; the demo rows only stand in when the server
  /// cannot answer.
  Future<void> _load() async {
    final ApiConsoleRepository? console = AppScope.of(context).console;
    if (console == null) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    try {
      final (String mode, bool online) = await console.paymentMode();
      if (mounted) {
        setState(() {
          _paymentMode = mode;
          _onlineAvailable = online;
        });
      }
      final List<Subscriber> rows = await console.tenants();
      if (!mounted) return;
      setState(() {
        if (rows.isNotEmpty) {
          _companies = rows;
          _selected = 0;
        }
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  /// Switches how the platform takes money: a reviewed request, or Paymob.
  Future<void> _setPaymentMode(bool online) async {
    final ApiConsoleRepository? console = AppScope.of(context).console;
    if (console == null) return;
    try {
      await console.setPaymentMode(online ? 'online' : 'manual');
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            online
                ? (_onlineAvailable
                    ? 'الدفع الأونلاين اتفعّل.'
                    : 'الوضع اتغيّر لأونلاين، لكن المفاتيح مش متظبطة فالدفع مش متاح للعملاء دلوقتي.')
                : 'رجعنا للوضع اليدوي: كل اشتراك بيتطلب ويتوافق عليه من هنا.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مقدرناش نغيّر وضع الدفع دلوقتي.')),
      );
    }
  }

  Future<void> _run(Future<void> Function(ApiConsoleRepository) action) async {
    final ApiConsoleRepository? console = AppScope.of(context).console;
    if (console == null) return;
    try {
      await action(console);
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اتحفظ التغيير على السيرفر.')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مقدرناش ننفذ التغيير دلوقتي.')),
      );
    }
  }

  Future<void> _changePlan(Subscriber company) async {
    final ApiConsoleRepository? console = AppScope.of(context).console;
    if (console == null || !company.fromServer) return;
    final List<(String, String, String, int)> plans = await console.plans();
    if (!mounted) return;
    final String? picked = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => SimpleDialog(
        title: const Text('اختار الباقة'),
        children: <Widget>[
          for (final (String _, String code, String name, int price) in plans)
            SimpleDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop(code),
              child: Text('$name — $price ج.م'),
            ),
        ],
      ),
    );
    if (picked == null) return;
    await _run((ApiConsoleRepository repo) => repo.assignPlan(company.id, picked));
  }

  Future<void> _extendTrial(Subscriber company) async {
    if (!company.fromServer) return;
    final String? days = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => SimpleDialog(
        title: const Text('تمديد التجربة'),
        children: <Widget>[
          for (final int option in <int>[7, 14, 30])
            SimpleDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop('$option'),
              child: Text('$option يوم'),
            ),
        ],
      ),
    );
    if (days == null) return;
    await _run(
      (ApiConsoleRepository repo) =>
          repo.extendTrial(company.id, int.parse(days)),
    );
  }

  Future<void> _toggleStatus(Subscriber company) async {
    if (!company.fromServer) return;
    final bool stopping = company.status == 'active' || company.status == 'trial';
    await _run(
      (ApiConsoleRepository repo) => repo.setStatus(
        company.id,
        stopping ? 'suspended' : 'active',
        stopping ? 'إيقاف من الكونسول' : 'تفعيل من الكونسول',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Subscriber company = _companies[_selected.clamp(0, _companies.length - 1)];

    return PermissionGate(
      screen: AppScreen.consoleCompanies,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.consoleBarTitle,
            eyebrow: AppStrings.consoleEyebrow,
            headline: AppStrings.consoleTitle,
            description: AppStrings.consoleBody,
            leadingIcon: Icons.chevron_left_rounded,
            // The console is the system owner's landing screen, so there is
            // nothing to pop on a fresh sign-in: send them to their profile
            // instead of leaving the button dead.
            onLeading: () {
              final NavigatorState navigator = Navigator.of(context);
              if (navigator.canPop()) {
                navigator.pop();
                return;
              }
              navigator.push(
                MaterialPageRoute<void>(
                  builder: (BuildContext _) => const AccountScreen(),
                ),
              );
            },
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.sm,
                  AppSpacing.page,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _StatCard(
                            value: '${_companies.length}',
                            label: AppStrings.consoleCompaniesCount,
                            highlight: true,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: _StatCard(
                            value: '${_companies.where((Subscriber c) => c.trial).length}',
                            label: AppStrings.consoleTrialCount,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _StatCard(
                            value: '${_companies.fold<int>(0, (int sum, Subscriber c) => sum + c.users)}',
                            label: AppStrings.consoleUsersCount,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: _StatCard(
                            value: '${MockConsoleData.numbers}',
                            label: AppStrings.consoleNumbersCount,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
                      child: AppSwitchRow(
                        label: 'الدفع الأونلاين',
                        subtitle: _paymentMode == 'online'
                            ? (_onlineAvailable
                                ? 'مفعّل — العملاء بيدفعوا من التطبيق'
                                : 'مفعّل بس المفاتيح ناقصة، الدفع مش متاح')
                            : 'مقفول — كل اشتراك بيتطلب ويتوافق عليه من هنا',
                        value: _paymentMode == 'online',
                        onChanged: _setPaymentMode,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      AppStrings.consoleTable,
                      style: AppTypography.sectionTitle.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      child: Column(
                        children: <Widget>[
                          for (
                            int i = 0;
                            i < _companies.length;
                            i++
                          ) ...<Widget>[
                            _CompanyRow(
                              company: _companies[i],
                              selected: i == _selected,
                              onTap: () => setState(() => _selected = i),
                            ),
                            if (i != _companies.length - 1)
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: AppColors.divider,
                              ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      AppStrings.consoleDetails(company.name),
                      style: AppTypography.sectionTitle.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          _DetailRow(
                            label: AppStrings.consolePlan,
                            value: company.plan,
                          ),
                          const SizedBox(height: 8),
                          _DetailRow(
                            label: AppStrings.consoleField,
                            value: company.field,
                          ),
                          const SizedBox(height: 8),
                          _DetailRow(
                            label: AppStrings.consoleUsersNumbers,
                            value: AppStrings.consoleUsersNumbersValue(
                              company.users,
                              company.numbers,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _DetailRow(
                            label: AppStrings.consoleState,
                            value: company.trial
                                ? AppStrings.consoleTrial
                                : AppStrings.consoleActive,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppOutlinedButton(
                      label: AppStrings.consoleChangePlan,
                      icon: Icons.swap_horiz_rounded,
                      onPressed: () => _changePlan(company),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppOutlinedButton(
                      label: AppStrings.consoleExtendTrial,
                      icon: Icons.schedule_rounded,
                      onPressed: () => _extendTrial(company),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppOutlinedButton(
                      label: AppStrings.consoleSupportLogin,
                      icon: Icons.login_rounded,
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (BuildContext dialogContext) => AlertDialog(
                          title: const Text(AppStrings.consoleSupportLogin),
                          content: const Text(
                            'الدخول كدعم فني لحساب شركة مش مفعّل، وهو قرار صاحب المنتج '
                            'لأنه بيدي وصول لبيانات العملاء. لو اتفعّل، هيبقى بتوكن مؤقت '
                            'محدود المدة ومسجّل في الأوديت.',
                          ),
                          actions: <Widget>[
                            TextButton(
                              onPressed: () => Navigator.of(dialogContext).pop(),
                              child: const Text('تمام'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppStrings.consoleSupportHint,
                      style: AppTypography.caption.copyWith(
                        fontSize: 10,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppPrimaryButton(
                      label: company.trial
                          ? AppStrings.consoleActivate
                          : AppStrings.consoleSuspend,
                      icon: company.trial
                          ? Icons.check_circle_outline_rounded
                          : Icons.pause_circle_outline_rounded,
                      onPressed: () => _toggleStatus(company),
                    ),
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

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
    this.highlight = false,
  });

  final String value;
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            value,
            style: AppTypography.metric.copyWith(
              fontSize: 22,
              color: highlight ? AppColors.accent : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              fontSize: 10.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _CompanyRow extends StatelessWidget {
  const _CompanyRow({
    required this.company,
    required this.selected,
    required this.onTap,
  });

  final Subscriber company;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(
              color: selected ? AppColors.accent : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    company.name,
                    style: AppTypography.captionStrong.copyWith(
                      fontSize: 12,
                      color: selected
                          ? AppColors.accent
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${company.plan} · ${AppStrings.consoleUsersNumbersValue(company.users, company.numbers)}',
                    style: AppTypography.caption.copyWith(
                      fontSize: 10,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            AppStatusChip(
              label: company.trial
                  ? AppStrings.consoleTrial
                  : AppStrings.consoleActive,
              background: company.trial
                  ? AppColors.sandChip
                  : AppColors.mintChip,
              foreground: company.trial ? AppColors.sandText : AppColors.accent,
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(
          label,
          style: AppTypography.caption.copyWith(
            fontSize: 11,
            color: AppColors.textMuted,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: AppTypography.captionStrong.copyWith(fontSize: 11.5),
        ),
      ],
    );
  }
}
