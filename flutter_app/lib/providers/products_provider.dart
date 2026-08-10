import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/errors/failure.dart';
import '../models/product.dart';
import 'core_providers.dart';
import '../models/pagination.dart';

class ProductsState {
  final List<Product> items;
  final Pagination? pagination;
  final bool isLoading;
  final bool isLoadingMore;
  final Failure? error;
  final String search;

  const ProductsState({
    this.items = const [],
    this.pagination,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.search = '',
  });

  ProductsState copyWith({
    List<Product>? items,
    Pagination? pagination,
    bool? isLoading,
    bool? isLoadingMore,
    Failure? error,
    String? search,
    bool clearError = false,
  }) {
    return ProductsState(
      items: items ?? this.items,
      pagination: pagination ?? this.pagination,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
      search: search ?? this.search,
    );
  }
}

class ProductsController extends StateNotifier<ProductsState> {
  final Ref ref;
  ProductsController(this.ref) : super(const ProductsState()) {
    fetch();
  }

  Future<void> fetch() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await ref.read(productsServiceProvider).getProducts(search: state.search, page: 1);
      state = state.copyWith(items: result.items, pagination: result.pagination, isLoading: false);
    } on Failure catch (f) {
      state = state.copyWith(isLoading: false, error: f);
    } catch (_) {
      state = state.copyWith(isLoading: false, error: const UnknownFailure());
    }
  }

  Future<void> loadMore() async {
    final pagination = state.pagination;
    if (pagination == null || !pagination.hasNextPage || state.isLoadingMore) return;
    state = state.copyWith(isLoadingMore: true);
    try {
      final result = await ref
          .read(productsServiceProvider)
          .getProducts(search: state.search, page: pagination.page + 1);
      state = state.copyWith(
        items: [...state.items, ...result.items],
        pagination: result.pagination,
        isLoadingMore: false,
      );
    } catch (_) {
      state = state.copyWith(isLoadingMore: false);
    }
  }

  void updateSearch(String query) {
    state = state.copyWith(search: query);
    fetch();
  }
}

final productsControllerProvider = StateNotifierProvider<ProductsController, ProductsState>((ref) {
  return ProductsController(ref);
});
