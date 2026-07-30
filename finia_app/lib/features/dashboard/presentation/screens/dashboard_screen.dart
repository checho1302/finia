import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/models/transaction_model.dart';
import '../../../auth/domain/auth_provider.dart';
import '../../domain/dashboard_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  String _fmtCOP(num v) {
    if (v.abs() >= 1000000) return '\$${(v / 1000000).toStringAsFixed(1)}M';
    if (v.abs() >= 1000) return '\$${(v / 1000).toStringAsFixed(0)}K';
    return '\$$v';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(summaryProvider);
    final recentAsync = ref.watch(recentTransactionsProvider);
    final aiTipAsync = ref.watch(aiTipProvider);
    final user = ref.watch(currentUserProvider);
    final month = ref.watch(currentMonthProvider);

    final monthLabel = DateFormat('MMMM yyyy', 'es').format(
      DateTime.parse('$month-01'),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(summaryProvider);
            ref.invalidate(recentTransactionsProvider);
            ref.invalidate(aiTipProvider);
          },
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hola, ${user?.firstName ?? 'Usuario'} 👋',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold, fontSize: 24),
                          ),
                          Text(
                            '$monthLabel • Colombia 🇨🇴',
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 13),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => context.go('/ai'),
                            icon: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withAlpha(30),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(Icons.auto_awesome,
                                  color: AppColors.primary, size: 20),
                            ),
                          ),
                          Stack(
                            children: [
                              IconButton(
                                onPressed: () {},
                                icon: const Icon(Icons.notifications_outlined),
                              ),
                              Positioned(
                                right: 8, top: 8,
                                child: Container(
                                  width: 8, height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppColors.danger,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: summaryAsync.when(
                    loading: () => _SkeletonSummary(),
                    error: (e, _) => _ErrorCard(
                      message: 'Sin conexión al servidor',
                      onRetry: () => ref.invalidate(summaryProvider),
                    ),
                    data: (summary) => _SummaryContent(
                      summary: summary,
                      recentAsync: recentAsync,
                      aiTipAsync: aiTipAsync,
                      fmtCOP: _fmtCOP,
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/transactions/add'),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text('Agregar', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _SummaryContent extends StatelessWidget {
  final Map<String, dynamic> summary;
  final AsyncValue<List<TransactionModel>> recentAsync;
  final AsyncValue<String> aiTipAsync;
  final String Function(num) fmtCOP;

  const _SummaryContent({
    required this.summary,
    required this.recentAsync,
    required this.aiTipAsync,
    required this.fmtCOP,
  });

  @override
  Widget build(BuildContext context) {
    final totalIncome = (summary['totalIncome'] as num?)?.toDouble() ?? 0.0;
    final totalExpense = (summary['totalExpense'] as num?)?.toDouble() ?? 0.0;
    final balance = (summary['balance'] as num?)?.toDouble() ?? 0.0;
    final savingsRate = (summary['savingsRate'] as num?)?.toDouble() ?? 0.0;
    final count = (summary['count'] as num?)?.toInt() ?? 0;
    final byCategory = summary['byCategory'] as List? ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Balance card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF6366F1), Color(0xFF4338CA)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withAlpha(100),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(children: [
                Icon(Icons.account_balance_wallet_outlined,
                    color: Colors.white70, size: 16),
                SizedBox(width: 6),
                Text('Balance del mes',
                    style: TextStyle(color: Colors.white70, fontSize: 13)),
              ]),
              const SizedBox(height: 10),
              Text(
                fmtCOP(balance),
                style: const TextStyle(
                    color: Colors.white, fontSize: 38, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(30),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      savingsRate >= 0
                          ? Icons.trending_up
                          : Icons.trending_down,
                      color: Colors.white,
                      size: 12,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${savingsRate.toStringAsFixed(0)}% de ahorro',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _MiniStat(
                    label: 'Ingresos 💚',
                    value: fmtCOP(totalIncome),
                    color: const Color(0xFF6EE7B7),
                    icon: Icons.arrow_downward,
                  ),
                  const SizedBox(width: 32),
                  _MiniStat(
                    label: 'Gastos 🔴',
                    value: fmtCOP(totalExpense),
                    color: const Color(0xFFFCA5A5),
                    icon: Icons.arrow_upward,
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(child: _StatCard(emoji: '💰', label: 'Ahorro', value: '${savingsRate.toStringAsFixed(0)}%', color: AppColors.secondary)),
            const SizedBox(width: 10),
            Expanded(child: _StatCard(emoji: '📊', label: 'Movimientos', value: '$count', color: AppColors.primary)),
            const SizedBox(width: 10),
            Expanded(child: _StatCard(emoji: '📈', label: 'Ingresos', value: fmtCOP(totalIncome), color: AppColors.warning)),
          ],
        ),

        if (byCategory.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Text('🏆 Top gastos por categoría',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
          const SizedBox(height: 12),
          ...byCategory.take(4).map((cat) {
            final c = cat as Map<String, dynamic>;
            final name = c['categoryName']?.toString() ?? 'Otros';
            final total = (c['total'] as num?)?.toDouble() ?? 0.0;
            final pct = (c['percentage'] as num?)?.toDouble() ?? 0.0;
            return _CategoryItem(
              emoji: _emojiForCategory(name),
              name: name,
              amount: fmtCOP(total),
              percent: (pct / 100).clamp(0.0, 1.0),
              color: AppColors.primary,
            );
          }),
        ],

        // AI tip
        aiTipAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, __) => const SizedBox.shrink(),
          data: (tip) {
            if (tip.isEmpty) return const SizedBox.shrink();
            return Column(
              children: [
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: () => GoRouter.of(context).go('/ai'),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.primary.withAlpha(60)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withAlpha(30),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text('🤖', style: TextStyle(fontSize: 22)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Consejo de tu IA ✨',
                                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                              const SizedBox(height: 4),
                              Text(tip,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                    height: 1.5,
                                  )),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: AppColors.textSecondary),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),

        const SizedBox(height: 24),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('🕐 Últimos movimientos',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
            TextButton(
              onPressed: () => GoRouter.of(context).go('/transactions'),
              child: const Text('Ver todo →'),
            ),
          ],
        ),
        const SizedBox(height: 8),

        recentAsync.when(
          loading: () => const _SkeletonTransactions(),
          error: (_, __) => const SizedBox.shrink(),
          data: (txs) {
            if (txs.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(
                  child: Text('Sin movimientos este mes',
                      style: TextStyle(color: AppColors.textSecondary)),
                ),
              );
            }
            return Column(
              children: txs.map((tx) => _TxItem(tx: tx)).toList(),
            );
          },
        ),
      ],
    );
  }

  String _emojiForCategory(String name) {
    final n = name.toLowerCase();
    if (n.contains('aliment') || n.contains('comida')) return '🍔';
    if (n.contains('transport')) return '🚌';
    if (n.contains('entrete') || n.contains('ocio')) return '🎬';
    if (n.contains('salud')) return '💊';
    if (n.contains('hogar') || n.contains('arriendo')) return '🏠';
    if (n.contains('ropa')) return '👗';
    if (n.contains('deporte')) return '💪';
    if (n.contains('tecnolog')) return '💻';
    return '💰';
  }
}

class _SkeletonSummary extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        height: 180,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      const SizedBox(height: 16),
      Row(
        children: List.generate(3, (i) => Expanded(
          child: Container(
            margin: EdgeInsets.only(right: i < 2 ? 10 : 0),
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        )),
      ),
    ],
  );
}

