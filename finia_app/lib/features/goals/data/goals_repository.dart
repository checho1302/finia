import '../../../core/network/api_client.dart';
import '../../../core/models/goal_model.dart';

class GoalsRepository {
  final _dio = ApiClient().dio;

  Future<List<GoalModel>> getAll() async {
    final res = await _dio.get('/goals');
    final list = res.data as List? ?? [];
    return list.map((e) => GoalModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<GoalModel> create(Map<String, dynamic> data) async {
    final res = await _dio.post('/goals', data: data);
    return GoalModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<GoalModel> addContribution(String id, double amount) async {
    final res = await _dio.post('/goals/$id/contribute', data: {'amount': amount});
    return GoalModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> delete(String id) async {
    await _dio.delete('/goals/$id');
  }
}
