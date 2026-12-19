import '../domain/today_repository.dart';
import '../domain/today_task.dart';
import '../domain/today_work.dart';
import 'mock_today_data.dart';

class MockTodayRepository implements TodayRepository {
  const MockTodayRepository();

  @override
  Future<TodayWork> getTodayWork() async => MockTodayData.plan;

  @override
  Future<TodayTask> setTaskDone(TodayTask task, bool done) async =>
      task.copyWith(isDone: done);
}
