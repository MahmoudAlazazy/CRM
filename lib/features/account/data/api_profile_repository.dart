import 'dart:convert';
import 'dart:typed_data';

import '../../../core/api/api_client.dart';
import '../domain/my_profile.dart';

/// The person's own profile: read it, change it, change the picture and the
/// password. Every call is answered by the server; nothing is kept locally.
class ApiProfileRepository {
  ApiProfileRepository(this._client);

  final ApiClient _client;

  Future<MyProfile> fetch() async {
    final Map<String, dynamic> body = (await _client.get('/me')).asObject;
    final Map<String, dynamic> user =
        (body['user'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final Map<String, dynamic> membership =
        (body['membership'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final Map<String, dynamic> tenant =
        (body['tenant'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    return MyProfile(
      fullName: (user['fullName'] as String?) ?? '',
      email: (user['email'] as String?) ?? '',
      phone: (user['phone'] as String?) ?? '',
      roleName: (membership['roleName'] as String?) ?? '',
      companyName: (tenant['name'] as String?) ?? '',
      avatarUrl: user['avatarUrl'] as String?,
    );
  }

  Future<MyProfile> update({
    String? fullName,
    String? phone,
    String? email,
  }) async {
    await _client.patch(
      '/me',
      body: <String, Object?>{
        if (fullName != null) 'fullName': fullName,
        if (phone != null) 'phone': phone,
        if (email != null) 'email': email,
      },
    );
    return fetch();
  }

  /// Uploads the picture and answers its path on the API.
  Future<String> uploadAvatar(Uint8List bytes, String mimeType) async {
    final Map<String, dynamic> body = (await _client.post(
      '/me/avatar',
      body: <String, Object?>{
        'filename': 'avatar',
        'mimeType': mimeType,
        'base64': base64Encode(bytes),
      },
    )).asObject;
    return (body['avatarUrl'] as String?) ?? '';
  }

  Future<void> changePassword(String current, String next) async {
    await _client.post(
      '/me/password',
      body: <String, Object?>{'currentPassword': current, 'newPassword': next},
    );
  }
}
