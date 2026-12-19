import '../today_repository.dart';
import '../today_task.dart';

/// Ticks a task off (or back on) on the server.
class SetTaskDone {
  const SetTaskDone(this._repository);

  final TodayRepository _repository;

  Future<TodayTask> call(TodayTask task, bool done) =>
      _repository.setTaskDone(task, done);
}
