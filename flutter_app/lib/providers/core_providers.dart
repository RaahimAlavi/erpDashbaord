import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/config/server_config.dart';
import '../core/network/api_client.dart';
import '../core/storage/token_storage.dart';
import '../services/auth_service.dart';
import '../services/dashboard_service.dart';
import '../services/orders_service.dart';
import '../services/customers_service.dart';
import '../services/products_service.dart';
import 'auth_provider.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

final serverUrlStoreProvider = Provider<ServerUrlStore>((ref) => ServerUrlStore());

/// Overridden in `main()` with the value read from storage, so the very first
/// request already points at the right host. Without this the app would build
/// an ApiClient against the platform default and only correct itself after an
/// async read had completed - a race that shows up as one spurious failure on
/// every cold start.
final initialServerUrlProvider = Provider<String>(
  (ref) => ServerConfig.defaultBaseUrl,
);

/// The API host currently in use. Changing it rebuilds [apiClientProvider].
class ServerUrlController extends StateNotifier<String> {
  final ServerUrlStore _store;

  ServerUrlController({required ServerUrlStore store, required String initial})
      : _store = store,
        super(initial);

  /// Locked when the URL was baked in with --dart-define.
  bool get isLocked => ServerConfig.hasCompileTimeOverride;

  Future<void> update(String raw) async {
    if (isLocked) return;
    state = await _store.save(raw);
  }

  Future<void> resetToDefault() async {
    if (isLocked) return;
    await _store.clear();
    state = ServerConfig.defaultBaseUrl;
  }
}

final serverUrlProvider = StateNotifierProvider<ServerUrlController, String>((ref) {
  return ServerUrlController(
    store: ref.watch(serverUrlStoreProvider),
    initial: ref.watch(initialServerUrlProvider),
  );
});

/// The ApiClient needs a callback for 401s that clears auth state - defined
/// here (rather than inside ApiClient itself) to avoid a circular import
/// between the network layer and the auth provider.
final apiClientProvider = Provider<ApiClient>((ref) {
  final tokenStorage = ref.watch(tokenStorageProvider);
  // watch (not read): pointing the app at a new host swaps the Dio instance.
  final baseUrl = ref.watch(serverUrlProvider);

  return ApiClient(
    tokenStorage: tokenStorage,
    baseUrl: baseUrl,
    onUnauthorized: () async {
      await ref.read(authControllerProvider.notifier).handleSessionExpired();
    },
  );
});

final authServiceProvider = Provider<AuthService>((ref) => AuthService(ref.watch(apiClientProvider)));
final dashboardServiceProvider =
    Provider<DashboardService>((ref) => DashboardService(ref.watch(apiClientProvider)));
final ordersServiceProvider = Provider<OrdersService>((ref) => OrdersService(ref.watch(apiClientProvider)));
final customersServiceProvider =
    Provider<CustomersService>((ref) => CustomersService(ref.watch(apiClientProvider)));
final productsServiceProvider =
    Provider<ProductsService>((ref) => ProductsService(ref.watch(apiClientProvider)));
