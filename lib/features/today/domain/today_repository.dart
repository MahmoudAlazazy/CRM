import 'today_work.dart';

abstract interface class TodayRepository {
  Future<TodayWork> getTodayWork();
}
