import 'package:material_ui/material_ui.dart';

import '../../features/auth/domain/app_permission.dart';
import '../../features/auth/presentation/not_allowed_screen.dart';
import '../../features/auth/presentation/session_controller.dart';
import '../../features/today/presentation/today_work_screen.dart';
import '../di/app_scope.dart';
import 'app_screen.dart';

/// Pushes [screen] when the active session may open it, and shows the
/// not-allowed page otherwise. Call sites never check roles themselves.
Future<void> openScreen(
  BuildContext context,
  AppScreen screen,
  WidgetBuilder builder,
) {
  final SessionController session = AppScope.sessionOf(context);
  final AppPermission? needed = screen.permission;

  if (needed != null && !session.can(needed)) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext _) => NotAllowedScreen(
          session: session,
          screen: screen,
          onBack: () => Navigator.of(context).maybePop(),
          onGoToday: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(builder: (_) => const TodayWorkScreen()),
          ),
        ),
      ),
    );
  }

  return Navigator.of(context).push(MaterialPageRoute<void>(builder: builder));
}
