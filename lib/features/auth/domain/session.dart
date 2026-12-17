import 'app_permission.dart';
import 'app_role.dart';
import 'demo_account.dart';

/// The signed-in role, the account behind it, and what it may do.
class Session {
  const Session({required this.role, this.account});

  final AppRole role;
  final DemoAccount? account;

  Set<AppPermission> get permissions => role.permissions;

  bool can(AppPermission permission) => role.can(permission);
}
