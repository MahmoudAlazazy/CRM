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

/// Guide screen: تقرير سرعة الرد — first reply and close time per employee.
class ReportResponseScreen extends StatelessWidget {
  const ReportResponseScreen({super.key});

  static const List<(String, String, String, int, int)> _rows =
      <(String, String, String, int, int)>[
        ('منى إبراهيم', 'دقيقتين', '3.4 يوم', 128, 6),
        ('كريم فؤاد', '5 دقايق', '4.1 يوم', 94, 12),
        ('هدى سمير', '18 دقيقة', '5.2 يوم', 41, 28),
        ('أحمد حسن', '7 دقايق', '2.8 يوم', 142, 3),
      ];

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.reportResponse,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
              barTitle: AppStrings.reportsBarTitle,
              eyebrow: AppStrings.reportsEyebrow,
              headline: AppStrings.reportResponse,
              description: AppStrings.reportResponseBody,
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
                        for (final (String, String, String, int, int) row in _rows) <String>[row.$1, row.$2, row.$3, '${row.$4}', '${row.$5}'],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const ReportSection(
                      title: AppStrings.reportPerEmployee,
                      trailing: AppStrings.reportTeamAvg,
                    ),
                    for (final (String, String, String, int, int) row in _rows)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: AppCard(
                          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Text(
                                row.$1,
                                style: AppTypography.captionStrong.copyWith(
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: _Cell(
                                      label: AppStrings.reportFirstReply,
                                      value: row.$2,
                                    ),
                                  ),
                                  Expanded(
                                    child: _Cell(
                                      label: AppStrings.reportCloseTime,
                                      value: row.$3,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: _Cell(
                                      label: AppStrings.reportWithin5,
                                      value: '${row.$4}',
                                    ),
                                  ),
                                  Expanded(
                                    child: _Cell(
                                      label: AppStrings.reportOverHour,
                                      value: '${row.$5}',
                                      danger: row.$5 > 10,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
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

class _Cell extends StatelessWidget {
  const _Cell({required this.label, required this.value, this.danger = false});

  final String label;
  final String value;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: AppTypography.caption.copyWith(
            fontSize: 9.5,
            color: AppColors.textMuted,
          ),
        ),
        Text(
          value,
          style: AppTypography.captionStrong.copyWith(
            fontSize: 12,
            color: danger ? AppColors.danger : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
