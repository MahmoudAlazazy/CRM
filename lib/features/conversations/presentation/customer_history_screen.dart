import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_status_chip.dart';
import '../../../core/widgets/app_top_bar.dart';

/// One entry in a customer's history.
class CustomerHistoryEntry {
  const CustomerHistoryEntry({
    required this.date,
    required this.time,
    required this.text,
  });

  final String date;
  final String time;
  final String text;
}

/// Guide screen: سجل العميل — everything that happened with the customer,
/// in order, with the time of each step.
class CustomerHistoryScreen extends StatelessWidget {
  const CustomerHistoryScreen({required this.customerName, super.key});

  final String customerName;

  static const List<CustomerHistoryEntry> _entries = <CustomerHistoryEntry>[
    CustomerHistoryEntry(
      date: '12 نوفمبر',
      time: '9:12 ص',
      text: 'جاله من حملة سكنا 2 — التجمع',
    ),
    CustomerHistoryEntry(
      date: '12 نوفمبر',
      time: '9:12 ص',
      text: 'اتوزع أوتوماتيك على منى إبراهيم',
    ),
    CustomerHistoryEntry(
      date: '12 نوفمبر',
      time: '10:40 ص',
      text: 'منى إبراهيم غيّرت المرحلة لـ"تم التواصل"',
    ),
    CustomerHistoryEntry(
      date: '13 نوفمبر',
      time: '11:05 ص',
      text: 'الذكاء الاصطناعي مأل: الميزانية 2 مليون، والتجمع الخامس',
    ),
    CustomerHistoryEntry(
      date: '15 نوفمبر',
      time: '2:30 م',
      text: 'اتسحب من منى إبراهيم ورجع لبنك الليدز',
    ),
    CustomerHistoryEntry(
      date: '15 نوفمبر',
      time: '3:15 م',
      text: 'اتعيّن على أحمد حسن',
    ),
    CustomerHistoryEntry(
      date: '18 نوفمبر',
      time: '5:02 م',
      text: 'أحمد حسن حجز معاينة يوم 20 نوفمبر',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.customerHistory,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppTopBar(
              title: AppStrings.customerHistory,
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
                    Text(
                      AppStrings.customerHistoryBody,
                      style: AppTypography.caption.copyWith(fontSize: 11),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              customerName,
                              style: AppTypography.sectionTitle.copyWith(
                                fontSize: 14,
                              ),
                            ),
                          ),
                          AppStatusChip(
                            label: AppStrings.customerHistorySince,
                            background: AppColors.mintChip,
                            foreground: AppColors.accent,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      AppStrings.customerHistoryTimeline,
                      style: AppTypography.sectionTitle.copyWith(fontSize: 14),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          for (int i = 0; i < _entries.length; i++) ...<Widget>[
                            if (i != 0)
                              Container(height: 1, color: AppColors.divider),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  SizedBox(
                                    width: 54,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          _entries[i].time,
                                          style: AppTypography.captionStrong
                                              .copyWith(fontSize: 10),
                                        ),
                                        Text(
                                          _entries[i].date,
                                          style: AppTypography.caption.copyWith(
                                            fontSize: 9,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Container(
                                      width: 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        color: AppColors.accent,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _entries[i].text,
                                      style: AppTypography.caption.copyWith(
                                        fontSize: 10.5,
                                      ),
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
