import 'package:material_ui/material_ui.dart';
import '../../../notifications/presentation/notifications_screen.dart';

import '../../../../core/strings/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_icon_button.dart';
import '../../../../core/widgets/building_pattern.dart';
import '../../domain/home_overview.dart';

/// Green greeting header on the home screen.
class HomeHero extends StatelessWidget {
  const HomeHero({required this.overview, this.onOpenAgenda, super.key});

  final HomeOverview overview;
  final VoidCallback? onOpenAgenda;

  @override
  Widget build(BuildContext context) {
    final double topInset = MediaQuery.paddingOf(context).top;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: AppRadius.headerBottom,
      ),
      child: Stack(
        children: <Widget>[
          const Positioned(
            left: 0,
            bottom: 0,
            child: BuildingPattern(size: Size(196, 150)),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.page,
              topInset + AppSpacing.xs,
              AppSpacing.page,
              21,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Row(children: <Widget>[_NotificationBell(), Spacer()]),
                const SizedBox(height: AppSpacing.md),
                Text(
                  overview.dateLabel,
                  textAlign: TextAlign.start,
                  style: AppTypography.eyebrow.copyWith(fontSize: 11),
                ),
                const SizedBox(height: 2),
                Text(
                  overview.greeting,
                  textAlign: TextAlign.start,
                  style: AppTypography.heroTitle,
                ),
                const SizedBox(height: 4),
                Text(
                  overview.agendaNote,
                  textAlign: TextAlign.start,
                  style: AppTypography.bodyOnPrimary,
                ),
                const SizedBox(height: AppSpacing.md),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _AgendaButton(onPressed: onOpenAgenda),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationBell extends StatelessWidget {
  const _NotificationBell();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        AppRoundIconButton(
          icon: Icons.notifications_none_rounded,
          size: 40,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const NotificationsScreen(),
            ),
          ),
        ),
        Positioned(
          top: 6,
          right: 8,
          child: Container(
            height: 8,
            width: 8,
            decoration: BoxDecoration(
              color: AppColors.gold,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

class _AgendaButton extends StatelessWidget {
  const _AgendaButton({this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                AppStrings.agendaCta,
                style: AppTypography.button.copyWith(
                  fontSize: 13,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.event_rounded, size: 17, color: AppColors.secondary),
            ],
          ),
        ),
      ),
    );
  }
}
