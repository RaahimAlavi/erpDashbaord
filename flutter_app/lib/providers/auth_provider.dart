import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/errors/failure.dart';
import '../models/user.dart';
import 'core_providers.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final AppUser? user;
  final bool isLoading;
  final Failure? error;

  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.isLoading = false,
    this.error,
  });

  AuthState copyWith({
    AuthStatus? status,
    AppUser? user,
    bool? isLoading,
    Failure? error,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  final Ref ref;
  AuthController(this.ref) : super(const AuthState()) {
    restoreSession();
  }

  /// Called once on app start: if a token exists, validate it against
  /// /auth/me. If that fails (expired/invalid), fall back to logged-out.
  Future<void> restoreSession() async {
    final tokenStorage = ref.read(tokenStorageProvider);
    final token = await tokenStorage.readToken();
    if (token == null) {
      state = state.copyWith(status: AuthStatus.unauthenticated);
      return;
    }

    try {
      final user = await ref.read(authServiceProvider).getCurrentUser();
      state = state.copyWith(status: AuthStatus.authenticated, user: user);
    } catch (_) {
      await tokenStorage.clearAll();
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await ref.read(authServiceProvider).login(email: email, password: password);
      await ref.read(tokenStorageProvider).saveToken(result.token);
      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: result.user,
        isLoading: false,
      );
    } on Failure catch (f) {
      state = state.copyWith(isLoading: false, error: f);
    } catch (_) {
      state = state.copyWith(isLoading: false, error: const UnknownFailure());
    }
  }

  Future<void> logout() async {
    await ref.read(authServiceProvider).logout();
    await ref.read(tokenStorageProvider).clearAll();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  /// Invoked by ApiClient's 401 interceptor - clears local session without
  /// calling the logout endpoint again (avoids a loop).
  Future<void> handleSessionExpired() async {
    await ref.read(tokenStorageProvider).clearAll();
    state = state.copyWith(
      status: AuthStatus.unauthenticated,
      user: null,
      error: const UnauthorizedFailure(),
    );
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(ref);
});
