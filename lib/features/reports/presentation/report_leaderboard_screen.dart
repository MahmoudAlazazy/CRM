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

/// Guide screen: تقرير الترتيب — the month's points table.
class ReportLeaderboardScreen extends StatelessWidget {
  const ReportLeaderboardScreen({super.key});

  static const List<(String, int, int, int)> _people =
      <(String, int, int, int)>[
        ('أحمد حسن', 940, 9, 21),
        ('منى إبراهيم', 820, 7, 18),
        ('كريم فؤاد', 610, 5, 14),
        ('هدى سمير', 380, 2, 9),
      ];

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.reportLeaderboard,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.reportsBarTitle,
            eyebrow: AppStrings.reportsEyebrow,
            headline: AppStrings.reportLeaderboard,
            description: AppStrings.reportLeaderboardBody,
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
                        for (final (String, int, int, int) row in _people) <String>[row.$1, '${row.$2}', '${row.$3}', '${row.$4}'],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const ReportSection(
                      title: AppStrings.reportLeaderboardList,
                      trailing: AppStrings.reportMonth,
                    ),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          for (int i = 0; i < _people.length; i++) ...<Widget>[
                            Row(
                              children: <Widget>[
                                Container(
                                  width: 24,
                                  height: 24,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: i == 0
                                        ? AppColors.accent
                                        : AppColors.mintChip,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '${i + 1}',
                                    style: AppTypography.captionStrong.copyWith(
                                      fontSize: 11,
                                      color: i == 0
                                          ? AppColors.textOnPrimary
                                          : AppColors.accent,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        _people[i].$1,
                                        style: AppTypography.captionStrong
                                            .copyWith(fontSize: 11.5),
                                      ),
                                      Text(
                                        AppStrings.reportLeaderboardDetail(
                                          _people[i].$3,
                                          _people[i].$4,
                                        ),
                                        style: AppTypography.caption.copyWith(
                                          fontSize: 9.5,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  AppStrings.reportPoints(_people[i].$2),
                                  style: AppTypography.captionStrong.copyWith(
                                    fontSize: 11.5,
                                    color: AppColors.accent,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: safeRatio(_people[i].$2, _people[0].$2),
                                minHeight: 6,
                                backgroundColor: AppColors.progressTrack,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  i == 0 ? AppColors.accent : AppColors.secondary,
                                ),
                              ),
                            ),
                            if (i != _people.length - 1)
                              const SizedBox(height: 12),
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
