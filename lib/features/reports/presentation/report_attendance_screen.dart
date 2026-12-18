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

/// Guide screen: تقرير الحضور — check-in and check-out from the phone.
class ReportAttendanceScreen extends StatelessWidget {
  const ReportAttendanceScreen({super.key});

  static const List<(String, List<String>)> _rows = <(String, List<String>)>[
    ('أحمد حسن', <String>['21', '9:02 ص', '5:11 م', '2']),
    ('منى إبراهيم', <String>['20', '8:55 ص', '5:04 م', '1']),
    ('كريم فؤاد', <String>['19', '9:24 ص', '5:30 م', '6']),
    ('هدى سمير', <String>['18', '9:12 ص', '4:58 م', '4']),
  ];

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.reportAttendance,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.reportsBarTitle,
            eyebrow: AppStrings.reportsEyebrow,
            headline: AppStrings.reportAttendance,
            description: AppStrings.reportAttendanceBody,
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
                      title: AppStrings.reportAttendanceTable,
                      trailing: AppStrings.reportMonth,
                    ),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                      child: ReportTable(
                        nameHead: AppStrings.reportEmployee,
                        heads: AppStrings.reportAttendanceHeads,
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
