import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/transactions_repository.dart';
import '../../../core/models/transaction_model.dart';
import '../../../core/network/api_client.dart';
import '../../../core/models/category_model.dart';
import '../../../core/models/account_model.dart';

final txRepoProvider = Provider((ref) => TransactionsRepository());

final txFilterProvider = StateProvider<String>((ref) => 'todos');
final txSearchProvider = StateProvider<String>((ref) => '');

class TransactionsNotifier extends AsyncNotifier<List<TransactionModel>> {
  @override
  Future<List<TransactionModel>> build() async {
    final filter = ref.watch(txFilterProvider);
    final search = ref.watch(txSearchProvider);
    final type = filter == 'todos' ? null : filter;
    final result = await ref.read(txRepoProvider).getAll(
          type: type,
          search: search.isEmpty ? null : search,
        );
    return result['items'] as List<TransactionModel>;
  }

  Future<void> create(Map<String, dynamic> data) async {
    await ref.read(txRepoProvider).create(data);
    ref.invalidateSelf();
  }

  Future<void> delete(String id) async {
    await ref.read(txRepoProvider).delete(id);
    state = AsyncData(
      (state.valueOrNull ?? []).where((t) => t.id != id).toList(),
    );
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
  }
}

final transactionsProvider =
    AsyncNotifierProvider<TransactionsNotifier, List<TransactionModel>>(
  TransactionsNotifier.new,
);

final categoriesProvider =
    FutureProvider.autoDispose<List<CategoryModel>>((ref) async {
  final res = await ApiClient().dio.get('/categories');
  final list = res.data as List? ?? [];
  return list
      .map((e) => CategoryModel.fromJson(e as Map<String, dynamic>))
      .toList();
});

final accountsListProvider =
    FutureProvider.autoDispose<List<AccountModel>>((ref) async {
  final res = await ApiClient().dio.get('/accounts');
  final list = res.data as List? ?? [];
  return list
      .map((e) => AccountModel.fromJson(e as Map<String, dynamic>))
      .toList();
});
