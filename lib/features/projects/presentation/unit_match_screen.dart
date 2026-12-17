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
import '../../../core/widgets/app_option_sheet.dart';
import '../../../core/widgets/app_picker_field.dart';
import '../../../core/widgets/app_top_bar.dart';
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
            AppTopBar(
              title: AppStrings.matchTitle,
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
                    Text(
                      AppStrings.matchSubtitle,
                      style: AppTypography.caption.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: AppSpacing.sm),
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
                    if (!_loading && _customer.isEmpty)
                      AppCard(
                        child: Text(
                          AppStrings.matchEmpty,
                          style: AppTypography.caption.copyWith(fontSize: 11),
                        ),
                      ),
                    if (_loading)
                      Center(
                        child: CircularProgressIndicator(
                          color: AppColors.secondary,
                        ),
                      )
                    else
                      for (final UnitMatch match in matches)
                        _MatchCard(match: match, onSend: () => _send(match)),
                    if (sentCount > 1) ...<Widget>[
                      const SizedBox(height: AppSpacing.sm),
                      AppOutlinedButton(
                        label: AppStrings.matchCompare,
                        icon: Icons.compare_arrows_rounded,
                        onPressed: () {},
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
