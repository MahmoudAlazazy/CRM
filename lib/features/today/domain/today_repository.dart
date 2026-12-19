import 'today_task.dart';
import 'today_work.dart';

abstract interface class TodayRepository {
  Future<TodayWork> getTodayWork();

  /// Marks one task done (or open again) on the server and answers the task as
  /// the server now has it. A failure throws, so the screen can leave the tick
  /// where it was instead of pretending.
  Future<TodayTask> setTaskDone(TodayTask task, bool done);
}
