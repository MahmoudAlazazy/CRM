import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_page_header.dart';
import 'widgets/report_shell.dart';

/// Guide screen: تقرير المحادثات — how many opened and closed, and when.
class ReportConversationsScreen extends StatelessWidget {
  const ReportConversationsScreen({super.key});

  static const List<(String, double)> _hours = <(String, double)>[
    ('9 ص', 0.35),
    ('11 ص', 0.62),
    ('1 م', 0.85),
    ('3 م', 1),
    ('5 م', 0.74),
    ('7 م', 0.48),
    ('9 م', 0.26),
  ];

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.reportConversations,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
              barTitle: AppStrings.reportsBarTitle,
              eyebrow: AppStrings.reportsEyebrow,
              headline: AppStrings.reportConversations,
              description: AppStrings.reportConversationsBody,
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
                    ReportFilters(
                      csvRows: <List<String>>[
                        for (final (String, double) row in _hours) <String>[row.$1, '${row.$2}'],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const ReportSection(title: AppStrings.reportOpenedClosed),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
                      child: Column(
                        children: <Widget>[
                          const ReportRow(
                            label: AppStrings.reportOpened,
                            value: '1,846',
                          ),
                          Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.divider,
                          ),
                          const ReportRow(
                            label: AppStrings.reportClosed,
                            value: '1,512',
                          ),
                          Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.divider,
                          ),
                          const ReportRow(
                            label: AppStrings.reportOpenNow,
                            value: '334',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const ReportSection(
                      title: AppStrings.reportBusiestHours,
                      trailing: AppStrings.reportPeak,
                    ),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: <Widget>[
                            for (final (String, double) hour in _hours)
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 3,
                                  ),
                                  child: Column(
                                    children: <Widget>[
                                      Container(
                                        height: 96 * hour.$2,
                                        decoration: BoxDecoration(
                                          color: hour.$2 == 1
                                              ? AppColors.accent
                                              : AppColors.mintTint,
                                          borderRadius:
                                              const BorderRadius.vertical(
                                                top: Radius.circular(6),
                                              ),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        hour.$1,
                                        style: AppTypography.caption.copyWith(
                                          fontSize: 8.5,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      AppStrings.reportBusiestDays,
                      style: AppTypography.caption.copyWith(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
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
