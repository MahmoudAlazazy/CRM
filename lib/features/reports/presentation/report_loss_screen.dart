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

/// Guide screen: تقرير أسباب الخسارة — why customers are lost.
class ReportLossScreen extends StatelessWidget {
  const ReportLossScreen({super.key});

  static const List<(String, int, String)> _reasons =
      <(String, int, String)>[
        ('السعر', 88, '44%'),
        ('ما بيردش', 56, '28%'),
        ('منافس', 38, '19%'),
        ('مش مؤهل', 18, '9%'),
      ];

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.reportLoss,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.reportsBarTitle,
            eyebrow: AppStrings.reportsEyebrow,
            headline: AppStrings.reportLoss,
            description: AppStrings.reportLossBody,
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
                        for (final (String, int, String) row in _reasons) <String>[row.$1, '${row.$2}', row.$3],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const ReportSection(
                      title: AppStrings.reportLossReasons,
                      trailing: AppStrings.reportLossTotal,
                    ),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          for (int i = 0; i < _reasons.length; i++) ...<Widget>[
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    _reasons[i].$1,
                                    style: AppTypography.captionStrong.copyWith(
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ),
                                Text(
                                  AppStrings.reportLossCount(_reasons[i].$2),
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 10,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _reasons[i].$3,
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
                                value: safeRatio(_reasons[i].$2, _reasons[0].$2),
                                minHeight: 7,
                                backgroundColor: AppColors.progressTrack,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.accent,
                                ),
                              ),
                            ),
                            if (i != _reasons.length - 1)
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
