import 'package:flutter_test/flutter_test.dart';
import 'package:sakna_crm/core/api/api_client.dart';
import 'package:sakna_crm/core/config/app_config.dart';

/// No address may be baked into the code, and an unconfigured build must fail
/// with something a person can read.
void main() {
  test('no address is baked in', () {
    // A debug build without a define falls back to the emulator host, never to
    // 127.0.0.1 (which on a phone means the phone itself).
    expect(AppConfig.apiBaseUrl, isNot(contains('127.0.0.1')));
    expect(AppConfig.apiBaseUrl, anyOf(isEmpty, contains('10.0.2.2')));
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
