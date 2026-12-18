import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/home_overview.dart';

/// White card holding the latest activity rows.
class ActivityListCard extends StatelessWidget {
  const ActivityListCard({required this.activities, this.onTap, super.key});

  final List<ActivityItem> activities;
  final ValueChanged<ActivityItem>? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          if (activities.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.cardPadding,
                vertical: 18,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  'مفيش نشاط لسه — أول ما يتحرك عميل هيظهر هنا.',
                  style: AppTypography.caption,
                ),
              ),
            ),
          for (int index = 0; index < activities.length; index++) ...<Widget>[
            if (index > 0)
              const Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppSpacing.cardPadding,
                ),
                child: Divider(height: 1),
              ),
            _ActivityRow(
              activity: activities[index],
              onTap: onTap == null ? null : () => onTap!(activities[index]),
            ),
          ],
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.activity, this.onTap});

  final ActivityItem activity;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (
      Color tint,
      Color foreground,
      IconData icon,
    ) = switch (activity.kind) {
      ActivityKind.call => (
        AppColors.mintTint,
        AppColors.secondary,
        Icons.phone_in_talk_outlined,
      ),
      ActivityKind.leadRequest => (
        AppColors.sandTint,
        AppColors.sandText,
        Icons.person_outline_rounded,
      ),
      ActivityKind.viewing => (
        AppColors.mintTint,
        AppColors.secondary,
        Icons.event_outlined,
      ),
    };

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.cardPadding,
          vertical: 12,
        ),
        child: Row(
          children: <Widget>[
            Container(
              height: 36,
              width: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: tint,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 18, color: foreground),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    activity.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodyStrong,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    activity.meta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Icon(
              Icons.chevron_left_rounded,
              size: 20,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
