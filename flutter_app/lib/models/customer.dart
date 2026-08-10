// Pagination lives in pagination.dart. This file used to redeclare an
// identical copy, which would collide with the shared one for any library
// importing both.
import 'pagination.dart';

class Customer {
  final int id;
  final String name;
  final String email;
  final String phone;
  final int totalOrders;
  final double totalSpending;
  final DateTime? lastOrderDate;

  const Customer({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.totalOrders,
    required this.totalSpending,
    required this.lastOrderDate,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String? ?? '',
      totalOrders: (json['totalOrders'] as num?)?.toInt() ?? 0,
      totalSpending: ((json['totalSpending'] as num?) ?? 0).toDouble(),
      lastOrderDate: json['lastOrderDate'] != null
          ? DateTime.tryParse(json['lastOrderDate'] as String)
          : null,
    );
  }
}

class PagedCustomers {
  final List<Customer> items;
  final Pagination pagination;

  const PagedCustomers({
    required this.items,
    required this.pagination,
  });

  factory PagedCustomers.fromJson(Map<String, dynamic> json) {
    return PagedCustomers(
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => Customer.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination: Pagination.fromJson(
        json['pagination'] as Map<String, dynamic>,
      ),
    );
  }
}