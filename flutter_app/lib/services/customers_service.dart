import '../core/network/api_client.dart';
import '../models/customer.dart';

class CustomersService {
  final ApiClient _client;
  CustomersService(this._client);

  Future<PagedCustomers> getCustomers({String? search, int page = 1, int limit = 20}) async {
    try {
      final response = await _client.dio.get('/customers', queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search,
        'page': page,
        'limit': limit,
      });
      return PagedCustomers.fromJson(response.data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw ApiClient.mapErrorToFailure(e, serverUrl: _client.baseUrl);
    }
  }
}
