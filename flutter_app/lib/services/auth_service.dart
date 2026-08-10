import '../core/network/api_client.dart';
import '../models/user.dart';

class AuthResult {
  final String token;
  final AppUser user;
  const AuthResult({required this.token, required this.user});
}

class AuthService {
  final ApiClient _client;
  AuthService(this._client);

  Future<AuthResult> login({required String email, required String password}) async {
    try {
      final response = await _client.dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });
      final data = response.data['data'] as Map<String, dynamic>;
      return AuthResult(
        token: data['token'] as String,
        user: AppUser.fromJson(data['user'] as Map<String, dynamic>),
      );
    } catch (e) {
      throw ApiClient.mapErrorToFailure(e, serverUrl: _client.baseUrl);
    }
  }

  Future<AppUser> getCurrentUser() async {
    try {
      final response = await _client.dio.get('/auth/me');
      final data = response.data['data'] as Map<String, dynamic>;
      return AppUser.fromJson(data['user'] as Map<String, dynamic>);
    } catch (e) {
      throw ApiClient.mapErrorToFailure(e, serverUrl: _client.baseUrl);
    }
  }

  Future<void> logout() async {
    try {
      await _client.dio.post('/auth/logout');
    } catch (_) {
      // Logout is best-effort server-side (JWT is stateless) - local token
      // clearing in the provider is what actually matters.
    }
  }
}
