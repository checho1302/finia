import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/dashboard_repository.dart';
import '../../auth/domain/auth_provider.dart';
import '../../../core/models/transaction_model.dart';
import '../../../core/network/api_client.dart';

final dashboardRepoProvider = Provider((ref) => DashboardRepository());

final currentMonthProvider = StateProvider<String>(
  (ref) => DateTime.now().toIso8601String().substring(0, 7),
);

final summaryProvider =
    FutureProvider.autoDispose<Map<String, dynamic>>((ref) {
  final month = ref.watch(currentMonthProvider);
  return ref.read(dashboardRepoProvider).getSummary(month);
});

final recentTransactionsProvider =
    FutureProvider.autoDispose<List<TransactionModel>>((ref) async {
  final res = await ApiClient().dio.get('/transactions', queryParameters: {
    'page': 1,
    'limit': 5,
  });
  final data = res.data as Map<String, dynamic>;
  final list = data['data'] as List? ?? [];
  return list
      .map((e) => TransactionModel.fromJson(e as Map<String, dynamic>))
      .toList();
});

final aiTipProvider = FutureProvider.autoDispose<String>((ref) async {
  try {
    final data = await ref.read(dashboardRepoProvider).getAiTip();
    return data['tip']?.toString() ?? '';
  } catch (_) {
    return '';
  }
});

final loggedUserProvider = FutureProvider.autoDispose<Map<String, dynamic>?>((ref) {
  return ref.read(authRepositoryProvider).getCurrentUser();
});
