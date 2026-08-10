import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/orders_provider.dart';
import '../../widgets/state_widgets.dart';
import '../../widgets/status_badge.dart';

class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  static const _statusOptions = ['All', 'pending', 'processing', 'delivered', 'cancelled'];
  String _selectedStatus = 'All';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        ref.read(ordersControllerProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    final controller = ref.read(ordersControllerProvider.notifier);
    controller.updateFilter(
      OrdersFilter(
        status: _selectedStatus == 'All' ? null : _selectedStatus,
        search: _searchController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(ordersControllerProvider);
    final dateFormat = DateFormat.MMMd();

    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by customer or order #',
                prefixIcon: const Icon(Icons.search_rounded),
                isDense: true,
              ),
              onSubmitted: (_) => _applyFilters(),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _statusOptions.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final status = _statusOptions[index];
                final selected = status == _selectedStatus;
                return ChoiceChip(
                  label: Text(status == 'All' ? 'All' : status[0].toUpperCase() + status.substring(1)),
                  selected: selected,
                  onSelected: (_) {
                    setState(() => _selectedStatus = status);
                    _applyFilters();
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(child: _buildList(state, dateFormat)),
        ],
      ),
    );
  }

  Widget _buildList(OrdersState state, DateFormat dateFormat) {
    if (state.isLoading && state.items.isEmpty) return const LoadingWidget();

    if (state.error != null && state.items.isEmpty) {
      return AppErrorWidget(
        error: state.error!,
        onRetry: () => ref.read(ordersControllerProvider.notifier).fetch(),
      );
    }

    if (state.items.isEmpty) {
      return const EmptyStateWidget(message: 'No orders match your filters', icon: Icons.receipt_long_outlined);
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(ordersControllerProvider.notifier).fetch(),
      child: ListView.separated(
        controller: _scrollController,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        itemCount: state.items.length + (state.pagination?.hasNextPage == true ? 1 : 0),
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index >= state.items.length) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            );
          }
          final order = state.items[index];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Order #${order.id}', style: const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 3),
                        Text(order.customerName, style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
                        const SizedBox(height: 3),
                        Text(
                          '${order.productName} • ${dateFormat.format(order.date)}',
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('\$${order.amount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 6),
                      StatusBadge(status: order.status),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
