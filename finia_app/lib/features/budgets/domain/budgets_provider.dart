import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/budgets_repository.dart';
import '../../../core/models/budget_model.dart';

final budgetsRepoProvider = Provider((ref) => BudgetsRepository());

final budgetsMonthProvider = StateProvider<String>(
  (ref) => DateTime.now().toIso8601String().substring(0, 7),
);

final budgetsProvider =
    AsyncNotifierProvider<BudgetsNotifier, List<BudgetModel>>(
  BudgetsNotifier.new,
);

class BudgetsNotifier extends AsyncNotifier<List<BudgetModel>> {
  @override
  Future<List<BudgetModel>> build() {
    final month = ref.watch(budgetsMonthProvider);
    return ref.read(budgetsRepoProvider).getAll(month);
  }

  Future<void> create(Map<String, dynamic> data) async {
    final budget = await ref.read(budgetsRepoProvider).create(data);
    state = AsyncData([...state.valueOrNull ?? [], budget]);
  }

  Future<void> delete(String id) async {
    await ref.read(budgetsRepoProvider).delete(id);
    state = AsyncData(
      (state.valueOrNull ?? []).where((b) => b.id != id).toList(),
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    final month = ref.read(budgetsMonthProvider);
    state = await AsyncValue.guard(
      () => ref.read(budgetsRepoProvider).getAll(month),
    );
  }
}
