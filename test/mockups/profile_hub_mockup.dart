import 'package:material_ui/material_ui.dart';

import 'package:sakna_crm/core/theme/app_colors.dart';
import 'package:sakna_crm/core/theme/app_spacing.dart';
import 'package:sakna_crm/core/theme/app_typography.dart';
import 'package:sakna_crm/core/widgets/app_card.dart';
import 'package:sakna_crm/core/widgets/app_page_hero.dart';
import 'package:sakna_crm/core/widgets/app_status_chip.dart';

/// Mockup only (not wired into the app): the profile screen as the hub that
/// holds a section for every screen, in four groups. Same tokens as the app.
class ProfileHubMockup extends StatelessWidget {
  const ProfileHubMockup({this.scrollOffset = 0, super.key});

  final double scrollOffset;

  static const List<HubGroup> groups = <HubGroup>[
    HubGroup(
      title: 'الحساب والفريق',
      icon: Icons.groups_outlined,
      tint: HubTint.mint,
      tiles: <HubTile>[
        HubTile('الفريق', Icons.people_alt_outlined),
        HubTile('الأدوار والصلاحيات', Icons.admin_panel_settings_outlined),
        HubTile('سجل التدقيق', Icons.history_rounded),
        HubTile('الإشعارات', Icons.notifications_none_rounded),
        HubTile('شركات المنصة', Icons.apartment_rounded),
        HubTile('طلبات الاشتراك', Icons.person_add_alt_1_outlined),
      ],
    ),
    HubGroup(
      title: 'التقارير',
      icon: Icons.insights_outlined,
      tint: HubTint.blue,
      tiles: <HubTile>[
        HubTile('المحادثات', Icons.chat_bubble_outline_rounded),
        HubTile('سرعة الرد', Icons.timer_outlined),
        HubTile('المتصدرين', Icons.emoji_events_outlined),
        HubTile('توزيع الليدز', Icons.pie_chart_outline_rounded),
        HubTile('الخسائر', Icons.trending_down_rounded),
        HubTile('المعاينات', Icons.home_work_outlined),
        HubTile('المتابعات', Icons.event_repeat_outlined),
        HubTile('رضا العميل', Icons.sentiment_satisfied_alt_outlined),
        HubTile('اتفاقية الخدمة', Icons.speed_outlined),
        HubTile('الحضور', Icons.fingerprint_rounded),
        HubTile('البث', Icons.campaign_outlined),
      ],
    ),
    HubGroup(
      title: 'الإعدادات',
      icon: Icons.tune_rounded,
      tint: HubTint.sand,
      tiles: <HubTile>[
        HubTile('بيانات الشركة', Icons.business_outlined),
        HubTile('القنوات', Icons.hub_outlined),
        HubTile('توزيع المحادثات', Icons.alt_route_rounded),
        HubTile('الردود الجاهزة', Icons.quickreply_outlined),
        HubTile('إشعارات الشركة', Icons.notifications_active_outlined),
        HubTile('الحقول المخصصة', Icons.view_week_outlined),
        HubTile('مراحل البورد', Icons.view_kanban_outlined),
        HubTile('الفاتورة والباقات', Icons.receipt_long_outlined),
      ],
    ),
    HubGroup(
      title: 'الأتمتة والذكاء الاصطناعي',
      icon: Icons.auto_awesome_outlined,
      tint: HubTint.purple,
      tiles: <HubTile>[
        HubTile('الأتمتة', Icons.bolt_outlined),
        HubTile('الرد الآلي', Icons.smart_toy_outlined),
        HubTile('المساعد', Icons.support_agent_rounded),
        HubTile('قاعدة المعرفة', Icons.menu_book_outlined),
        HubTile('استهلاك الذكاء', Icons.data_usage_rounded),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        controller: ScrollController(initialScrollOffset: scrollOffset),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const AppPageHero(
              eyebrow: 'الإعدادات',
              title: 'حسابي',
              subtitle: 'مدير فريق · سكنى للتطوير العقاري',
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
                  const ProfileCard(),
                  const SizedBox(height: AppSpacing.md),
                  Text('الأقسام', style: AppTypography.sectionTitle),
                  const SizedBox(height: 2),
                  Text(
                    'كل شاشة في مكانها، مقسّمة أربع مجموعات.',
                    style: AppTypography.caption,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  for (final HubGroup group in groups) ...<Widget>[
                    GroupCard(group: group),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  Text('المظهر', style: AppTypography.sectionTitle),
                  const SizedBox(height: 8),
                  AppCard(
                    child: Row(
                      children: <Widget>[
                        for (final String label in <String>[
                          'عنابي',
                          'أسود',
                          'أخضر',
                          'أزرق',
                        ])
                          Expanded(
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              height: 46,
                              decoration: BoxDecoration(
                                color: AppColors.neutralTint,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.center,
                              child: Text(label, style: AppTypography.caption),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 14,
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.logout_rounded,
                            size: 18,
                            color: AppColors.secondary,
                          ),
                          const SizedBox(width: 8),
                          Text('تسجيل الخروج', style: AppTypography.cardTitle),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileCard extends StatelessWidget {
  const ProfileCard({super.key});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.mintTint,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text(
                  'ه',
                  style: AppTypography.cardTitle.copyWith(
                    color: AppColors.secondary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('هالة مصطفى', style: AppTypography.cardTitle),
                    const SizedBox(height: 1),
                    Text('manager@sakna.dev', style: AppTypography.caption),
                  ],
                ),
              ),
              AppStatusChip(
                label: 'نشط',
                background: AppColors.mintChip,
                foreground: AppColors.secondary,
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 8),
          const InfoRow(label: 'الدور', value: 'مدير فريق'),
          const InfoRow(label: 'الشركة', value: 'سكنى للتطوير العقاري'),
          const InfoRow(label: 'الباقة', value: 'نمو · باقي ٢١ يوم'),
        ],
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  const InfoRow({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          Text(label, style: AppTypography.caption),
          const Spacer(),
          Text(value, style: AppTypography.captionStrong),
        ],
      ),
    );
  }
}

class GroupCard extends StatelessWidget {
  const GroupCard({required this.group, super.key});

  final HubGroup group;

  @override
  Widget build(BuildContext context) {
    final Color tint = group.tint.color;
    final Color foreground = group.tint.foreground;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
                child: Icon(group.icon, size: 15, color: foreground),
              ),
              const SizedBox(width: 8),
              Text(group.title, style: AppTypography.cardTitle),
              const Spacer(),
              Text(
                '${group.tiles.length}',
                style: AppTypography.caption.copyWith(color: foreground),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < group.tiles.length; i += 2)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: HubTileView(tile: group.tiles[i], tint: foreground),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: i + 1 < group.tiles.length
                        ? HubTileView(tile: group.tiles[i + 1], tint: foreground)
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class HubTileView extends StatelessWidget {
  const HubTileView({required this.tile, required this.tint, super.key});

  final HubTile tile;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: <Widget>[
          Icon(tile.icon, size: 16, color: tint),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              tile.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption,
            ),
          ),
        ],
      ),
    );
  }
}

class HubGroup {
  const HubGroup({
    required this.title,
    required this.icon,
    required this.tint,
    required this.tiles,
  });

  final String title;
  final IconData icon;
  final HubTint tint;
  final List<HubTile> tiles;
}

class HubTile {
  const HubTile(this.label, this.icon);

  final String label;
  final IconData icon;
}

enum HubTint {
  mint,
  blue,
  sand,
  purple;

  Color get color => switch (this) {
    HubTint.mint => AppColors.mintTint,
    HubTint.blue => AppColors.blueTint,
    HubTint.sand => AppColors.sandTint,
    HubTint.purple => AppColors.purpleTint,
  };

  Color get foreground => switch (this) {
    HubTint.mint => AppColors.secondary,
    HubTint.blue => AppColors.blueText,
    HubTint.sand => AppColors.sandText,
    HubTint.purple => AppColors.purpleText,
  };
}
