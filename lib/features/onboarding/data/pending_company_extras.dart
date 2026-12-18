import 'dart:convert';
import 'dart:typed_data';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/api/api_client.dart';

/// The company logo and the branch count the owner set during signup, before
/// there is an account to attach them to.
///
/// They are kept on the device and pushed once, right after the first successful
/// sign-in, then dropped — so a logo picked at signup is not lost and the user
/// never has to repeat the step.
abstract final class PendingCompanyExtras {
  static const String _logoKey = 'pending_company_logo';
  static const String _branchesKey = 'pending_company_branches';

  static Future<void> saveLogo(Uint8List bytes) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_logoKey, base64Encode(bytes));
    } catch (_) {
      // A device that refuses to store it still keeps the picture on screen.
    }
  }

  static Future<void> saveBranches(int count) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_branchesKey, count);
    } catch (_) {
      // Same: the number stays on screen even if it cannot be stored.
    }
  }

  static Future<void> clear() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove(_logoKey);
      await prefs.remove(_branchesKey);
    } catch (_) {
      // Nothing to do: the next sign-in tries again.
    }
  }

  /// Pushes whatever was kept during signup. Best effort: a failure leaves the
  /// local copy in place so the next sign-in tries again.
  static Future<void> pushPending(ApiClient client) async {
    SharedPreferences prefs;
    try {
      prefs = await SharedPreferences.getInstance();
    } catch (_) {
      return;
    }
    final String? logo = prefs.getString(_logoKey);
    final int branches = prefs.getInt(_branchesKey) ?? 0;

    bool ok = true;
    if (logo != null && logo.isNotEmpty) {
      try {
        await client.post('/files/logo', body: <String, String>{
          'filename': 'company-logo.png',
          'mimeType': 'image/png',
          'base64': logo,
        });
      } catch (_) {
        ok = false;
      }
    }
    if (branches > 0) {
      try {
        final ApiResponse existing = await client.get('/branches');
        final int already = ((existing.asObject['data'] as List<dynamic>?) ?? <dynamic>[]).length;
        for (int i = already; i < branches; i++) {
          await client.post('/branches', body: <String, Object?>{
            'name': 'فرع ${i + 1}',
          });
        }
      } catch (_) {
        ok = false;
      }
    }
    if (ok) {
      await clear();
    }
  }
}
