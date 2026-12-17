import 'package:material_ui/material_ui.dart';

import '../strings/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// One link inside the side menu.
class DrawerLink {
  const DrawerLink({
    required this.label,
    required this.icon,
    this.badge,
    this.onTap,
  });

  final String label;
  final IconData icon;

  /// Number of things waiting for the user, shown next to the label.
  final int? badge;
  final VoidCallback? onTap;
}

/// One titled group of links.
class DrawerGroup {
  const DrawerGroup({required this.title, required this.links});

  final String title;
  final List<DrawerLink> links;
}

/// Guide screen: القائمة الجانبية — the four groups the guide lists, the
/// search bar, the language button, the demo restart and the signed-in user.
class AppSideDrawer extends StatelessWidget {
  const AppSideDrawer({
    required this.groups,
    required this.userName,
    required this.userRole,
    this.onSearch,
    this.onLanguage,
    this.onRestartDemo,
    super.key,
  });

  final List<DrawerGroup> groups;
  final String userName;
  final String userRole;
  final VoidCallback? onSearch;
  final VoidCallback? onLanguage;
  final VoidCallback? onRestartDemo;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadiusDirectional.horizontal(
          end: Radius.circular(22),
        ),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.xs,
              ),
              child: GestureDetector(
                onTap: onSearch,
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: AppRadius.fieldBorder,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: <Widget>[
                      Icon(
                        Icons.search_rounded,
                        size: 17,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        AppStrings.drawerSearch,
                        style: AppTypography.caption.copyWith(fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  AppSpacing.xs,
                ),
                children: <Widget>[
                  for (final DrawerGroup group in groups) ...<Widget>[
                    Padding(
                      padding: const EdgeInsets.only(top: 10, bottom: 4),
                      child: Text(
                        group.title,
                        style: AppTypography.caption.copyWith(
                          fontSize: 10,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                    for (final DrawerLink link in group.links)
                      _DrawerRow(link: link),
                  ],
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.xs,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  GestureDetector(
                    onTap: onLanguage,
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.language_rounded,
                          size: 17,
                          color: AppColors.accent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          AppStrings.drawerLanguage,
                          style: AppTypography.captionStrong.copyWith(
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: onRestartDemo,
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.restart_alt_rounded,
                          size: 17,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          AppStrings.drawerRestart,
                          style: AppTypography.caption.copyWith(fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: <Widget>[
                      Container(
                        height: 30,
                        width: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.mintChip,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Text(
                          userName.isEmpty ? '' : userName.substring(0, 1),
                          style: AppTypography.captionStrong.copyWith(
                            fontSize: 12,
                            color: AppColors.accent,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              userName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.captionStrong.copyWith(
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              userRole,
                              style: AppTypography.caption.copyWith(
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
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

class _DrawerRow extends StatelessWidget {
  const _DrawerRow({required this.link});

  final DrawerLink link;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: link.onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
        child: Row(
          children: <Widget>[
            Icon(link.icon, size: 17, color: AppColors.textSecondary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                link.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.captionStrong.copyWith(fontSize: 12),
              ),
            ),
            if (link.badge != null && link.badge! > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.mintChip,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${link.badge}',
                  style: AppTypography.captionStrong.copyWith(
                    fontSize: 10,
                    color: AppColors.accent,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
