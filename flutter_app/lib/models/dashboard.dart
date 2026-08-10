// Every `fromJson` here tolerates missing/null fields. The backend is still
// evolving toward the real SQL schema, and a dashboard that throws because
// one aggregate wasn't sent is worse than one that renders without it.

double _toDouble(dynamic v) => (v as num?)?.toDouble() ?? 0;
int _toInt(dynamic v) => (v as num?)?.toInt() ?? 0;

/// Nullable on purpose: null means "no baseline to compare against", which is
/// different from "no change". The UI renders nothing rather than a fake 0%.
double? _toNullableDouble(dynamic v) => (v as num?)?.toDouble();

class DashboardDeltas {
  final double? monthSalesPct;
  final double? weekSalesPct;
  final double? monthOrdersPct;
  final double? monthProfitPct;

  const DashboardDeltas({
    this.monthSalesPct,
    this.weekSalesPct,
    this.monthOrdersPct,
    this.monthProfitPct,
  });

  factory DashboardDeltas.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const DashboardDeltas();
    return DashboardDeltas(
      monthSalesPct: _toNullableDouble(json['monthSalesPct']),
      weekSalesPct: _toNullableDouble(json['weekSalesPct']),
      monthOrdersPct: _toNullableDouble(json['monthOrdersPct']),
      monthProfitPct: _toNullableDouble(json['monthProfitPct']),
    );
  }
}

class DashboardSummary {
  final double totalSales;
  final double todaySales;
  final double weekSales;
  final double monthSales;
  final int totalOrders;
  final int pendingOrders;
  final int completedOrders;
  final int totalCustomers;
  final double profit;
  final double marginPct;
  final double averageOrderValue;
  final int activeCustomers;
  final DashboardDeltas deltas;

  const DashboardSummary({
    required this.totalSales,
    required this.todaySales,
    required this.weekSales,
    required this.monthSales,
    required this.totalOrders,
    required this.pendingOrders,
    required this.completedOrders,
    required this.totalCustomers,
    required this.profit,
    required this.marginPct,
    required this.averageOrderValue,
    required this.activeCustomers,
    required this.deltas,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) {
    return DashboardSummary(
      totalSales: _toDouble(json['totalSales']),
      todaySales: _toDouble(json['todaySales']),
      weekSales: _toDouble(json['weekSales']),
      monthSales: _toDouble(json['monthSales']),
      totalOrders: _toInt(json['totalOrders']),
      pendingOrders: _toInt(json['pendingOrders']),
      completedOrders: _toInt(json['completedOrders']),
      totalCustomers: _toInt(json['totalCustomers']),
      profit: _toDouble(json['profit']),
      marginPct: _toDouble(json['marginPct']),
      averageOrderValue: _toDouble(json['averageOrderValue']),
      activeCustomers: _toInt(json['activeCustomersInScope']),
      deltas: DashboardDeltas.fromJson(json['deltas'] as Map<String, dynamic>?),
    );
  }
}

class SalesPoint {
  final DateTime date;
  final double total;

  const SalesPoint({required this.date, required this.total});

  factory SalesPoint.fromJson(Map<String, dynamic> json) {
    return SalesPoint(
      date: DateTime.parse(json['date'] as String),
      total: _toDouble(json['total']),
    );
  }
}

class RecentOrder {
  final int id;
  final String customerName;
  final String? productName;
  final double amount;
  final String status;
  final DateTime date;

  const RecentOrder({
    required this.id,
    required this.customerName,
    required this.amount,
    required this.status,
    required this.date,
    this.productName,
  });

  factory RecentOrder.fromJson(Map<String, dynamic> json) {
    return RecentOrder(
      id: _toInt(json['id']),
      customerName: json['customerName'] as String? ?? 'Unknown customer',
      productName: json['productName'] as String?,
      amount: _toDouble(json['amount']),
      status: json['status'] as String? ?? 'pending',
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

class TopProduct {
  final int id;
  final String name;
  final String? category;
  final int unitsSold;
  final double revenue;

  const TopProduct({
    required this.id,
    required this.name,
    required this.unitsSold,
    required this.revenue,
    this.category,
  });

  factory TopProduct.fromJson(Map<String, dynamic> json) {
    return TopProduct(
      id: _toInt(json['id']),
      name: json['name'] as String? ?? 'Unnamed product',
      category: json['category'] as String?,
      unitsSold: _toInt(json['unitsSold']),
      revenue: _toDouble(json['revenue']),
    );
  }
}

class StatusSlice {
  final String status;
  final int count;
  final double amount;
  final double percentage;

  const StatusSlice({
    required this.status,
    required this.count,
    required this.amount,
    required this.percentage,
  });

  factory StatusSlice.fromJson(Map<String, dynamic> json) {
    return StatusSlice(
      status: json['status'] as String? ?? 'unknown',
      count: _toInt(json['count']),
      amount: _toDouble(json['amount']),
      percentage: _toDouble(json['percentage']),
    );
  }
}

class LowStockItem {
  final int id;
  final String name;
  final String sku;
  final int stock;
  final int reorderLevel;
  final bool isOutOfStock;

  const LowStockItem({
    required this.id,
    required this.name,
    required this.sku,
    required this.stock,
    required this.reorderLevel,
    required this.isOutOfStock,
  });

  factory LowStockItem.fromJson(Map<String, dynamic> json) {
    return LowStockItem(
      id: _toInt(json['id']),
      name: json['name'] as String? ?? 'Unnamed product',
      sku: json['sku'] as String? ?? '',
      stock: _toInt(json['stock']),
      reorderLevel: _toInt(json['reorderLevel']),
      isOutOfStock: json['isOutOfStock'] as bool? ?? false,
    );
  }
}

class DashboardData {
  final DashboardSummary summary;
  final List<SalesPoint> salesTrend;
  final List<RecentOrder> recentOrders;
  final List<TopProduct> topProducts;
  final List<StatusSlice> statusBreakdown;
  final List<LowStockItem> lowStock;
  final int trendDays;
  final String? scope;

  const DashboardData({
    required this.summary,
    required this.salesTrend,
    required this.recentOrders,
    required this.topProducts,
    required this.statusBreakdown,
    required this.lowStock,
    required this.trendDays,
    this.scope,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    List<T> parseList<T>(String key, T Function(Map<String, dynamic>) fromJson) {
      final raw = json[key] as List<dynamic>? ?? const [];
      return raw
          .whereType<Map<String, dynamic>>()
          .map(fromJson)
          .toList(growable: false);
    }

    return DashboardData(
      summary: DashboardSummary.fromJson(
        (json['summary'] as Map<String, dynamic>?) ?? const {},
      ),
      salesTrend: parseList('salesTrend', SalesPoint.fromJson),
      recentOrders: parseList('recentOrders', RecentOrder.fromJson),
      topProducts: parseList('topProducts', TopProduct.fromJson),
      statusBreakdown: parseList('statusBreakdown', StatusSlice.fromJson),
      lowStock: parseList('lowStock', LowStockItem.fromJson),
      trendDays: (json['trendDays'] as num?)?.toInt() ?? 30,
      scope: json['scope'] as String?,
    );
  }
}
