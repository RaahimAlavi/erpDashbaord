import '../core/network/api_client.dart';
import '../models/order.dart';

class OrdersService {
  final ApiClient _client;
  OrdersService(this._client);

  Future<PagedOrders> getOrders({
    String? status,
    String? from,
    String? to,
    String? search,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      final response = await _client.dio.get('/orders', queryParameters: {
        if (status != null && status.isNotEmpty) 'status': status,
        if (from != null) 'from': from,
        if (to != null) 'to': to,
        if (search != null && search.isNotEmpty) 'search': search,
        'page': page,
        'limit': limit,
      });
      return PagedOrders.fromJson(response.data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw ApiClient.mapErrorToFailure(e, serverUrl: _client.baseUrl);
    }
  }
}
