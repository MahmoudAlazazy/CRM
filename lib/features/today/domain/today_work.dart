import 'today_task.dart';

/// The four numbers at the top of شغل النهارده.
///
/// All of them come from the same task list the screen renders, so the header
/// can never disagree with the list underneath it.
class TodayStats {
  const TodayStats({
    required this.total,
    required this.done,
    required this.late,
    required this.viewings,
  });

  factory TodayStats.from(List<TodayTask> tasks) => TodayStats(
    total: tasks.length,
    done: tasks.where((TodayTask task) => task.isDone).length,
    late: tasks.where((TodayTask task) => task.isLate && !task.isDone).length,
    viewings: tasks
        .where((TodayTask task) => task.kind == TodayTaskKind.viewing)
        .length,
  );

  final int total;
  final int done;
  final int late;
  final int viewings;
}

/// Everything the sales agent is supposed to do today (guide: شغل النهارده).
class TodayWork {
  const TodayWork({
    required this.monthLeads,
    required this.monthDeals,
    required this.replySeconds,
    required this.teamRank,
    required this.teamSize,
    required this.managerMessage,
    required this.managerName,
    required this.tasks,
  });

  final int monthLeads;
  final int monthDeals;
  final int replySeconds;

  /// ترتيبه في الفريق.
  final int teamRank;
  final int teamSize;

  /// The manager's note. Null until there is a real one to show: the card is
  /// hidden rather than filled with an invented sentence.
  final String? managerMessage;
  final String? managerName;

  final List<TodayTask> tasks;

  TodayStats get stats => TodayStats.from(tasks);
}
