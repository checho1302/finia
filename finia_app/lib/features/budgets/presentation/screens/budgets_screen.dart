import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/models/budget_model.dart';
import '../../domain/budgets_provider.dart';
import '../../../transactions/domain/transactions_provider.dart';

class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  String _fmt(double v) {
    if (v >= 1000000) return '\$${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '\$${(v / 1000).toStringAsFixed(0)}K';
    return '\$${v.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgetsAsync = ref.watch(budgetsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Presupuestos', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddSheet(context, ref),
          ),
        ],
      ),
      body: budgetsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _ErrorView(
          onRetry: () => ref.read(budgetsProvider.notifier).refresh(),
        ),
        data: (budgets) {
          if (budgets.isEmpty) {
            return _EmptyView(onAdd: () => _showAddSheet(context, ref));
          }

          final totalLimit = budgets.fold(0.0, (s, b) => s + b.limit);
          final totalSpent = budgets.fold(0.0, (s, b) => s + b.spent);
          final overBudget = budgets.where((b) => b.isOver).length;

          return RefreshIndicator(
            onRefresh: () async => ref.read(budgetsProvider.notifier).refresh(),
            color: AppColors.primary,
            backgroundColor: AppColors.surface,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: _OverviewCard(
                    totalLimit: totalLimit,
                    totalSpent: totalSpent,
                    overBudget: overBudget,
                    fmt: _fmt,
                    budgets: budgets,
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (ctx, i) => _BudgetCard(
                        budget: budgets[i],
                        fmt: _fmt,
                        onDelete: () => ref.read(budgetsProvider.notifier).delete(budgets[i].id),
                      ),
                      childCount: budgets.length,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSheet(context, ref),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo presupuesto'),
      ),
    );
  }

  void _showAddSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => _AddBudgetSheet(
        ref: ref,
        onSave: (data) {
          ref.read(budgetsProvider.notifier).create(data);
          Navigator.pop(ctx);
        },
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  final double totalLimit, totalSpent;
  final int overBudget;
  final String Function(double) fmt;
  final List<BudgetModel> budgets;

  const _OverviewCard({
    required this.totalLimit,
    required this.totalSpent,
    required this.overBudget,
    required this.fmt,
    required this.budgets,
  });

  @override
  Widget build(BuildContext context) {
    final progress = totalLimit > 0 ? (totalSpent / totalLimit).clamp(0.0, 1.0) : 0.0;
    final color = overBudget > 0
        ? AppColors.danger
        : progress > 0.8
            ? AppColors.warning
            : AppColors.secondary;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total presupuestado',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(fmt(totalLimit),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
                    const SizedBox(height: 4),
                    Text('Gastado: ${fmt(totalSpent)}',
                        style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
              SizedBox(
                width: 80,
                height: 80,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 26,
                    sections: [
                      PieChartSectionData(
                        value: totalSpent.clamp(0, totalLimit),
                        color: color,
                        radius: 14,
                        showTitle: false,
                      ),
                      PieChartSectionData(
                        value: (totalLimit - totalSpent).clamp(0, totalLimit),
                        color: AppColors.surfaceLight,
                        radius: 14,
                        showTitle: false,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppColors.surfaceLight,
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${(progress * 100).toStringAsFixed(0)}% usado',
                  style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w500)),
              if (overBudget > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withAlpha(20),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('$overBudget excedido${overBudget > 1 ? 's' : ''}',
                      style: const TextStyle(color: AppColors.danger, fontSize: 11)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  final BudgetModel budget;
  final String Function(double) fmt;
  final VoidCallback onDelete;

  const _BudgetCard({required this.budget, required this.fmt, required this.onDelete});

  Color get _color {
    if (budget.isOver) return AppColors.danger;
    if (budget.isWarning) return AppColors.warning;
    return AppColors.secondary;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: budget.isOver
            ? Border.all(color: AppColors.danger.withAlpha(60))
            : null,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: _color.withAlpha(25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    budget.categoryIcon ?? '💰',
                    style: const TextStyle(fontSize: 22),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(budget.categoryName ?? 'General',
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    Text(
                      budget.isOver
                          ? '⚠️ Excedido por ${fmt(budget.spent - budget.limit)}'
                          : 'Quedan ${fmt(budget.remaining)}',
                      style: TextStyle(color: _color, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(fmt(budget.spent),
                      style: TextStyle(fontWeight: FontWeight.bold, color: _color, fontSize: 14)),
                  Text('/ ${fmt(budget.limit)}',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.textSecondary, size: 18),
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: budget.progress,
              minHeight: 6,
              backgroundColor: AppColors.surfaceLight,
              valueColor: AlwaysStoppedAnimation(_color),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('${budget.percentUsed.toStringAsFixed(0)}% usado',
                  style: TextStyle(color: _color, fontSize: 11)),
              if (budget.alertEnabled)
                Text('Alerta al ${budget.alertThreshold}%',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyView({required this.onAdd});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100, height: 100,
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: const Center(child: Text('📊', style: TextStyle(fontSize: 44))),
          ),
          const SizedBox(height: 24),
          const Text('Sin presupuestos', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          const SizedBox(height: 8),
          const Text(
            'Crea presupuestos por categoría para controlar tus gastos.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, height: 1.5),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(onPressed: onAdd, icon: const Icon(Icons.add), label: const Text('Crear presupuesto')),
        ],
      ),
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
        const SizedBox(height: 24),
        ElevatedButton(onPressed: onRetry, child: const Text('Reintentar')),
      ],
    ),
  );
}

class _AddBudgetSheet extends StatefulWidget {
  final WidgetRef ref;
  final void Function(Map<String, dynamic>) onSave;
  const _AddBudgetSheet({required this.ref, required this.onSave});

  @override
  State<_AddBudgetSheet> createState() => _AddBudgetSheetState();
}

class _AddBudgetSheetState extends State<_AddBudgetSheet> {
  final _limitCtrl = TextEditingController();
  String? _selectedCategoryId;
  int _alertThreshold = 80;

  @override
  void dispose() {
    _limitCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = widget.ref.watch(categoriesProvider);
    final month = DateTime.now().toIso8601String().substring(0, 7);

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(context).viewInsets.bottom + 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Nuevo presupuesto', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
          const SizedBox(height: 16),
          TextField(
            controller: _limitCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Límite de gasto',
              prefixIcon: Icon(Icons.attach_money),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Categoría', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          const SizedBox(height: 8),
          categoriesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
            error: (_, __) => const Text('Error cargando categorías',
                style: TextStyle(color: AppColors.danger)),
            data: (cats) {
              final expenses = cats.where((c) => c.type != 'income').toList();
              return Wrap(
                spacing: 8,
                runSpacing: 8,
                children: expenses.map((cat) {
                  final selected = _selectedCategoryId == cat.id;
                  final color = _parseColor(cat.color);
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategoryId = cat.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: selected ? color.withAlpha(30) : AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: selected ? color : Colors.transparent),
                      ),
                      child: Text(
                        '${cat.icon} ${cat.name}',
                        style: TextStyle(
                          color: selected ? color : AppColors.textSecondary,
                          fontSize: 12,
                          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text('Alerta al ', style: TextStyle(color: AppColors.textSecondary)),
              Text('$_alertThreshold%', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
              Expanded(
                child: Slider(
                  value: _alertThreshold.toDouble(),
                  min: 50,
                  max: 100,
                  divisions: 10,
                  activeColor: AppColors.primary,
                  onChanged: (v) => setState(() => _alertThreshold = v.toInt()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () {
              final limit = double.tryParse(_limitCtrl.text) ?? 0;
              if (limit <= 0) return;
              widget.onSave({
                'month': month,
                'limit': limit,
                if (_selectedCategoryId != null) 'categoryId': _selectedCategoryId,
                'alertEnabled': true,
                'alertThreshold': _alertThreshold,
              });
            },
            child: const Text('Crear presupuesto'),
          ),
        ],
      ),
    );
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceAll('#', '0xFF')));
    } catch (_) {
      return AppColors.primary;
    }
  }
}
