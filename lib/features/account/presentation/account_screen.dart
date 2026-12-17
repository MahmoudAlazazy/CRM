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
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_page_hero.dart';
import '../../../core/widgets/app_status_chip.dart';
import '../../auth/domain/app_role.dart';
import '../../auth/domain/demo_account.dart';
import '../../auth/presentation/session_controller.dart';
import '../../auth/presentation/widgets/role_picker.dart';
import 'widgets/theme_switcher.dart';

/// حسابي: the signed-in account plus the demo role switch.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  @override
  Widget build(BuildContext context) {
    final SessionController session = AppScope.sessionOf(context);

    return PermissionGate(
      screen: AppScreen.account,
      child: Scaffold(
        backgroundColor: AppColors.background,
        bottomNavigationBar: AppBottomNavBar(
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
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            AppStrings.accountAppearance,
                            style: AppTypography.sectionTitle,
                          ),
                          const SizedBox(height: 8),
                          AppCard(
                            child: const ThemeSwitcher(),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            AppStrings.accountRoleDemo,
                            style: AppTypography.sectionTitle,
                          ),
                          const SizedBox(height: 8),
                          AppCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Text(
                                  AppStrings.accountRoleDemoBody,
                                  style: AppTypography.caption.copyWith(
                                    fontSize: 11,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                const RolePicker(),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  '${AppStrings.accountRoleNow}: '
                                  '${session.role.label}',
                                  style: AppTypography.captionStrong.copyWith(
                                    fontSize: 11,
                                    color: AppColors.secondary,
                                  ),
                                ),
                              ],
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
  const _ProfileCard({required this.profile, required this.roleLabel});

  final DemoAccount profile;
  final String roleLabel;

  @override
  Widget build(BuildContext context) {
    return AppCard(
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
          _InfoRow(label: AppStrings.accountPhone, value: profile.phone),
          _InfoRow(label: AppStrings.accountLastSeen, value: profile.lastSeen),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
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
            value,
            style: AppTypography.captionStrong.copyWith(fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}
