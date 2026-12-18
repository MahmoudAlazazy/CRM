import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:sakna_crm/core/api/api_client.dart';
import 'package:sakna_crm/core/storage/token_store.dart';
import 'package:sakna_crm/features/auth/data/api_session_repository.dart';

/// A server that rotates the refresh token, like the real one: a refresh token
/// is valid exactly once, and using it twice revokes the whole family.
class FakeServer {
  FakeServer({this.accessTokenValid = false});

  bool accessTokenValid;
  String refreshToken = 'refresh-1';
  int refreshCalls = 0;
  int meCalls = 0;

  late final MockClient client = MockClient((http.Request request) async {
    final String path = request.url.path;
    if (path.endsWith('/auth/refresh')) {
      refreshCalls++;
      final Map<String, dynamic> body =
          jsonDecode(request.body) as Map<String, dynamic>;
      if (body['refreshToken'] != refreshToken) {
        return http.Response(
          jsonEncode(<String, dynamic>{
            'error': <String, dynamic>{'code': 'TOKEN_REVOKED', 'message': 'reused'},
          }),
          401,
        );
      }
      refreshToken = 'refresh-${refreshCalls + 1}';
      accessTokenValid = true;
      return _json(<String, dynamic>{
        'data': <String, dynamic>{
          'accessToken': 'access-${refreshCalls + 1}',
          'refreshToken': refreshToken,
          'expiresIn': 900,
        },
      });
    }
    if (path.endsWith('/me')) {
      meCalls++;
      if (!accessTokenValid) {
        return http.Response(
          jsonEncode(<String, dynamic>{
            'error': <String, dynamic>{'code': 'TOKEN_INVALID', 'message': 'expired'},
          }),
          401,
        );
      }
      return _json(<String, dynamic>{
        'data': <String, dynamic>{
          'user': <String, dynamic>{'fullName': 'محمود محمد', 'email': 'm@sakna.dev'},
          'role': <String, dynamic>{'key': 'company_owner', 'name': 'صاحب الشركة'},
          'permissions': <String>['dashboard.view'],
        },
      });
    }
    // Any other authenticated read: an empty success, so a 401 on /me is the
    // only thing that drives the refresh here.
    return http.Response('{"data":{}}', 200);
  });
}

http.Response _json(Map<String, dynamic> body) => http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      200,
      headers: <String, String>{'content-type': 'application/json; charset=utf-8'},
    );

void main() {
  test('an expired access token is renewed before the first screen', () async {
    final FakeServer server = FakeServer();
    final InMemoryTokenStore store = InMemoryTokenStore();
    await store.write(
      StoredTokens(
        accessToken: 'access-old',
        refreshToken: 'refresh-1',
        expiresAt: DateTime.now().subtract(const Duration(minutes: 1)),
      ),
    );
    final ApiClient client = ApiClient(baseUrl: 'http://x/api/v1', httpClient: server.client);
    final ApiSessionRepository repository =
        ApiSessionRepository(client: client, tokenStore: store);

    final session = await repository.current();

    expect(session.account?.name, 'محمود محمد');
    expect(server.refreshCalls, 1);
    final StoredTokens? saved = await store.read();
    expect(saved?.refreshToken, 'refresh-2');
  });

  test('two parallel 401s send the refresh token once', () async {
    final FakeServer server = FakeServer();
    final InMemoryTokenStore store = InMemoryTokenStore();
    await store.write(
      StoredTokens(
        accessToken: 'access-old',
        refreshToken: 'refresh-1',
        expiresAt: DateTime.now().add(const Duration(minutes: 10)),
      ),
    );
    final ApiClient client = ApiClient(baseUrl: 'http://x/api/v1', httpClient: server.client);
    final ApiSessionRepository repository =
        ApiSessionRepository(client: client, tokenStore: store);
    // A normal launch first: the session is live and the tokens are known.
    await repository.current();
    final int refreshesAfterLaunch = server.refreshCalls;

    // Then the access token expires while the user is inside the app, and two
    // screens ask for data at the same moment.
    server.accessTokenValid = false;
    final List<ApiResponse> answers = await Future.wait(<Future<ApiResponse>>[
      client.get('/me'),
      client.get('/dashboard/summary'),
    ]);

    expect(answers.length, 2);
    expect(
      server.refreshCalls - refreshesAfterLaunch,
      1,
      reason: 'the rotated token must never be sent twice',
    );
  });

  test('a signed-out device stays signed out', () async {
    final FakeServer server = FakeServer();
    final InMemoryTokenStore store = InMemoryTokenStore();
    final ApiClient client = ApiClient(baseUrl: 'http://x/api/v1', httpClient: server.client);
    final ApiSessionRepository repository =
        ApiSessionRepository(client: client, tokenStore: store);

    final session = await repository.current();
    expect(session.account, isNull);
    expect(server.refreshCalls, 0);
  });
}
