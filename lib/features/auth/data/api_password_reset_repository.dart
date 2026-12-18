import '../../../core/api/api_client.dart';

/// How the reset code actually left the server.
enum PasswordResetDelivery {
  /// The provider accepted the message.
  sent,

  /// No verified sending domain yet: mail only reaches the account owner's address.
  sandbox,

  /// The provider refused the message. The technical detail stays in the server log.
  failed;

  static PasswordResetDelivery fromCode(String? code) {
    switch (code) {
      case 'sent':
        return PasswordResetDelivery.sent;
      case 'failed':
        return PasswordResetDelivery.failed;
      default:
        return PasswordResetDelivery.sandbox;
    }
  }
}

class PasswordResetRequestResult {
  const PasswordResetRequestResult({
    required this.message,
    required this.delivery,
  });

  final String message;
  final PasswordResetDelivery delivery;
}

/// Forgot / reset password against the real API.
///
/// Both calls are public: they run before anyone has a session. The server's
/// answer to the request is deliberately the same whether the address exists or
/// not, and the app shows that answer as it comes.
class ApiPasswordResetRepository {
  const ApiPasswordResetRepository(this._client);

  final ApiClient _client;

  Future<PasswordResetRequestResult> requestCode(String email) async {
    final ApiResponse response = await _client.post(
      '/auth/forgot-password',
      body: <String, String>{'email': email.trim()},
      auth: false,
    );
    final Map<String, dynamic> data = response.asObject;
    return PasswordResetRequestResult(
      message: (data['message'] as String?) ??
          'إذا كان البريد مسجّلًا عندنا، وصلك كود من ٦ أرقام.',
      delivery: PasswordResetDelivery.fromCode(data['delivery'] as String?),
    );
  }

  Future<void> reset({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await _client.post(
      '/auth/reset-password',
      body: <String, String>{
        'email': email.trim(),
        'code': code.trim(),
        'newPassword': newPassword,
      },
      auth: false,
    );
  }
}
