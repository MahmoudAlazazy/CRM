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

/// Guide screen: تقرير تقييم العملاء — the score after signing.
class ReportCsatScreen extends StatelessWidget {
  const ReportCsatScreen({super.key});

  static const List<(String, List<String>)> _rows = <(String, List<String>)>[
    ('أحمد حسن', <String>['4.6', '21', '1']),
    ('منى إبراهيم', <String>['4.4', '18', '2']),
    ('كريم فؤاد', <String>['4.1', '14', '3']),
    ('هدى سمير', <String>['3.8', '9', '3']),
  ];

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.reportCsat,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.reportsBarTitle,
            eyebrow: AppStrings.reportsEyebrow,
            headline: AppStrings.reportCsat,
            description: AppStrings.reportCsatBody,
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
                      title: AppStrings.reportCsatAverage,
                      trailing: AppStrings.reportMonth,
                    ),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                '4.3',
                                style: AppTypography.metric.copyWith(
                                  fontSize: 30,
                                  color: AppColors.accent,
                                ),
                              ),
                              Text(
                                AppStrings.reportCsatOutOf5,
                                style: AppTypography.caption.copyWith(
                                  fontSize: 10,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: <Widget>[
                              Text(
                                '9',
                                style: AppTypography.captionStrong.copyWith(
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                AppStrings.reportCsatLow,
                                style: AppTypography.caption.copyWith(
                                  fontSize: 10,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              Text(
                                AppStrings.reportCsatCount(62),
                                style: AppTypography.caption.copyWith(
                                  fontSize: 9.5,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const ReportSection(title: AppStrings.reportCsatPerEmployee),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                      child: ReportTable(
                        nameHead: AppStrings.reportEmployee,
                        heads: AppStrings.reportCsatHeads,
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
