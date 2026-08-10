import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/errors/failure.dart';
import '../models/customer.dart';
import '../models/pagination.dart';
import 'core_providers.dart';

class CustomersState {
  final List<Customer> items;
  final Pagination? pagination;
  final bool isLoading;
  final bool isLoadingMore;
  final Failure? error;
  final String search;

  const CustomersState({
    this.items = const [],
    this.pagination,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.search = '',
  });

  CustomersState copyWith({
    List<Customer>? items,
    Pagination? pagination,
    bool? isLoading,
    bool? isLoadingMore,
    Failure? error,
    String? search,
    bool clearError = false,
  }) {
    return CustomersState(
      items: items ?? this.items,
      pagination: pagination ?? this.pagination,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
      search: search ?? this.search,
    );
  }
}

class CustomersController extends StateNotifier<CustomersState> {
  final Ref ref;
  CustomersController(this.ref) : super(const CustomersState()) {
    fetch();
  }

  Future<void> fetch() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final result = await ref.read(customersServiceProvider).getCustomers(search: state.search, page: 1);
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
          .read(customersServiceProvider)
          .getCustomers(search: state.search, page: pagination.page + 1);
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

final customersControllerProvider = StateNotifierProvider<CustomersController, CustomersState>((ref) {
  return CustomersController(ref);
});
