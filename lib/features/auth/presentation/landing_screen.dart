import 'package:material_ui/material_ui.dart';

import '../../console/presentation/console_companies_screen.dart';
import '../../home/presentation/home_screen.dart';
import '../../today/presentation/today_work_screen.dart';
import '../domain/app_permission.dart';
import '../domain/session.dart';

/// The first screen after sign-in: the widest thing the signed-in role may open.
///
/// The system owner carries no permission inside a company, so the dashboard
/// and today's work are both closed to them and the console is where they
/// start. Everyone else lands on the dashboard, or on today's work when the
/// dashboard is closed to them.
Widget landingScreenFor(Session session) {
  if (session.can(AppPermission.systemConsoleView)) {
    return const ConsoleCompaniesScreen();
  }
  if (session.can(AppPermission.dashboardView)) {
    return const HomeScreen();
  }
  return const TodayWorkScreen();
}
