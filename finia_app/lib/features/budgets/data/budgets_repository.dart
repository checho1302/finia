import '../../../core/network/api_client.dart';
import '../../../core/models/budget_model.dart';

class BudgetsRepository {
  final _dio = ApiClient().dio;

  Future<List<BudgetModel>> getAll(String month) async {
    final res = await _dio.get('/budgets', queryParameters: {'month': month});
    final list = res.data as List? ?? [];
    return list.map((e) => BudgetModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<BudgetModel> create(Map<String, dynamic> data) async {
    final res = await _dio.post('/budgets', data: data);
    return BudgetModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<BudgetModel> update(String id, Map<String, dynamic> data) async {
    final res = await _dio.patch('/budgets/$id', data: data);
    return BudgetModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> delete(String id) async {
    await _dio.delete('/budgets/$id');
  }
}
