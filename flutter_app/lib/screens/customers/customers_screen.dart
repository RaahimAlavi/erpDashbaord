import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/customers_provider.dart';
import '../../widgets/state_widgets.dart';

class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        ref.read(customersControllerProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(customersControllerProvider);
    final currency = NumberFormat.compactCurrency(symbol: '\$');
    final dateFormat = DateFormat.yMMMd();

    return Scaffold(
      appBar: AppBar(title: const Text('Customers')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search by name or email',
                prefixIcon: Icon(Icons.search_rounded),
                isDense: true,
              ),
              onSubmitted: (value) =>
                  ref.read(customersControllerProvider.notifier).updateSearch(value.trim()),
            ),
          ),
          Expanded(
            child: _buildList(state, currency, dateFormat),
          ),
        ],
      ),
    );
  }

  Widget _buildList(CustomersState state, NumberFormat currency, DateFormat dateFormat) {
    if (state.isLoading && state.items.isEmpty) return const LoadingWidget();

    if (state.error != null && state.items.isEmpty) {
      return AppErrorWidget(
        error: state.error!,
        onRetry: () => ref.read(customersControllerProvider.notifier).fetch(),
      );
    }

    if (state.items.isEmpty) {
      return const EmptyStateWidget(message: 'No customers found', icon: Icons.people_outline);
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(customersControllerProvider.notifier).fetch(),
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
          final customer = state.items[index];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.12),
                    child: Text(
                      customer.name.isNotEmpty ? customer.name[0].toUpperCase() : '?',
                      style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(customer.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 3),
                        Text(customer.email, style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600)),
                        const SizedBox(height: 3),
                        Text(
                          '${customer.totalOrders} orders'
                          '${customer.lastOrderDate != null ? " • last ${dateFormat.format(customer.lastOrderDate!)}" : ""}',
                          style: TextStyle(fontSize: 11.5, color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                  ),
                  Text(currency.format(customer.totalSpending), style: const TextStyle(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
