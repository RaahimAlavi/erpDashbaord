import '../config/server_config.dart';

/// Central place for values that vary between environments / builds.
///
/// For a real release, pass the API host at build time:
///   flutter run --dart-define=API_BASE_URL=https://api.yourcompany.com/api/v1
class AppConstants {
  AppConstants._();

  /// Resolved per-platform - see [ServerConfig]. Android emulators cannot
  /// reach the host machine via `localhost`, so this is NOT a constant.
  static String get apiBaseUrl => ServerConfig.defaultBaseUrl;

  static const String secureStorageTokenKey = 'auth_token';
  static const String secureStorageUserKey = 'auth_user';

  /// Default dashboard auto-refresh interval.
  static const Duration defaultRefreshInterval = Duration(seconds: 45);

  static const Duration requestTimeout = Duration(seconds: 15);
}
