import '../../../core/network/api_client.dart';

class AiRepository {
  final _dio = ApiClient().dio;

  Future<Map<String, dynamic>> analyze({String? month, String? question}) async {
    final body = <String, dynamic>{};
    if (month != null) body['month'] = month;
    if (question != null) body['question'] = question;
    final res = await _dio.post('/ai/analyze', data: body);
    return res.data as Map<String, dynamic>;
  }

  Future<String> getTip() async {
    final res = await _dio.get('/ai/tip');
    final data = res.data as Map<String, dynamic>;
    return data['tip']?.toString() ?? '';
  }

  Future<String> categorize(String description, double amount) async {
    final res = await _dio.post('/ai/categorize', data: {
      'description': description,
      'amount': amount,
    });
    final data = res.data as Map<String, dynamic>;
    return data['category']?.toString() ?? 'otros';
  }
}
