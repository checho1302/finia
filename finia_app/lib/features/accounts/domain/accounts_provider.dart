import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/accounts_repository.dart';
import '../../../core/models/account_model.dart';

final accountsRepoProvider = Provider((ref) => AccountsRepository());

final accountsProvider =
    AsyncNotifierProvider<AccountsNotifier, List<AccountModel>>(
  AccountsNotifier.new,
);

class AccountsNotifier extends AsyncNotifier<List<AccountModel>> {
  @override
  Future<List<AccountModel>> build() =>
      ref.read(accountsRepoProvider).getAll();

  Future<void> create(Map<String, dynamic> data) async {
    final acc = await ref.read(accountsRepoProvider).create(data);
    state = AsyncData([...state.valueOrNull ?? [], acc]);
  }

  Future<void> delete(String id) async {
    await ref.read(accountsRepoProvider).delete(id);
    state = AsyncData(
      (state.valueOrNull ?? []).where((a) => a.id != id).toList(),
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(accountsRepoProvider).getAll(),
    );
  }
}
