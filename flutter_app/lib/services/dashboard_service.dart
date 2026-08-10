import '../core/network/api_client.dart';
import '../models/dashboard.dart';

class DashboardService {
  final ApiClient _client;
  DashboardService(this._client);

  /// [days] selects the sales-trend window. The backend only accepts
  /// 7 / 30 / 90 and falls back to 30 for anything else.
  Future<DashboardData> getDashboard({int days = 30}) async {
    try {
      final response = await _client.dio.get(
        '/dashboard',
        queryParameters: {'days': days},
      );
      return DashboardData.fromJson(response.data['data'] as Map<String, dynamic>);
    } catch (e) {
      throw ApiClient.mapErrorToFailure(e, serverUrl: _client.baseUrl);
    }
  }

  Future<List<SalesPoint>> getSalesTrend({int days = 30}) async {
    try {
      final response = await _client.dio.get('/dashboard/sales', queryParameters: {'days': days});
      return (response.data['data'] as List<dynamic>)
          .map((e) => SalesPoint.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ApiClient.mapErrorToFailure(e, serverUrl: _client.baseUrl);
    }
  }
}