class _SkeletonTransactions extends StatelessWidget {
  const _SkeletonTransactions();

  @override
  Widget build(BuildContext context) => Column(
    children: List.generate(3, (_) => Container(
      margin: const EdgeInsets.only(bottom: 8),
      height: 68,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
    )),
  );
}

class _ErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorCard({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.danger.withAlpha(60)),
    ),
    child: Row(
      children: [
        const Icon(Icons.wifi_off_outlined, color: AppColors.danger),
        const SizedBox(width: 12),
        Expanded(child: Text(message,
            style: const TextStyle(color: AppColors.textSecondary))),
        TextButton(onPressed: onRetry, child: const Text('Reintentar')),
      ],
    ),
  );
}

class _MiniStat extends StatelessWidget {
  final String label, value;
  final Color color;
  final IconData icon;
  const _MiniStat({required this.label, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: color, size: 16),
      const SizedBox(width: 6),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
        Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 15)),
      ]),
    ],
  );
}

class _StatCard extends StatelessWidget {
  final String emoji, label, value;
  final Color color;
  const _StatCard({required this.emoji, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(emoji, style: const TextStyle(fontSize: 22)),
      const SizedBox(height: 8),
      Text(value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          overflow: TextOverflow.ellipsis),
      Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
    ]),
  );
}

class _CategoryItem extends StatelessWidget {
  final String emoji, name, amount;
  final double percent;
  final Color color;
  const _CategoryItem({required this.emoji, required this.name, required this.amount, required this.percent, required this.color});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(children: [
      Container(
        width: 42, height: 42,
        decoration: BoxDecoration(color: color.withAlpha(30), borderRadius: BorderRadius.circular(12)),
        child: Center(child: Text(emoji, style: const TextStyle(fontSize: 20))),
      ),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: percent, minHeight: 5,
            backgroundColor: AppColors.surfaceLight,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ])),
      const SizedBox(width: 12),
      Text(amount, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
    ]),
  );
}

class _TxItem extends StatelessWidget {
  final TransactionModel tx;
  const _TxItem({required this.tx});

  @override
  Widget build(BuildContext context) {
    final color = tx.isIncome ? AppColors.income : AppColors.primary;
    final emoji = _emojiForCategory(tx.categoryName ?? '');
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(children: [
        Container(
          width: 42, height: 42,
          decoration: BoxDecoration(
            color: color.withAlpha(25),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(child: Text(emoji, style: const TextStyle(fontSize: 20))),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tx.description,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              overflow: TextOverflow.ellipsis),
          Text(tx.categoryName ?? 'Sin categoría',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(
            '${tx.isIncome ? '+' : '-'}\$${tx.amount.toStringAsFixed(0)}',
            style: TextStyle(
              color: tx.isIncome ? AppColors.income : AppColors.textPrimary,
              fontWeight: FontWeight.bold, fontSize: 13,
            ),
          ),
          Text(tx.formattedDate,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
        ]),
      ]),
    );
  }

  String _emojiForCategory(String name) {
    final n = name.toLowerCase();
    if (n.contains('aliment') || n.contains('comida')) return '🍔';
    if (n.contains('transport')) return '🚌';
    if (n.contains('entrete')) return '🎬';
    if (n.contains('salud')) return '💊';
    if (n.contains('hogar')) return '🏠';
    if (n.contains('ingreso') || n.contains('salario')) return '💼';
    return '💰';
  }
}
