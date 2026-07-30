import '../../../core/network/api_client.dart';

class DashboardRepository {
  final _dio = ApiClient().dio;

  Future<Map<String, dynamic>> getSummary(String month) async {
    final res = await _dio.get('/transactions/summary/$month');
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> getAiTip() async {
    final res = await _dio.get('/ai/tip');
    return res.data as Map<String, dynamic>;
  }
}
