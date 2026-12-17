import '../today_repository.dart';
import '../today_work.dart';

class GetTodayWork {
  const GetTodayWork(this._repository);

  final TodayRepository _repository;

  Future<TodayWork> call() => _repository.getTodayWork();
}
