import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../data/mock_console_data.dart';
import '../domain/subscriber.dart';

/// Guide screen: الباقات — what each plan carries and who is on it.
class ConsolePlansScreen extends StatelessWidget {
  const ConsolePlansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.consolePlans,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppTopBar(
              title: AppStrings.consolePlansTitle,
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
                      AppStrings.consolePlansBody,
                      style: AppTypography.caption.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final Plan plan in MockConsoleData.plans) ...<Widget>[
                      AppCard(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    plan.name,
                                    style: AppTypography.cardTitle.copyWith(
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                Text(
                                  AppStrings.consolePlanCompanies(
                                    plan.companies,
                                  ),
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 10.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            for (final String feature in plan.features)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  children: <Widget>[
                                    Icon(
                                      Icons.check_rounded,
                                      size: 14,
                                      color: AppColors.accent,
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        feature,
                                        style: AppTypography.caption.copyWith(
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.neutralTint,
                                borderRadius: AppRadius.chipBorder,
                              ),
                              child: Text(
                                AppStrings.consolePlanPrice,
                                style: AppTypography.caption.copyWith(
                                  fontSize: 10.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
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
