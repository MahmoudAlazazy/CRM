import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_scope.dart';
import '../../../core/navigation/app_screen.dart';
import '../../leads/presentation/leads_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_status_chip.dart';
import '../../leads/domain/lead.dart';
import '../../../core/widgets/app_option_sheet.dart';
import '../../../core/widgets/app_picker_field.dart';
import '../../../core/widgets/app_page_header.dart';
import '../domain/project.dart';

/// Guide screen: مطابقة الوحدات مع عميل.
class UnitMatchScreen extends StatefulWidget {
  const UnitMatchScreen({super.key});

  @override
  State<UnitMatchScreen> createState() => _UnitMatchScreenState();
}

class _UnitMatchScreenState extends State<UnitMatchScreen> {
  String _customer = '';
  List<UnitMatch>? _matches;
  bool _loading = false;
  Future<List<Lead>>? _leads;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _leads ??= AppScope.of(context).getLeads();
  }

  Future<void> _load(String customer) async {
    setState(() {
      _customer = customer;
      _loading = true;
    });
    final List<UnitMatch> matches = await AppScope.of(context)
        .getUnitMatches(customer);
    if (!mounted) {
      return;
    }
    setState(() {
      _matches = matches;
      _loading = false;
    });
  }

  /// Puts the matched units side by side: price, area, down payment, years.
  Future<void> _compare(List<UnitMatch> matches) async {
    final List<UnitMatch> top = matches.take(3).toList();
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('مقارنة الوحدات'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (final UnitMatch match in top) ...<Widget>[
                Text(
                  '${match.unit.code} — ${match.unit.price} ج.م',
                  style: AppTypography.captionStrong.copyWith(fontSize: 12),
                ),
                Text(
                  '${match.unit.area} م · مقدم ${match.unit.downPayment} ج.م · ${match.unit.installmentYears} سنة',
                  style: AppTypography.caption.copyWith(
                    fontSize: 10.5,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('تمام'),
          ),
        ],
      ),
    );
  }

  Future<void> _send(UnitMatch match) async {
    await AppScope.of(context).sendUnitMatch(match.unit.code);
    if (!mounted) {
      return;
    }
    setState(() {
      _matches = _matches
          ?.map(
            (UnitMatch item) => item.unit.code == match.unit.code
                ? item.copyWith(sent: true)
                : item,
          )
          .toList();
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text(AppStrings.matchSentToast)));
  }

  @override
  Widget build(BuildContext context) {
    final List<UnitMatch> matches = _matches ?? <UnitMatch>[];
    final int sentCount = matches.where((UnitMatch m) => m.sent).length;

    return PermissionGate(
      screen: AppScreen.unitMatch,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.projectsBarTitle,
            eyebrow: AppStrings.projectsEyebrow,
            headline: AppStrings.matchTitle,
            description: AppStrings.matchSubtitle,
            leadingIcon: Icons.chevron_left_rounded,
            onLeading: () => Navigator.of(context).maybePop(),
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
                    AppPickerField(
                      label: AppStrings.matchCustomer,
                      value: _customer,
                      hint: AppStrings.matchCustomerHint,
                      onTap: () async {
                        final String? value = await showAppOptionSheet(
                          context,
                          title: AppStrings.matchCustomer,
                          options: const <AppOption>[
                            AppOption(value: 'مريم عادل', label: 'مريم عادل'),
                            AppOption(value: 'أحمد سامي', label: 'أحمد سامي'),
                            AppOption(value: 'ندي محمود', label: 'ندي محمود'),
                          ],
                        );
                        if (value != null) {
                          await _load(value);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (_loading)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.xl,
                        ),
                        child: Column(
                          children: <Widget>[
                            CircularProgressIndicator(
                              color: AppColors.secondary,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              AppStrings.matchLoading,
                              style: AppTypography.caption.copyWith(
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      )
                    else if (_customer.isEmpty)
                      FutureBuilder<List<Lead>>(
                        future: _leads,
                        builder:
                            (
                              BuildContext context,
                              AsyncSnapshot<List<Lead>> snap,
                            ) {
                              final List<Lead> leads = snap.data ?? <Lead>[];
                              if (snap.connectionState !=
                                      ConnectionState.done &&
                                  snap.data == null) {
                                return const SizedBox(height: 60);
                              }

                              if (leads.isEmpty) {
                                return AppEmptyState(
                                  icon: Icons.person_add_alt_1_outlined,
                                  title: AppStrings.matchNoCustomersTitle,
                                  body: AppStrings.matchNoCustomersBody,
                                  action: AppPrimaryButton(
                                    label: AppStrings.matchAddCustomer,
                                    icon: Icons.add_rounded,
                                    onPressed: () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (BuildContext _) => const LeadsScreen(),
                                      ),
                                    ),
                                  ),
                                );
                              }

                              final List<Lead> recent = leads.take(5).toList();
                              return AppEmptyState(
                                icon: Icons.tune_rounded,
                                title: AppStrings.matchEmptyTitle,
                                body: AppStrings.matchEmptyBody,
                                action: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: <Widget>[
                                    Align(
                                      alignment:
                                          AlignmentDirectional.centerStart,
                                      child: Text(
                                        AppStrings.matchRecent,
                                        style: AppTypography.captionStrong
                                            .copyWith(fontSize: 11.5),
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.xs),
                                    for (final Lead lead in recent)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 6,
                                        ),
                                        child: GestureDetector(
                                          onTap: () => _load(lead.name),
                                          child: AppCard(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 8,
                                            ),
                                            child: Row(
                                              children: <Widget>[
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: <Widget>[
                                                      Text(
                                                        lead.name,
                                                        style: AppTypography
                                                            .captionStrong
                                                            .copyWith(
                                                              fontSize: 12,
                                                            ),
                                                      ),
                                                      Text(
                                                        lead.unitSummary,
                                                        style: AppTypography
                                                            .caption
                                                            .copyWith(
                                                              fontSize: 10,
                                                            ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                AppStatusChip(
                                                  label: lead.budget,
                                                  background:
                                                      AppColors.mintChip,
                                                  foreground: AppColors.accent,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            },
                      )
                    else if (matches.isEmpty)
                      AppEmptyState(
                        icon: Icons.search_off_rounded,
                        title: AppStrings.matchNoResultTitle,
                        body: AppStrings.matchNoResultBody,
                      )
                    else
                      for (final UnitMatch match in matches)
                        _MatchCard(match: match, onSend: () => _send(match)),
                    if (sentCount > 1) ...<Widget>[
                      const SizedBox(height: AppSpacing.sm),
                      AppOutlinedButton(
                        label: AppStrings.matchCompare,
                        icon: Icons.compare_arrows_rounded,
                        onPressed: () => _compare(matches),
                      ),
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

class _MatchCard extends StatelessWidget {
  const _MatchCard({required this.match, required this.onSend});

  final UnitMatch match;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(match.unit.code, style: AppTypography.cardTitle),
                const SizedBox(width: 6),
                Text(
                  '${match.unit.type} · ${match.unit.area} '
                  '${AppStrings.unitMeter}',
                  style: AppTypography.caption.copyWith(fontSize: 10.5),
                ),
                const Spacer(),
                Text(
                  '${match.score}%',
                  style: AppTypography.cardTitle.copyWith(
                    fontSize: 13,
                    color: AppColors.accent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              AppStrings.matchPercent,
              style: AppTypography.caption.copyWith(
                fontSize: 9.5,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${AppStrings.unitPrice} ${AppStrings.money(match.unit.price)}',
              style: AppTypography.captionStrong.copyWith(fontSize: 11),
            ),
            const SizedBox(height: 2),
            Text(
              match.reason,
              style: AppTypography.caption.copyWith(fontSize: 10.5),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppOutlinedButton(
              label: match.sent ? AppStrings.matchSent : AppStrings.matchSend,
              icon: match.sent
                  ? Icons.check_circle_outline_rounded
                  : Icons.send_rounded,
              onPressed: match.sent ? null : onSend,
            ),
          ],
        ),
      ),
    );
  }
}
