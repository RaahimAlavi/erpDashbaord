import 'pagination.dart';

enum StockStatus { inStock, lowStock, outOfStock }

StockStatus _parseStockStatus(String? raw) {
  switch (raw) {
    case 'out_of_stock':
      return StockStatus.outOfStock;
    case 'low_stock':
      return StockStatus.lowStock;
    default:
      return StockStatus.inStock;
  }
}

class Product {
  final int id;
  final String name;
  final String sku;
  final double price;
  final int stock;
  final int unitsSold;
  final double revenue;
  final String category;
  final StockStatus stockStatus;

  const Product({
    required this.id,
    required this.name,
    required this.sku,
    required this.price,
    required this.stock,
    required this.unitsSold,
    required this.revenue,
    required this.category,
    required this.stockStatus,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int,
      name: json['name'] as String,
      sku: json['sku'] as String? ?? '',
      price: ((json['price'] as num?) ?? 0).toDouble(),
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      unitsSold: (json['unitsSold'] as num?)?.toInt() ?? 0,
      revenue: ((json['revenue'] as num?) ?? 0).toDouble(),
      category: json['category'] as String? ?? '',
      stockStatus: _parseStockStatus(json['stockStatus'] as String?),
    );
  }
}

class PagedProducts {
  final List<Product> items;
  final Pagination pagination;

  const PagedProducts({required this.items, required this.pagination});

  factory PagedProducts.fromJson(Map<String, dynamic> json) {
    return PagedProducts(
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => Product.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination: Pagination.fromJson(json['pagination'] as Map<String, dynamic>),
    );
  }
}
