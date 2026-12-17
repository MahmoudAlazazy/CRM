import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_screen.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_page_hero.dart';
import '../domain/app_permission.dart';
import '../domain/app_role.dart';
import 'session_controller.dart';

/// Shown by the route guard when a role tries to open a screen it may not.
class NotAllowedScreen extends StatelessWidget {
  const NotAllowedScreen({
    required this.session,
    required this.screen,
    this.onBack,
    this.onGoToday,
    super.key,
  });

  final SessionController session;
  final AppScreen screen;
  final VoidCallback? onBack;
  final VoidCallback? onGoToday;

  @override
  Widget build(BuildContext context) {
    final AppPermission? permission = screen.permission;
    final bool canOpenToday = session.can(AppPermission.todayView);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          AppPageHero(
            eyebrow: AppStrings.notAllowedEyebrow,
            title: AppStrings.notAllowedTitle,
            subtitle: AppStrings.notAllowedSubtitle,
            actions: <Widget>[
              AppRoundIconButton(
                icon: Icons.chevron_left_rounded,
                onPressed: onBack,
              ),
            ],
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.page),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const Spacer(),
                  Center(
                    child: Container(
                      height: 92,
                      width: 92,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.mintTint,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.lock_outline_rounded,
                        size: 42,
                        color: AppColors.secondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    screen.label,
                    textAlign: TextAlign.center,
                    style: AppTypography.screenTitle.copyWith(fontSize: 20),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${AppStrings.notAllowedRole}: ${session.role.label}',
                    textAlign: TextAlign.center,
                    style: AppTypography.caption.copyWith(fontSize: 12),
                  ),
                  if (permission != null) ...<Widget>[
                    const SizedBox(height: 4),
                    Text(
                      '${AppStrings.notAllowedNeeds} ${permission.label}',
                      textAlign: TextAlign.center,
                      style: AppTypography.caption.copyWith(fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Text(
                    AppStrings.notAllowedAsk,
                    textAlign: TextAlign.center,
                    style: AppTypography.caption.copyWith(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const Spacer(),
                  AppOutlinedButton(
                    label: AppStrings.notAllowedBack,
                    onPressed: onBack,
                  ),
                  if (canOpenToday && onGoToday != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.xs),
                    AppPrimaryButton(
                      label: AppStrings.notAllowedGoToday,
                      onPressed: onGoToday,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
