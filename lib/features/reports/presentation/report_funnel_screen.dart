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
import '../../../core/widgets/safe_ratio.dart';

/// Guide screen: تقرير المراحل — how far customers get, and where they stop.
class ReportFunnelScreen extends StatelessWidget {
  const ReportFunnelScreen({super.key});

  static const List<(String, int, String, String)> _stages =
      <(String, int, String, String)>[
        ('ليد جديد', 1240, '', '0.4 يوم'),
        ('تم التواصل', 860, '69%', '1.2 يوم'),
        ('مؤهّل', 512, '60%', '2.8 يوم'),
        ('معاينة', 318, '62%', '4.1 يوم'),
        ('تفاوض', 164, '52%', '6.5 يوم'),
        ('تم التعاقد', 78, '48%', '3.2 يوم'),
      ];

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.reportFunnel,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.reportsBarTitle,
            eyebrow: AppStrings.reportsEyebrow,
            headline: AppStrings.reportFunnel,
            description: AppStrings.reportFunnelBody,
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
                        for (final (String, int, String, String) row in _stages) <String>[row.$1, '${row.$2}', row.$3, row.$4],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const ReportSection(
                      title: AppStrings.reportStages,
                      trailing: AppStrings.reportMonth,
                    ),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          for (int i = 0; i < _stages.length; i++) ...<Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    _stages[i].$1,
                                    style: AppTypography.captionStrong.copyWith(
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${_stages[i].$2}',
                                  style: AppTypography.captionStrong.copyWith(
                                    fontSize: 11.5,
                                    color: AppColors.accent,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: safeRatio(_stages[i].$2, _stages[0].$2),
                                minHeight: 7,
                                backgroundColor: AppColors.progressTrack,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.accent,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: <Widget>[
                                Text(
                                  _stages[i].$3.isEmpty
                                      ? AppStrings.reportFirstStage
                                      : AppStrings.reportPassRate(
                                          _stages[i].$3,
                                        ),
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 9.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  AppStrings.reportAvgDays(_stages[i].$4),
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 9.5,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            if (i != _stages.length - 1)
                              const SizedBox(height: 10),
                          ],
                        ],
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
