import '../../../core/network/api_client.dart';
import '../../../core/models/transaction_model.dart';

class TransactionsRepository {
  final _dio = ApiClient().dio;

  Future<Map<String, dynamic>> getAll({
    int page = 1,
    int limit = 20,
    String? type,
    String? startDate,
    String? endDate,
    String? search,
  }) async {
    final params = <String, dynamic>{'page': page, 'limit': limit};
    if (type != null) params['type'] = type;
    if (startDate != null) params['startDate'] = startDate;
    if (endDate != null) params['endDate'] = endDate;
    if (search != null && search.isNotEmpty) params['search'] = search;

    final res = await _dio.get('/transactions', queryParameters: params);
    final data = res.data as Map<String, dynamic>;
    return {
      'items': (data['data'] as List? ?? [])
          .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      'total': data['total'] ?? 0,
      'page': data['page'] ?? 1,
    };
  }

  Future<TransactionModel> create(Map<String, dynamic> data) async {
    final res = await _dio.post('/transactions', data: data);
    return TransactionModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> delete(String id) async {
    await _dio.delete('/transactions/$id');
  }

  Future<Map<String, dynamic>> getSummary(String month) async {
    final res = await _dio.get('/transactions/summary/$month');
    return res.data as Map<String, dynamic>;
  }
}
