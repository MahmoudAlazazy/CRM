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

/// Guide screen: تقرير الرسائل الجماعية — how each broadcast did.
class ReportBroadcastScreen extends StatelessWidget {
  const ReportBroadcastScreen({super.key});

  static const List<(String, int, String, String, int)> _messages =
      <(String, int, String, String, int)>[
        ('عرض التقسيط على 8 سنين', 420, '68%', '22%', 6),
        ('مشروع سكنا 2 — وحدات جديدة', 310, '54%', '15%', 9),
        ('تذكير بمعاينة بكرة', 180, '82%', '31%', 2),
      ];

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.reportBroadcast,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.reportsBarTitle,
            eyebrow: AppStrings.reportsEyebrow,
            headline: AppStrings.reportBroadcast,
            description: AppStrings.reportBroadcastBody,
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
                        for (final (String, int, String, String, int) row in _messages) <String>[row.$1, '${row.$2}', row.$3, row.$4, '${row.$5}'],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const ReportSection(
                      title: AppStrings.reportBroadcastList,
                      trailing: AppStrings.reportMonth,
                    ),
                    for (int i = 0; i < _messages.length; i++) ...<Widget>[
                      AppCard(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Text(
                              _messages[i].$1,
                              style: AppTypography.captionStrong.copyWith(
                                fontSize: 11.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              AppStrings.reportBroadcastSent(_messages[i].$2),
                              style: AppTypography.caption.copyWith(
                                fontSize: 9.5,
                                color: AppColors.textMuted,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: <Widget>[
                                _BroadcastStat(
                                  label: AppStrings.reportBroadcastRead,
                                  value: _messages[i].$3,
                                ),
                                _BroadcastStat(
                                  label: AppStrings.reportBroadcastReplied,
                                  value: _messages[i].$4,
                                ),
                                _BroadcastStat(
                                  label: AppStrings.reportBroadcastStopped,
                                  value: '${_messages[i].$5}',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      if (i != _messages.length - 1)
                        const SizedBox(height: AppSpacing.sm),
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

class _BroadcastStat extends StatelessWidget {
  const _BroadcastStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            value,
            style: AppTypography.captionStrong.copyWith(
              fontSize: 13,
              color: AppColors.accent,
            ),
          ),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              fontSize: 9.5,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
