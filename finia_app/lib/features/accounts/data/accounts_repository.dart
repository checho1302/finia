import '../../../core/network/api_client.dart';
import '../../../core/models/account_model.dart';

class AccountsRepository {
  final _dio = ApiClient().dio;

  Future<List<AccountModel>> getAll() async {
    final res = await _dio.get('/accounts');
    final list = res.data as List? ?? [];
    return list.map((e) => AccountModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<AccountModel> create(Map<String, dynamic> data) async {
    final res = await _dio.post('/accounts', data: data);
    return AccountModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<AccountModel> update(String id, Map<String, dynamic> data) async {
    final res = await _dio.patch('/accounts/$id', data: data);
    return AccountModel.fromJson(res.data as Map<String, dynamic>);
  }

  Future<void> delete(String id) async {
    await _dio.delete('/accounts/$id');
  }
}
