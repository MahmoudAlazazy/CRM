import 'package:material_ui/material_ui.dart';

import '../../features/auth/domain/app_permission.dart';
import '../../features/auth/presentation/not_allowed_screen.dart';
import '../../features/auth/presentation/session_controller.dart';
import '../di/app_scope.dart';
import 'app_screen.dart';

/// Blocks a screen the current role may not open.
///
/// Screens wrap themselves once with their [AppScreen] entry; the permission
/// itself lives only in the route table.
class PermissionGate extends StatelessWidget {
  const PermissionGate({required this.screen, required this.child, super.key});

  final AppScreen screen;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final SessionController session = AppScope.sessionOf(context);
    final AppPermission? needed = screen.permission;
    if (needed == null || session.can(needed)) {
      return child;
    }
    return NotAllowedScreen(
      session: session,
      screen: screen,
      onBack: () => Navigator.of(context).maybePop(),
    );
  }
}
