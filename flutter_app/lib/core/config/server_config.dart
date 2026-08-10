import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Resolves which API host this build should talk to.
///
/// Precedence (highest first):
///   1. `--dart-define=API_BASE_URL=...`  - locked in at compile time, CI/release
///   2. A URL the user saved in-app       - needed for physical devices, which
///                                          must reach the dev machine's LAN IP
///   3. Platform default                  - emulator/simulator/desktop loopback
///
/// The platform default matters: on Android, `localhost` resolves to the
/// *phone/emulator itself*, not the machine running the backend. The emulator
/// exposes the host's loopback as 10.0.2.2. Getting this wrong surfaces as a
/// Dio `connectionError`, which the UI used to report as "no internet
/// connection" - misleading, since the network is fine.
class ServerConfig {
  ServerConfig._();

  static const String _compileTimeUrl = String.fromEnvironment('API_BASE_URL');

  static const int defaultPort = 4000;
  static const String apiPath = '/api/v1';

  static bool get hasCompileTimeOverride => _compileTimeUrl.isNotEmpty;

  /// Host address that reaches the developer's machine from this platform.
  static String get defaultHost {
    if (kIsWeb) return 'localhost';
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        // Emulator alias for the host's 127.0.0.1. A real handset needs the
        // machine's LAN IP instead - set it in-app via Server settings.
        return '10.0.2.2';
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        return 'localhost';
    }
  }

  static String get defaultBaseUrl => 'http://$defaultHost:$defaultPort$apiPath';

  /// Turns loose user input into a usable base URL.
  ///
  /// Accepts `192.168.1.5`, `192.168.1.5:4000`, `http://host/api/v1`, etc.
  /// Missing scheme defaults to http, missing port to [defaultPort] (http
  /// only - an https URL is assumed to be a real deployment on 443), and a
  /// missing path to [apiPath].
  static String normalize(String raw) {
    final input = raw.trim();
    if (input.isEmpty) return defaultBaseUrl;

    final withScheme =
        input.contains('://') ? input : 'http://$input';

    final Uri parsed;
    try {
      parsed = Uri.parse(withScheme);
    } on FormatException {
      return defaultBaseUrl;
    }
    if (parsed.host.isEmpty) return defaultBaseUrl;

    final isHttps = parsed.scheme == 'https';
    final port = parsed.hasPort
        ? parsed.port
        : (isHttps ? 443 : defaultPort);

    var path = parsed.path.replaceAll(RegExp(r'/+$'), '');
    if (path.isEmpty) path = apiPath;

    // Omit the port when it's the scheme's default, to keep the URL tidy.
    final isDefaultPort = (isHttps && port == 443) || (!isHttps && port == 80);
    final authority = isDefaultPort ? parsed.host : '${parsed.host}:$port';

    return '${parsed.scheme}://$authority$path';
  }

  /// Strips [apiPath] back off, for showing a friendlier value in the UI.
  static String toDisplay(String baseUrl) {
    return baseUrl.endsWith(apiPath)
        ? baseUrl.substring(0, baseUrl.length - apiPath.length)
        : baseUrl;
  }
}

/// Persists the user-chosen server URL. Reuses flutter_secure_storage (already
/// a dependency for the JWT) rather than pulling in shared_preferences just
/// for one string.
class ServerUrlStore {
  static const _key = 'api_base_url';

  final FlutterSecureStorage _storage;

  ServerUrlStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  /// Compile-time override always wins, so a release build can't be pointed
  /// somewhere else by leftover on-device state.
  Future<String> read() async {
    if (ServerConfig.hasCompileTimeOverride) {
      return ServerConfig.normalize(
        const String.fromEnvironment('API_BASE_URL'),
      );
    }
    try {
      final saved = await _storage.read(key: _key);
      if (saved != null && saved.isNotEmpty) return saved;
    } catch (_) {
      // Keystore unavailable (rare, some rooted/older devices) - fall through.
    }
    return ServerConfig.defaultBaseUrl;
  }

  Future<String> save(String raw) async {
    final normalized = ServerConfig.normalize(raw);
    await _storage.write(key: _key, value: normalized);
    return normalized;
  }

  Future<void> clear() => _storage.delete(key: _key);
}
