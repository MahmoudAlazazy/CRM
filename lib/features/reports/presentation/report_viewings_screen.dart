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

/// Guide screen: تقرير المعاينات — booked, attended, missed.
class ReportViewingsScreen extends StatelessWidget {
  const ReportViewingsScreen({super.key});

  static const List<(String, List<String>)> _rows = <(String, List<String>)>[
    ('سكنا 1', <String>['62', '48', '14']),
    ('سكنا 2', <String>['51', '39', '12']),
    ('فيلات الشيخ زايد', <String>['35', '25', '10']),
  ];

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.reportViewings,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
              barTitle: AppStrings.reportsBarTitle,
              eyebrow: AppStrings.reportsEyebrow,
              headline: AppStrings.reportViewingsHeadline,
              description: AppStrings.reportViewingsBody,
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
                        for (final (String, List<String>) row in _rows) <String>[row.$1, row.$2.join(' / ')],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const ReportSection(
                      title: AppStrings.reportViewingsTotals,
                      trailing: AppStrings.reportMonth,
                    ),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          const ReportRow(
                            label: AppStrings.reportViewingBooked,
                            value: '148',
                          ),
                          const ReportRow(
                            label: AppStrings.reportViewingHappened,
                            value: '112',
                          ),
                          const ReportRow(
                            label: AppStrings.reportViewingNoShow,
                            value: '36',
                          ),
                          ReportRow(
                            label: AppStrings.reportViewingToNegotiation,
                            hint: AppStrings.reportViewingPercent('46%'),
                            value: AppStrings.reportViewingCount(51),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const ReportSection(title: AppStrings.reportByProject),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                      child: ReportTable(
                        nameHead: AppStrings.reportProject,
                        heads: AppStrings.reportViewingHeads,
                        rows: _rows,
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
