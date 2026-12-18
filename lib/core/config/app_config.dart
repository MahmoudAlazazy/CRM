import 'package:shared_preferences/shared_preferences.dart';

/// Where the app talks to.
///
/// The order is fixed: the build's `--dart-define=API_BASE_URL=...` wins, then
/// the address saved on the device (used by a build made for a demo or a test
/// server), then the debug fallback to the machine that runs the server. A
/// release build never falls back, so a phone cannot silently point at an
/// address that cannot answer.
abstract final class AppConfig {
  /// The key the build passes: `--dart-define=API_BASE_URL=http://host:3000/api/v1`.
  static const String _fromDefine = String.fromEnvironment('API_BASE_URL');

  /// The key earlier builds used. Kept so those builds keep working.
  static const String _legacyDefine = String.fromEnvironment('SAKNA_API_URL');

  static const String _savedKey = 'api_base_url';

  /// A release build (`dart.vm.product`) never falls back to a development host.
  static const bool _isRelease = bool.fromEnvironment('dart.vm.product');

  static String _saved = '';

  /// Reads the address saved on this device, if one was. Called once at start.
  static Future<void> loadSaved() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      _saved = (prefs.getString(_savedKey) ?? '').trim();
    } catch (_) {
      _saved = '';
    }
  }

  /// Stores an address on this device for the next start.
  static Future<void> save(String url) async {
    final String clean = _clean(url);
    _saved = clean;
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      if (clean.isEmpty) {
        await prefs.remove(_savedKey);
      } else {
        await prefs.setString(_savedKey, clean);
      }
    } catch (_) {
      // A device that refuses to store it still uses the address this run.
    }
  }

  /// The production server is the default, so a plain build on a phone reaches
  /// the API with no flags. A `--dart-define=API_BASE_URL=...` build or a saved
  /// address overrides it for local work.
  static String get apiBaseUrl {
    final String built = _clean(_fromDefine);
    if (built.isNotEmpty) {
      return built;
    }
    final String legacy = _clean(_legacyDefine);
    if (legacy.isNotEmpty) {
      return legacy;
    }
    if (_saved.isNotEmpty) {
      return _saved;
    }
    return 'https://sakna-api.onrender.com/api/v1';
  }

  static bool get isConfigured => apiBaseUrl.isNotEmpty;

  static String _clean(String raw) {
    final String value = raw.trim();
    if (value.isEmpty) {
      return '';
    }
    return value.endsWith('/') ? value.substring(0, value.length - 1) : value;
  }
}
