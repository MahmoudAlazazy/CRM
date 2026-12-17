import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/home_overview.dart';

/// The three quick counters under the home hero.
class HomeStatsRow extends StatelessWidget {
  const HomeStatsRow({required this.stats, super.key});

  final List<HomeStat> stats;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (int index = 0; index < stats.length; index++) ...<Widget>[
          if (index > 0) const SizedBox(width: 10),
          Expanded(child: _HomeStatCard(stat: stats[index])),
        ],
      ],
    );
  }
}

class _HomeStatCard extends StatelessWidget {
  const _HomeStatCard({required this.stat});

  final HomeStat stat;

  @override
  Widget build(BuildContext context) {
    final (Color tint, Color foreground) = switch (stat.kind) {
      HomeStatKind.todayViewing => (
        AppColors.neutralTint,
        AppColors.textSecondary,
      ),
      HomeStatKind.pendingTasks => (AppColors.sandTint, AppColors.sandText),
      HomeStatKind.newLeads => (AppColors.mintTint, AppColors.secondary),
    };

    return AppCard(
      padding: const EdgeInsets.fromLTRB(11, 8, 11, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            height: 26,
            width: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(_iconFor(stat.kind), size: 15, color: foreground),
          ),
          const SizedBox(height: 1),
          Text(stat.value, style: AppTypography.metric.copyWith(fontSize: 24)),
          const SizedBox(height: 0.5),
          Text(
            stat.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(fontSize: 10.5),
          ),
        ],
      ),
    );
  }

  IconData _iconFor(HomeStatKind kind) => switch (kind) {
    HomeStatKind.todayViewing => Icons.place_outlined,
    HomeStatKind.pendingTasks => Icons.assignment_turned_in_outlined,
    HomeStatKind.newLeads => Icons.people_outline_rounded,
  };
}
