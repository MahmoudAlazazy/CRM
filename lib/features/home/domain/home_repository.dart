import 'home_overview.dart';

/// Source of the home screen data.
abstract interface class HomeRepository {
  Future<HomeOverview> fetchOverview();
}
