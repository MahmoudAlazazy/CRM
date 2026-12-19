import 'package:material_ui/material_ui.dart';

import '../../../core/di/app_scope.dart';
import '../../../core/navigation/app_screen.dart';
import '../../../core/navigation/nav_tabs.dart';
import '../../../core/navigation/permission_gate.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_bottom_nav_bar.dart';
import '../../../core/navigation/nav_tab_router.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_page_hero.dart';
import '../../../core/widgets/app_status_chip.dart';
import '../../auth/domain/app_role.dart';
import '../../auth/domain/demo_account.dart';
import '../../auth/presentation/login_screen.dart';
import '../../auth/presentation/session_controller.dart';
import 'profile_hub_sections.dart';
import 'my_data_screen.dart';
import 'widgets/theme_switcher.dart';

/// حسابي: the signed-in account, the hub of every screen, the appearance switch
/// and signing out.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  /// Ends the session on the server and returns to the login screen.
  Future<void> _signOut(BuildContext context) async {
    final SessionController session = AppScope.sessionOf(context);
    await session.signOut();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (BuildContext _) => const LoginScreen()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final SessionController session = AppScope.sessionOf(context);

    return PermissionGate(
      screen: AppScreen.account,
      child: Scaffold(
        backgroundColor: AppColors.background,
        bottomNavigationBar: AppBottomNavBar(
            onSelect: (AppNavTab tab) => openNavTab(context, tab),
          active: AppNavTab.profile,
          tabs: navTabsFor(session.session),
        ),
        body: Builder(
          builder: (BuildContext context) {
            final DemoAccount? profile = session.account;

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  AppPageHero(
                    eyebrow: AppStrings.accountEyebrow,
                    title: AppStrings.accountTitle,
                    subtitle: profile == null
                        ? AppStrings.accountSubtitle
                        : '${session.role.label} · ${profile.company}',
                  ),
                  if (profile == null)
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.page),
                      child: Text(
                        AppStrings.accountNoProfile,
                        style: AppTypography.body.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    )
                  else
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
                          _ProfileCard(
                            profile: profile,
                            roleLabel: session.role.label,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (BuildContext _) =>
                                    const MyDataScreen(),
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            AppStrings.accountSections,
                            style: AppTypography.sectionTitle,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            AppStrings.accountSectionsHint,
                            style: AppTypography.caption,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          for (final HubGroup group in visibleHubGroups(session))
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.md,
                              ),
                              child: _HubGroupCard(group: group),
                            ),
                          Text(
                            AppStrings.accountAppearance,
                            style: AppTypography.sectionTitle,
                          ),
                          const SizedBox(height: 8),
                          AppCard(child: const ThemeSwitcher()),
                          const SizedBox(height: AppSpacing.md),
                          AppCard(
                            padding: EdgeInsets.zero,
                            child: Material(
                              color: Colors.transparent,
                              borderRadius: AppRadius.cardBorder,
                              child: InkWell(
                                onTap: () => _signOut(context),
                                borderRadius: AppRadius.cardBorder,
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
                                      Text(
                                        AppStrings.accountSignOut,
                                        style: AppTypography.cardTitle,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.profile,
    required this.roleLabel,
    this.onTap,
  });

  final DemoAccount profile;
  final String roleLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.cardBorder,
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              AppInitialAvatar(
                initial: profile.name.substring(0, 1),
                background: AppColors.mintTint,
                foreground: AppColors.secondary,
                size: 46,
                radius: 14,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(profile.name, style: AppTypography.cardTitle),
                    const SizedBox(height: 1),
                    Text(profile.email, style: AppTypography.caption),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              AppStatusChip(
                label: profile.status,
                background: AppColors.mintChip,
                foreground: AppColors.secondary,
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 8),
          _InfoRow(label: AppStrings.accountRole, value: roleLabel),
          _InfoRow(label: AppStrings.accountCompany, value: profile.company),
          _InfoRow(
            label: AppStrings.accountPhone,
            value: profile.phone,
            ltr: true,
          ),
          _InfoRow(label: AppStrings.accountLastSeen, value: profile.lastSeen),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              Text(
                AppStrings.myData,
                style: AppTypography.caption.copyWith(
                  fontSize: 11,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_left_rounded,
                size: 16,
                color: AppColors.accent,
              ),
            ],
          ),
        ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.ltr = false});

  final String label;

  /// Numbers and phone numbers read left to right, even inside an RTL row.
  final bool ltr;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 7),
      child: Row(
        children: <Widget>[
          Text(
            label,
            style: AppTypography.caption.copyWith(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const Spacer(),
          Text(
            ltr ? '\u2066$value\u2069' : value,
            style: AppTypography.captionStrong.copyWith(fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}

/// The groups this session may see: a tile needs its permission, and a group
/// with nothing left is dropped.
List<HubGroup> visibleHubGroups(SessionController session) {
  final List<HubGroup> groups = <HubGroup>[];
  for (final HubGroup group in profileHubGroups) {
    final List<HubSection> sections = group.sections
        .where(
          (HubSection section) =>
              section.permission == null || session.can(section.permission!),
        )
        .toList();
    if (sections.isEmpty) continue;
    groups.add(
      HubGroup(
        title: group.title,
        icon: group.icon,
        tint: group.tint,
        sections: sections,
      ),
    );
  }
  return groups;
}

/// One group of the hub: a titled card holding its sections as two-column tiles.
class _HubGroupCard extends StatelessWidget {
  const _HubGroupCard({required this.group});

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
                '${group.sections.length}',
                style: AppTypography.caption.copyWith(color: foreground),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < group.sections.length; i += 2)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: _HubTileView(
                      section: group.sections[i],
                      tint: foreground,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: i + 1 < group.sections.length
                        ? _HubTileView(
                            section: group.sections[i + 1],
                            tint: foreground,
                          )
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

class _HubTileView extends StatelessWidget {
  const _HubTileView({required this.section, required this.tint});

  final HubSection section;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => openHubSection(context, section),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          child: Row(
            children: <Widget>[
              Icon(section.icon, size: 16, color: tint),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  section.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.caption,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
