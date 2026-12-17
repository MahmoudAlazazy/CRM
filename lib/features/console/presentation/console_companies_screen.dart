import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_status_chip.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../account/presentation/account_screen.dart';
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

  @override
  Widget build(BuildContext context) {
    final Subscriber company = MockConsoleData.subscribers[_selected];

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
                            value: '${MockConsoleData.companies}',
                            label: AppStrings.consoleCompaniesCount,
                            highlight: true,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: _StatCard(
                            value: '${MockConsoleData.onTrial}',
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
                            value: '${MockConsoleData.users}',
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
                            i < MockConsoleData.subscribers.length;
                            i++
                          ) ...<Widget>[
                            _CompanyRow(
                              company: MockConsoleData.subscribers[i],
                              selected: i == _selected,
                              onTap: () => setState(() => _selected = i),
                            ),
                            if (i != MockConsoleData.subscribers.length - 1)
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
                      onPressed: () {},
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppOutlinedButton(
                      label: AppStrings.consoleExtendTrial,
                      icon: Icons.schedule_rounded,
                      onPressed: () {},
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppOutlinedButton(
                      label: AppStrings.consoleSupportLogin,
                      icon: Icons.login_rounded,
                      onPressed: () {},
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
                      onPressed: () {},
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
