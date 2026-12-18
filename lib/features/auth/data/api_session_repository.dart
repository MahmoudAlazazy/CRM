import 'dart:async';

import '../../../core/api/api_client.dart';
import '../../onboarding/data/pending_company_extras.dart';
import '../../../core/storage/token_store.dart';
import '../domain/app_role.dart';
import '../domain/demo_account.dart';
import '../domain/session.dart';
import '../domain/session_repository.dart';

/// Signs in against the real API and keeps the session in the device keystore.
///
/// The role comes from the server (the membership's role), and the permissions
/// carried by [Session] are that role's bundle — the same matrix the server seeds,
/// so a screen and its endpoint always agree.
class ApiSessionRepository implements SessionRepository {
  ApiSessionRepository({required ApiClient client, required TokenStore tokenStore})
      : _client = client,
        _tokens = tokenStore {
    _client.onUnauthorized = _refresh;
  }

  final ApiClient _client;
  final TokenStore _tokens;

  Session _session = const Session(role: AppRole.sales);
  StoredTokens? _current;

  /// One refresh at a time. The server rotates the refresh token and revokes the
  /// whole session family if an old one is used twice, so two parallel 401s must
  /// never send it twice — that used to sign the user out on the next launch.
  Future<bool>? _refreshing;

  @override
  Future<Session> current() async {
    final StoredTokens? stored = await _tokens.read();
    if (stored == null) return _session;
    _current = stored;
    _client.accessToken = stored.accessToken;

    // A launch more than fifteen minutes after the last one starts with an
    // expired access token. Renew it first, so the first screen does not have to
    // discover that through a 401 on every request it makes.
    if (stored.expiresAt.isBefore(DateTime.now().add(const Duration(seconds: 30)))) {
      await _refresh();
    }

    try {
      final ApiResponse response = await _client.get('/me');
      final Map<String, dynamic> profile = response.asObject;
      _session = _toSession(profile);
      // Keep the tokens that are current after the call, not the ones read
      // before it: a refresh inside this call may have replaced them, and
      // writing the old pair back would make the next launch reuse a rotated
      // refresh token — which the server treats as theft and answers by
      // revoking the whole session.
      final StoredTokens live = _current ?? stored;
      await _tokens.write(
        StoredTokens(
          accessToken: live.accessToken,
          refreshToken: live.refreshToken,
          expiresAt: live.expiresAt,
          profile: profile,
        ),
      );
      return _session;
    } on ApiException catch (error) {
      // Only a real "you are not signed in" clears the device. A 402/403/500
      // from an unrelated check must not throw the person out.
      if (error.isUnauthorized) await _clear();
      return _session = const Session(role: AppRole.sales);
    } on ApiUnreachable {
      // Offline with a stored session: keep the last known identity rather than
      // throwing the user back to the login screen.
      final Map<String, dynamic>? profile = stored.profile;
      if (profile != null) _session = _toSession(profile);
      return _session;
    }
  }

  @override
  Future<Session?> signIn(String email, String password) async {
    try {
      final ApiResponse response = await _client.post(
        '/auth/login',
        body: <String, String>{'email': email.trim(), 'password': password},
        auth: false,
      );
      final Map<String, dynamic> data = response.asObject;
      await _persist(data);
      _session = _toSession(data);
      // What the owner set during signup follows the first sign-in to the server.
      unawaited(PendingCompanyExtras.pushPending(_client));
      return _session;
    } on ApiException catch (error) {
      if (error.isUnauthorized) return null;
      rethrow;
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.post('/auth/logout');
    } catch (_) {
      // Signing out locally must work even when the server cannot be reached.
    }
    await _clear();
    _session = const Session(role: AppRole.sales);
  }

  /// Kept for the role-matrix test harness. Nothing in the UI calls it: the app
  /// can no longer change its own role, the server decides it.
  @override
  Future<void> saveRole(AppRole role) async {
    _session = Session(role: role, account: _session.account);
  }

  Future<bool> _refresh() {
    final Future<bool>? inFlight = _refreshing;
    if (inFlight != null) return inFlight;
    final Future<bool> started = _refreshOnce();
    _refreshing = started;
    return started.whenComplete(() {
      if (identical(_refreshing, started)) _refreshing = null;
    });
  }

  Future<bool> _refreshOnce() async {
    final StoredTokens? stored = _current;
    if (stored == null) return false;
    try {
      final ApiResponse response = await _client.post(
        '/auth/refresh',
        body: <String, String>{'refreshToken': stored.refreshToken},
        auth: false,
      );
      final Map<String, dynamic> data = response.asObject;
      await _persist(data);
      _session = _toSession(data);
      return true;
    } on ApiException {
      await _clear();
      return false;
    } on ApiUnreachable {
      return false;
    }
  }

  Future<void> _persist(Map<String, dynamic> data) async {
    final String access = '${data['accessToken']}';
    final String refresh = '${data['refreshToken']}';
    final int expiresIn = (data['expiresIn'] as num?)?.toInt() ?? 900;
    final StoredTokens tokens = StoredTokens(
      accessToken: access,
      refreshToken: refresh,
      expiresAt: DateTime.now().add(Duration(seconds: expiresIn)),
      profile: data,
    );
    _current = tokens;
    _client.accessToken = access;
    await _tokens.write(tokens);
  }

  Future<void> _clear() async {
    _current = null;
    _client.accessToken = null;
    await _tokens.clear();
  }

  Session _toSession(Map<String, dynamic> data) {
    final Map<String, dynamic> user =
        (data['user'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final Map<String, dynamic> membership =
        (data['membership'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final Map<String, dynamic> tenant =
        (data['tenant'] as Map<String, dynamic>?) ?? <String, dynamic>{};

    final AppRole role = _roleFrom(membership['roleKey'] as String?);

    return Session(
      role: role,
      account: DemoAccount(
        email: '${user['email'] ?? ''}',
        password: '',
        name: '${user['fullName'] ?? ''}',
        role: role,
        company: '${tenant['name'] ?? ''}',
        status: 'نشط',
        lastSeen: 'الآن',
        phone: '${user['phone'] ?? ''}',
      ),
    );
  }

  AppRole _roleFrom(String? roleKey) {
    switch (roleKey) {
      case 'company_owner':
        return AppRole.companyOwner;
      case 'team_manager':
        return AppRole.teamManager;
      case 'sales':
        return AppRole.sales;
      case 'assistant':
        return AppRole.assistant;
      case 'system_owner':
        return AppRole.systemOwner;
      default:
        return AppRole.sales;
    }
  }
}
