import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/nav_tabs.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/di/app_scope.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../core/navigation/nav_tab_router.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_page_hero.dart';
import '../../../core/widgets/app_top_bar.dart';

/// One notification row, exactly the six kinds the guide lists.
class _Notification {
  const _Notification({
    required this.title,
    required this.body,
    required this.time,
    required this.icon,
    required this.tint,
    required this.foreground,
    this.unread = true,
  });

  final String title;
  final String body;
  final String time;
  final IconData icon;
  final Color tint;
  final Color foreground;
  final bool unread;
}

/// Guide screen: الإشعارات — the bell's list, grouped by day.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _allRead = false;

  static const List<_Notification> _today = <_Notification>[
    _Notification(
      title: 'اتعين لك عميل جديد',
      body: 'أحمد سامي · طلب من موقع سكنا',
      time: 'من 5 دقايق',
      icon: Icons.person_add_alt_1_outlined,
      tint: Color(0xFFE7F3EE),
      foreground: Color(0xFF105A4B),
    ),
    _Notification(
      title: 'المعاينة قربت',
      body: 'ندي محمود · 12:30 م، التجمع الخامس',
      time: 'من 25 دقيقة',
      icon: Icons.event_available_outlined,
      tint: Color(0xFFFFF3DB),
      foreground: Color(0xFF8A6A1F),
    ),
    _Notification(
      title: 'إشارة على ملف مريم',
      body: 'سلمى ناصر أضافت ملاحظة للمتابعة.',
      time: 'من ساعة',
      icon: Icons.chat_bubble_outline_rounded,
      tint: Color(0xFFEEF0F1),
      foreground: Color(0xFF64746E),
    ),
  ];

  static const List<_Notification> _yesterday = <_Notification>[
    _Notification(
      title: 'تم تسجيل تعاقد',
      body: 'عميل من فريق المبيعات القاهرة.',
      time: 'أمس',
      icon: Icons.verified_outlined,
      tint: Color(0xFFE7F3EE),
      foreground: Color(0xFF105A4B),
      unread: false,
    ),
    _Notification(
      title: 'متابعة مجدولة',
      body: 'ميعاد مكالمة مريم عادل اتحدد.',
      time: 'أمس',
      icon: Icons.call_outlined,
      tint: Color(0xFFEEF0F1),
      foreground: Color(0xFF64746E),
      unread: false,
    ),
  ];

  int get _unread => _allRead
      ? 0
      : <_Notification>[
          ..._today,
          ..._yesterday,
        ].where((_Notification item) => item.unread).length;

  @override
  Widget build(BuildContext context) {
    return PermissionGate(
      screen: AppScreen.notifications,
      child: Scaffold(
        backgroundColor: AppColors.background,
        bottomNavigationBar: AppBottomNavBar(
            onSelect: (AppNavTab tab) => openNavTab(context, tab),
          active: null,
          tabs: navTabsFor(AppScope.sessionOf(context).session),
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AppTopBar(
                title: AppStrings.notificationsCenter,
                leadingIcon: Icons.person_outline_rounded,
                onLeading: () {},
                trailingIcon: Icons.chevron_left_rounded,
                onTrailing: () => Navigator.of(context).maybePop(),
                roundedBottom: false,
              ),
              AppPageHero(
                eyebrow: AppStrings.notificationsEyebrow,
                title: AppStrings.notificationsTitle,
                subtitle: _unread == 0
                    ? AppStrings.notificationsAllRead
                    : AppStrings.notificationsUnread(_unread),
                actions: const <Widget>[],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.page,
                  AppSpacing.md,
                  AppSpacing.page,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Text(
                          AppStrings.notificationsToday,
                          style: AppTypography.sectionTitle,
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () => setState(() => _allRead = true),
                          child: Text(
                            AppStrings.notificationsMarkAll,
                            style: AppTypography.captionStrong.copyWith(
                              fontSize: 11.5,
                              color: AppColors.accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    for (final _Notification item in _today)
                      _NotificationTile(
                        item: item,
                        showDot: item.unread && !_allRead,
                      ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      AppStrings.notificationsYesterday,
                      style: AppTypography.sectionTitle,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    for (final _Notification item in _yesterday)
                      _NotificationTile(
                        item: item,
                        showDot: item.unread && !_allRead,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item, required this.showDot});

  final _Notification item;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: AppCard(
        child: Row(
          children: <Widget>[
            Container(
              height: 34,
              width: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: item.tint,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(item.icon, size: 17, color: item.foreground),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.cardTitle.copyWith(fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.body,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(fontSize: 10.5),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  item.time,
                  style: AppTypography.caption.copyWith(
                    fontSize: 10,
                    color: AppColors.textMuted,
                  ),
                ),
                if (showDot) ...<Widget>[
                  const SizedBox(height: 3),
                  Container(
                    height: 5,
                    width: 5,
                    decoration: BoxDecoration(
                      color: AppColors.gold,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
