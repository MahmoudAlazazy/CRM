/// Which tinted icon a home stat card shows.
enum HomeStatKind { todayViewing, pendingTasks, newLeads }

/// One of the three quick counters under the greeting.
class HomeStat {
  const HomeStat({
    required this.value,
    required this.label,
    required this.kind,
  });

  final String value;
  final String label;
  final HomeStatKind kind;
}

/// The monthly target card.
class MonthlyGoal {
  const MonthlyGoal({
    required this.title,
    required this.subtitle,
    required this.percentLabel,
    required this.progress,
  });

  final String title;
  final String subtitle;
  final String percentLabel;

  /// 0..1 value used by the progress bar.
  final double progress;
}

/// Which tinted icon an activity row shows.
enum ActivityKind { call, leadRequest, viewing }

/// One row in "آخر نشاط".
class ActivityItem {
  const ActivityItem({
    required this.title,
    required this.meta,
    required this.kind,
  });

  final String title;
  final String meta;
  final ActivityKind kind;
}

/// Everything the home screen renders.
class HomeOverview {
  const HomeOverview({
    required this.dateLabel,
    required this.greeting,
    required this.agendaNote,
    required this.stats,
    required this.goal,
    required this.activities,
  });

  final String dateLabel;
  final String greeting;
  final String agendaNote;
  final List<HomeStat> stats;
  final MonthlyGoal goal;
  final List<ActivityItem> activities;

  /// The same overview with a different header — the greeting and the date come
  /// from the signed-in user and the clock, not from the data source.
  HomeOverview copyWith({String? dateLabel, String? greeting, String? agendaNote}) {
    return HomeOverview(
      dateLabel: dateLabel ?? this.dateLabel,
      greeting: greeting ?? this.greeting,
      agendaNote: agendaNote ?? this.agendaNote,
      stats: stats,
      goal: goal,
      activities: activities,
    );
  }
}
