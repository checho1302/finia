import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/models/transaction_model.dart';
import '../../domain/transactions_provider.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  String _fmt(double v) {
    if (v.abs() >= 1000000) return '\$${(v / 1000000).toStringAsFixed(1)}M';
    if (v.abs() >= 1000) return '\$${(v / 1000).toStringAsFixed(0)}K';
    return '\$${v.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(txFilterProvider);
    final txAsync = ref.watch(transactionsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Movimientos', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.tune_outlined),
            onPressed: () => _showFilterSheet(context, ref),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => ref.read(txSearchProvider.notifier).state = v,
              decoration: InputDecoration(
                hintText: 'Buscar movimiento...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          ref.read(txSearchProvider.notifier).state = '';
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),

          // Filtros
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: ['todos', 'income', 'expense'].map((f) {
                final labels = {'todos': 'Todos', 'income': 'Ingresos', 'expense': 'Gastos'};
                final selected = filter == f;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => ref.read(txFilterProvider.notifier).state = f,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary : AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        labels[f]!,
                        style: TextStyle(
                          color: selected ? Colors.white : AppColors.textSecondary,
                          fontSize: 13,
                          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // Lista
          Expanded(
            child: txAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => _ErrorView(
                onRetry: () => ref.read(transactionsProvider.notifier).refresh(),
              ),
              data: (txs) {
                if (txs.isEmpty) return _EmptyView(filter: filter);

                final totalIncome = txs
                    .where((t) => t.isIncome)
                    .fold(0.0, (s, t) => s + t.amount);
                final totalExpense = txs
                    .where((t) => t.isExpense)
                    .fold(0.0, (s, t) => s + t.amount);

                return Column(
                  children: [
                    // Summary strip
                    if (filter == 'todos')
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                        child: Row(
                          children: [
                            Expanded(child: _SummaryChip(
                              icon: Icons.arrow_downward,
                              color: AppColors.income,
                              label: 'Ingresos',
                              value: _fmt(totalIncome),
                            )),
                            const SizedBox(width: 10),
                            Expanded(child: _SummaryChip(
                              icon: Icons.arrow_upward,
                              color: AppColors.expense,
                              label: 'Gastos',
                              value: _fmt(totalExpense),
                            )),
                          ],
                        ),
                      ),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: () async =>
                            ref.read(transactionsProvider.notifier).refresh(),
                        color: AppColors.primary,
                        backgroundColor: AppColors.surface,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: txs.length,
                          itemBuilder: (ctx, i) => _TxCard(
                            tx: txs[i],
                            onDelete: () => _confirmDelete(context, ref, txs[i]),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/transactions/add'),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, TransactionModel tx) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Eliminar movimiento'),
        content: Text('¿Eliminar "${tx.description}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(transactionsProvider.notifier).delete(tx.id);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _showFilterSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Filtrar por tipo',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 16),
            ...['todos', 'income', 'expense'].map((f) {
              final labels = {'todos': 'Todos los movimientos', 'income': 'Solo ingresos', 'expense': 'Solo gastos'};
              final icons = {'todos': Icons.list, 'income': Icons.arrow_downward, 'expense': Icons.arrow_upward};
              final colors = {'todos': AppColors.primary, 'income': AppColors.income, 'expense': AppColors.expense};
              return ListTile(
                leading: Icon(icons[f], color: colors[f]),
                title: Text(labels[f]!),
                trailing: ref.watch(txFilterProvider) == f
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  ref.read(txFilterProvider.notifier).state = f;
                  Navigator.pop(ctx);
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label, value;
  const _SummaryChip({required this.icon, required this.color, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: color.withAlpha(20),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: color.withAlpha(40)),
    ),
    child: Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
          Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 15)),
        ]),
      ],
    ),
  );
}

class _TxCard extends StatelessWidget {
  final TransactionModel tx;
  final VoidCallback onDelete;
  const _TxCard({required this.tx, required this.onDelete});

  String _emoji(String? name) {
    final n = (name ?? '').toLowerCase();
    if (n.contains('aliment') || n.contains('comida')) return '🍔';
    if (n.contains('transport')) return '🚌';
    if (n.contains('entrete')) return '🎬';
    if (n.contains('salud')) return '💊';
    if (n.contains('hogar')) return '🏠';
    if (n.contains('ingreso') || n.contains('salario')) return '💼';
    if (n.contains('ropa')) return '👗';
    if (n.contains('deporte')) return '💪';
    return '💰';
  }

  @override
  Widget build(BuildContext context) {
    final color = tx.isIncome ? AppColors.income : AppColors.primary;
    return Dismissible(
      key: Key(tx.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppColors.danger.withAlpha(30),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.delete_outline, color: AppColors.danger),
      ),
      confirmDismiss: (_) async {
        onDelete();
        return false;
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: color.withAlpha(25),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(child: Text(_emoji(tx.categoryName), style: const TextStyle(fontSize: 20))),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tx.description,
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(tx.categoryName ?? 'Sin categoría',
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ],
          )),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(
              '${tx.isIncome ? '+' : '-'}\$${tx.amount.toStringAsFixed(0)}',
              style: TextStyle(
                color: tx.isIncome ? AppColors.income : AppColors.textPrimary,
                fontWeight: FontWeight.bold, fontSize: 14,
              ),
            ),
            Text(tx.formattedDate,
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
          ]),
        ]),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  final String filter;
  const _EmptyView({required this.filter});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('📭', style: TextStyle(fontSize: 48)),
        const SizedBox(height: 16),
        Text(
          filter == 'todos' ? 'Sin movimientos aún' : 'Sin ${filter == 'income' ? 'ingresos' : 'gastos'}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        const SizedBox(height: 8),
        const Text('Agrega tu primer movimiento con el botón +',
            style: TextStyle(color: AppColors.textSecondary)),
      ],
    ),
  );
}

class _ErrorView extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorView({required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.wifi_off_outlined, color: AppColors.textSecondary, size: 48),
        const SizedBox(height: 16),
        const Text('Sin conexión', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('No se pudieron cargar los movimientos',
            style: TextStyle(color: AppColors.textSecondary)),
        const SizedBox(height: 24),
        ElevatedButton(onPressed: onRetry, child: const Text('Reintentar')),
      ],
    ),
  );
}
