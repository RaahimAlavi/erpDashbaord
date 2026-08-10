import 'pagination.dart';
class Order {
  final int id;
  final String customerName;
  final String productName;
  final int quantity;
  final double amount;
  final String status;
  final String paymentStatus;
  final DateTime date;

  const Order({
    required this.id,
    required this.customerName,
    required this.productName,
    required this.quantity,
    required this.amount,
    required this.status,
    required this.paymentStatus,
    required this.date,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as int,
      customerName: json['customerName'] as String,
      productName: json['productName'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      amount: ((json['amount'] as num?) ?? 0).toDouble(),
      status: json['status'] as String,
      paymentStatus: json['paymentStatus'] as String? ?? '',
      date: DateTime.parse(json['date'] as String),
    );
  }
}

class PagedOrders {
  final List<Order> items;
  final Pagination pagination;

  const PagedOrders({
    required this.items,
    required this.pagination,
  });

  factory PagedOrders.fromJson(Map<String, dynamic> json) {
    return PagedOrders(
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => Order.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination: Pagination.fromJson(
        json['pagination'] as Map<String, dynamic>,
      ),
    );
  }
}