import 'package:material_ui/material_ui.dart';

import '../domain/app_permission.dart';
import '../domain/app_role.dart';
import '../domain/demo_account.dart';
import '../domain/session.dart';
import '../domain/usecases/get_session.dart';
import '../domain/usecases/set_role.dart';
import '../domain/usecases/sign_in.dart';
import '../domain/usecases/sign_out.dart';
import '../../../core/api/api_client.dart';

/// Holds the active session for the whole app.
class SessionController extends ChangeNotifier {
  SessionController({
    required this.getSession,
    required this.setRole,
    required this.signIn,
    this.signOutAction,
    AppRole initialRole = AppRole.sales,
  }) : _session = Session(role: initialRole);

  final GetSession getSession;
  final SetRole setRole;
  final SignIn signIn;
  final SignOut? signOutAction;

  Session _session;

  Session get session => _session;

  AppRole get role => _session.role;

  DemoAccount? get account => _session.account;

  bool get isSignedIn => _session.account != null;

  bool can(AppPermission permission) => _session.can(permission);

  Future<void> load() async {
    _session = await getSession();
    notifyListeners();
  }

  /// Null on success, otherwise the reason to show under the form.
  Future<String?> signInWith(String email, String password) async {
    try {
      final Session? result = await signIn(email, password);
      if (result == null) {
        return 'الإيميل أو كلمة المرور مش صح';
      }
      _session = result;
      notifyListeners();
      return null;
    } on ApiException catch (error) {
      return error.message;
    } on ApiUnreachable catch (error) {
      return error.message;
    }
  }

  /// Ends the session on the server and clears the device tokens.
  Future<void> signOut() async {
    await signOutAction?.call();
    _session = const Session(role: AppRole.sales);
    notifyListeners();
  }

  Future<void> switchRole(AppRole role) async {
    await setRole(role);
    _session = Session(role: role, account: _session.account);
    notifyListeners();
  }
}
