import 'package:flutter_test/flutter_test.dart';
import 'package:sakna_crm/core/api/api_client.dart';
import 'package:sakna_crm/core/config/app_config.dart';

/// A plain build points at the deployed server, so a phone works with no flags,
/// and an unconfigured client must fail with something a person can read.
void main() {
  test('a plain build points at the deployed server', () {
    // No flags, no saved address: the production host, never a machine address
    // that means nothing on a phone.
    expect(AppConfig.apiBaseUrl, contains('sakna-api.onrender.com'));
    expect(AppConfig.apiBaseUrl, isNot(contains('127.0.0.1')));
    expect(AppConfig.apiBaseUrl, isNot(contains('10.0.2.2')));
  });

  test('an unconfigured client refuses with an Arabic message, not a stack trace', () async {
    final ApiClient client = ApiClient(baseUrl: '');
    await expectLater(
      client.post('/auth/register', auth: false, body: <String, Object?>{}),
      throwsA(
        isA<ApiUnreachable>().having(
          (ApiUnreachable error) => error.message,
          'message',
          contains('مش متظبّط على عنوان السيرفر'),
        ),
      ),
    );
  });
}
