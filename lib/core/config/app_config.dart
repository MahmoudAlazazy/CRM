/// Where the app talks to. No address is baked into the code: a build is given
/// one with `--dart-define=SAKNA_API_URL=...`, and only a debug build falls back
/// to the machine that runs the server.
abstract final class AppConfig {
  static const String _fromDefine = String.fromEnvironment('SAKNA_API_URL');

  /// A release build (`dart.vm.product`) never falls back to a development host.
  static const bool _isRelease = bool.fromEnvironment('dart.vm.product');

  /// Empty means the build was not configured — the API layer then refuses with
  /// a readable message instead of pointing at an address that cannot answer.
  static String get apiBaseUrl {
    final String raw = _fromDefine.trim();
    if (raw.isEmpty) {
      return _isRelease ? '' : 'http://10.0.2.2:3000/api/v1';
    }
    return raw.endsWith('/') ? raw.substring(0, raw.length - 1) : raw;
  }

  static bool get isConfigured => apiBaseUrl.isNotEmpty;
}
