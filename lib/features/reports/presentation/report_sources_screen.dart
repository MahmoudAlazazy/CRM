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

/// Guide screen: تقرير الإعلانات والمصادر — which source brings money.
class ReportSourcesScreen extends StatelessWidget {
  const ReportSourcesScreen({super.key});

  static const List<(String, int, int, int, int)> _sources =
      <(String, int, int, int, int)>[
        ('فيسبوك', 486, 214, 96, 31),
        ('نص داخلي', 402, 236, 128, 34),
        ('إنستجرام', 168, 62, 24, 6),
        ('الموقع', 124, 68, 39, 5),
        ('ترشيحات', 60, 44, 31, 2),
      ];

  static const List<(String, int, int)> _campaigns = <(String, int, int)>[
    ('حملة سكنا 2 — التجمع', 268, 36),
    ('حملة التقسيط على 8 سنين', 154, 26),
    ('حملة فيلات الشيخ زايد', 96, 16),
  ];

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.reportSources,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppPageHeader(
            barTitle: AppStrings.reportsBarTitle,
            eyebrow: AppStrings.reportsEyebrow,
            headline: AppStrings.reportSources,
            description: AppStrings.reportSourcesBody,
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
                        for (final (String, int, int, int, int) row in _sources) <String>[row.$1, '${row.$2}', '${row.$3}', '${row.$4}', '${row.$5}'],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const ReportSection(title: AppStrings.reportBySource),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                      child: Column(
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              const Spacer(),
                              for (final String head
                                  in AppStrings.reportSourceHeads)
                                SizedBox(
                                  width: 46,
                                  child: Text(
                                    head,
                                    textAlign: TextAlign.center,
                                    style: AppTypography.caption.copyWith(
                                      fontSize: 9,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          for (int i = 0; i < _sources.length; i++) ...<Widget>[
                            Divider(
                              height: 12,
                              thickness: 1,
                              color: AppColors.divider,
                            ),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: Text(
                                    _sources[i].$1,
                                    style: AppTypography.caption.copyWith(
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                                for (final int value in <int>[
                                  _sources[i].$2,
                                  _sources[i].$3,
                                  _sources[i].$4,
                                  _sources[i].$5,
                                ])
                                  SizedBox(
                                    width: 46,
                                    child: Text(
                                      '$value',
                                      textAlign: TextAlign.center,
                                      style: AppTypography.captionStrong
                                          .copyWith(fontSize: 11),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const ReportSection(title: AppStrings.reportByCampaign),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
                      child: Column(
                        children: <Widget>[
                          for (final (String, int, int) campaign in _campaigns)
                            ReportRow(
                              label: campaign.$1,
                              hint: AppStrings.reportCampaignLeads(campaign.$2),
                              value: AppStrings.reportCampaignDeals(
                                campaign.$3,
                              ),
                            ),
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
