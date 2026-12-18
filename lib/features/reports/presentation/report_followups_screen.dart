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

/// Guide screen: تقرير المتابعات المتأخرة — whose follow-ups are late.
class ReportFollowUpsScreen extends StatelessWidget {
  const ReportFollowUpsScreen({super.key});

  static const List<(String, String, String, String)> _people =
      <(String, String, String, String)>[
        ('أحمد حسن', '7', '6 أيام', 'سارة عبد الله، محمود فتحي'),
        ('منى إبراهيم', '5', '3 أيام', 'هاني سمير، نور الدين'),
        ('كريم فؤاد', '4', '9 أيام', 'أمينة رشاد'),
        ('هدى سمير', '2', 'يومين', 'طارق منير'),
      ];

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.reportFollowUps,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.reportsBarTitle,
            eyebrow: AppStrings.reportsEyebrow,
            headline: AppStrings.reportFollowUps,
            description: AppStrings.reportFollowUpsBody,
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
                        for (final (String, String, String, String) row in _people) <String>[row.$1, row.$2, row.$3, row.$4],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const ReportSection(
                      title: AppStrings.reportOverdue,
                      trailing: AppStrings.reportOverdueTotal,
                    ),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          for (int i = 0; i < _people.length; i++) ...<Widget>[
                            if (i != 0)
                              Container(height: 1, color: AppColors.divider),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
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
                                          AppStrings.reportOverdueOldest(
                                            _people[i].$3,
                                          ),
                                          style: AppTypography.caption.copyWith(
                                            fontSize: 9.5,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                        Text(
                                          AppStrings.reportOverdueCustomers(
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
                                  const SizedBox(width: AppSpacing.xs),
                                  Text(
                                    _people[i].$2,
                                    style: AppTypography.captionStrong.copyWith(
                                      fontSize: 12,
                                      color: AppColors.accent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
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
