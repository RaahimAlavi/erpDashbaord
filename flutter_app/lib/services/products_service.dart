import '../core/network/api_client.dart';
import '../models/product.dart';

class ProductsService {
  final ApiClient _client;
  ProductsService(this._client);

  Future<PagedProducts> getProducts({String? search, int page = 1, int limit = 20}) async {
    try {
      final response = await _client.dio.get('/products', queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search,
        'page': page,
        'limit': limit,
      });
      return PagedProducts.fromJson(response.data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw ApiClient.mapErrorToFailure(e, serverUrl: _client.baseUrl);
    }
  }
}
