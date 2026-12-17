/// What kind of work a task is, matching the filters on شغل النهارده.
enum TodayTaskKind { reply, followUp, viewing, system }

class TodayTask {
  const TodayTask({
    required this.id,
    required this.kind,
    required this.title,
    required this.meta,
    required this.time,
    this.isLate = false,
    this.isDone = false,
  });

  final String id;
  final TodayTaskKind kind;
  final String title;
  final String meta;
  final String time;
  final bool isLate;
  final bool isDone;

  TodayTask copyWith({bool? isDone}) => TodayTask(
    id: id,
    kind: kind,
    title: title,
    meta: meta,
    time: time,
    isLate: isLate,
    isDone: isDone ?? this.isDone,
  );
}
