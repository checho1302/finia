import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/goals_repository.dart';
import '../../../core/models/goal_model.dart';

final goalsRepoProvider = Provider((ref) => GoalsRepository());

final goalsProvider =
    AsyncNotifierProvider<GoalsNotifier, List<GoalModel>>(GoalsNotifier.new);

class GoalsNotifier extends AsyncNotifier<List<GoalModel>> {
  @override
  Future<List<GoalModel>> build() =>
      ref.read(goalsRepoProvider).getAll();

  Future<void> create(Map<String, dynamic> data) async {
    final goal = await ref.read(goalsRepoProvider).create(data);
    state = AsyncData([...state.valueOrNull ?? [], goal]);
  }

  Future<void> addContribution(String id, double amount) async {
    final updated = await ref.read(goalsRepoProvider).addContribution(id, amount);
    state = AsyncData(
      (state.valueOrNull ?? [])
          .map((g) => g.id == id ? updated : g)
          .toList(),
    );
  }

  Future<void> delete(String id) async {
    await ref.read(goalsRepoProvider).delete(id);
    state = AsyncData(
      (state.valueOrNull ?? []).where((g) => g.id != id).toList(),
    );
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(goalsRepoProvider).getAll(),
    );
  }
}
