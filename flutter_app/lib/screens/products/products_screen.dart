import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/product.dart';
import '../../providers/products_provider.dart';
import '../../widgets/state_widgets.dart';

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        ref.read(productsControllerProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _stockLabel(StockStatus status) {
    switch (status) {
      case StockStatus.outOfStock:
        return 'Out of stock';
      case StockStatus.lowStock:
        return 'Low stock';
      case StockStatus.inStock:
        return 'In stock';
    }
  }

  Color _stockColor(StockStatus status) {
    switch (status) {
      case StockStatus.outOfStock:
        return const Color(0xFFE5484D);
      case StockStatus.lowStock:
        return const Color(0xFFE0A106);
      case StockStatus.inStock:
        return const Color(0xFF15A362);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(productsControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search by name or SKU',
                prefixIcon: Icon(Icons.search_rounded),
                isDense: true,
              ),
              onSubmitted: (value) =>
                  ref.read(productsControllerProvider.notifier).updateSearch(value.trim()),
            ),
          ),
          Expanded(child: _buildList(state)),
        ],
      ),
    );
  }

  Widget _buildList(ProductsState state) {
    if (state.isLoading && state.items.isEmpty) return const LoadingWidget();

    if (state.error != null && state.items.isEmpty) {
      return AppErrorWidget(
        error: state.error!,
        onRetry: () => ref.read(productsControllerProvider.notifier).fetch(),
      );
    }

    if (state.items.isEmpty) {
      return const EmptyStateWidget(message: 'No products found', icon: Icons.inventory_2_outlined);
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(productsControllerProvider.notifier).fetch(),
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
          final product = state.items[index];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 3),
                        Text(
                          '${product.sku} • ${product.category}',
                          style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: _stockColor(product.stockStatus),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${_stockLabel(product.stockStatus)} (${product.stock})',
                              style: TextStyle(fontSize: 11.5, color: _stockColor(product.stockStatus)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('\$${product.price.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text('${product.unitsSold} sold', style: TextStyle(fontSize: 11.5, color: Colors.grey.shade500)),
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
