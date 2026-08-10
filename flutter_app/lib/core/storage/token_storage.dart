import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';

/// Wraps flutter_secure_storage so the rest of the app never touches the
/// storage plugin directly - makes it trivial to swap storage backends
/// later without hunting through the codebase.
class TokenStorage {
  final FlutterSecureStorage _storage;

  TokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  Future<void> saveToken(String token) {
    return _storage.write(key: AppConstants.secureStorageTokenKey, value: token);
  }

  Future<String?> readToken() {
    return _storage.read(key: AppConstants.secureStorageTokenKey);
  }

  Future<void> deleteToken() {
    return _storage.delete(key: AppConstants.secureStorageTokenKey);
  }

  Future<void> clearAll() async {
    await _storage.delete(key: AppConstants.secureStorageTokenKey);
    await _storage.delete(key: AppConstants.secureStorageUserKey);
  }
}
