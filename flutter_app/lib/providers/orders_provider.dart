import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/errors/failure.dart';
import '../models/order.dart';
import '../models/pagination.dart';
import 'core_providers.dart';

class OrdersFilter {
  final String? status;
  final String? search;
  final String? from;
  final String? to;

  const OrdersFilter({
    this.status,
    this.search,
    this.from,
    this.to,
  });

  OrdersFilter copyWith({
    String? status,
    String? search,
    String? from,
    String? to,
    bool clearStatus = false,
  }) {
    return OrdersFilter(
      status: clearStatus ? null : (status ?? this.status),
      search: search ?? this.search,
      from: from ?? this.from,
      to: to ?? this.to,
    );
  }
}

class OrdersState {
  final List<Order> items;
  final Pagination? pagination;
  final bool isLoading;
  final bool isLoadingMore;
  final Failure? error;
  final OrdersFilter filter;

  const OrdersState({
    this.items = const [],
    this.pagination,
    this.isLoading = false,
    this.isLoadingMore = false,
    this.error,
    this.filter = const OrdersFilter(),
  });

  OrdersState copyWith({
    List<Order>? items,
    Pagination? pagination,
    bool? isLoading,
    bool? isLoadingMore,
    Failure? error,
    OrdersFilter? filter,
    bool clearError = false,
  }) {
    return OrdersState(
      items: items ?? this.items,
      pagination: pagination ?? this.pagination,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      error: clearError ? null : (error ?? this.error),
      filter: filter ?? this.filter,
    );
  }
}

class OrdersController extends StateNotifier<OrdersState> {
  final Ref ref;

  OrdersController(this.ref) : super(const OrdersState()) {
    fetch();
  }

  Future<void> fetch() async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
    );

    try {
      final result = await ref
          .read(ordersServiceProvider)
          .getOrders(
            status: state.filter.status,
            search: state.filter.search,
            from: state.filter.from,
            to: state.filter.to,
            page: 1,
          );

      state = state.copyWith(
        items: result.items,
        pagination: result.pagination,
        isLoading: false,
      );
    } on Failure catch (f) {
      state = state.copyWith(
        isLoading: false,
        error: f,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        error: const UnknownFailure(),
      );
    }
  }

  Future<void> loadMore() async {
    final pagination = state.pagination;

    if (pagination == null ||
        !pagination.hasNextPage ||
        state.isLoadingMore) {
      return;
    }

    state = state.copyWith(
      isLoadingMore: true,
    );

    try {
      final result = await ref
          .read(ordersServiceProvider)
          .getOrders(
            status: state.filter.status,
            search: state.filter.search,
            from: state.filter.from,
            to: state.filter.to,
            page: pagination.page + 1,
          );

      state = state.copyWith(
        items: [
          ...state.items,
          ...result.items,
        ],
        pagination: result.pagination,
        isLoadingMore: false,
      );
    } catch (_) {
      state = state.copyWith(
        isLoadingMore: false,
      );
    }
  }

  void updateFilter(OrdersFilter filter) {
    state = state.copyWith(
      filter: filter,
    );

    fetch();
  }
}

final ordersControllerProvider =
    StateNotifierProvider<OrdersController, OrdersState>((ref) {
  return OrdersController(ref);
});