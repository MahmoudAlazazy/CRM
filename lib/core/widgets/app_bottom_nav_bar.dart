import 'package:material_ui/material_ui.dart';

import '../strings/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Tabs available in the app shell.
enum AppNavTab { home, conversations, leads, agenda, reports, profile }

/// Five-tab bar: the active tab gets a mint pill.
class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    required this.active,
    this.onSelect,
    this.tabs,
    super.key,
  });

  /// Null when the screen is not one of the six tabs.
  final AppNavTab? active;

  /// Tabs this role may use; null shows every tab.
  final List<AppNavTab>? tabs;
  final ValueChanged<AppNavTab>? onSelect;

  static const List<_NavItem> _items = <_NavItem>[
    _NavItem(
      tab: AppNavTab.home,
      label: AppStrings.navHome,
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    _NavItem(
      tab: AppNavTab.conversations,
      label: AppStrings.conversationsTitle,
      icon: Icons.chat_bubble_outline_rounded,
      activeIcon: Icons.chat_bubble_rounded,
    ),
    _NavItem(
      tab: AppNavTab.leads,
      label: AppStrings.navLeads,
      icon: Icons.people_outline_rounded,
      activeIcon: Icons.people_rounded,
    ),
    _NavItem(
      tab: AppNavTab.agenda,
      label: AppStrings.navAgenda,
      icon: Icons.event_outlined,
      activeIcon: Icons.event_rounded,
    ),
    _NavItem(
      tab: AppNavTab.reports,
      label: AppStrings.navReports,
      icon: Icons.bar_chart_outlined,
      activeIcon: Icons.bar_chart_rounded,
    ),
    _NavItem(
      tab: AppNavTab.profile,
      label: AppStrings.navProfile,
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.paddingOf(context).bottom;

    return Container(
      color: AppColors.surface,
      padding: EdgeInsets.only(
        top: 5,
        bottom: bottomInset > 0 ? bottomInset : AppSpacing.xs,
      ),
      child: SizedBox(
        height: AppSpacing.navBarHeight,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: _items
              .where(
                (_NavItem item) => tabs == null || tabs!.contains(item.tab),
              )
              .map(
                (_NavItem item) => _NavButton(
                  item: item,
                  isActive: item.tab == active,
                  onTap: onSelect == null ? null : () => onSelect!(item.tab),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.item, required this.isActive, this.onTap});

  final _NavItem item;
  final bool isActive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = isActive ? AppColors.accent : AppColors.textSecondary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
        decoration: BoxDecoration(
          color: isActive ? AppColors.navPill : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              isActive ? item.activeIcon : item.icon,
              size: 18,
              color: color,
            ),
            const SizedBox(height: 2),
            Text(
              item.label,
              style: AppTypography.navLabel.copyWith(
                color: color,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.tab,
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final AppNavTab tab;
  final String label;
  final IconData icon;
  final IconData activeIcon;
}
