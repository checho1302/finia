import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/models/category_model.dart';
import '../../domain/transactions_provider.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  ConsumerState<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  String _type = 'expense';
  String _amount = '0';
  final _descCtrl = TextEditingController();
  String? _selectedCategoryId;
  String? _selectedAccountId;
  DateTime _date = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
  }

  void _onKey(String key) {
    setState(() {
      if (key == '⌫') {
        if (_amount.length > 1) {
          _amount = _amount.substring(0, _amount.length - 1);
        } else {
          _amount = '0';
        }
      } else if (key == '.') {
        if (!_amount.contains('.')) _amount += '.';
      } else {
        if (_amount == '0') {
          _amount = key;
        } else {
          if (_amount.contains('.')) {
            final decimals = _amount.split('.')[1];
            if (decimals.length < 2) _amount += key;
          } else {
            if (_amount.length < 12) _amount += key;
          }
        }
      }
    });
  }

  String _formatDisplay(String amount) {
    final v = double.tryParse(amount) ?? 0;
    if (v >= 1000000) return '\$${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '\$${NumberFormat('#,##0', 'es').format(v)}';
    return '\$$amount';
  }

  Future<void> _save(List<CategoryModel> categories) async {
    final v = double.tryParse(_amount) ?? 0;
    if (v <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingresa un monto válido'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    final accounts = ref.read(accountsListProvider).valueOrNull ?? [];
    final accountId = _selectedAccountId ?? (accounts.isNotEmpty ? accounts.first.id : null);

    if (accountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Necesitas al menos una cuenta bancaria'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      await ref.read(transactionsProvider.notifier).create({
        'amount': v,
        'currency': 'COP',
        'type': _type,
        'description': _descCtrl.text.trim().isEmpty
            ? (_type == 'income' ? 'Ingreso' : 'Gasto')
            : _descCtrl.text.trim(),
        'date': _date.toIso8601String().split('T')[0],
        'accountId': accountId,
        if (_selectedCategoryId != null) 'categoryId': _selectedCategoryId,
      });
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isExpense = _type == 'expense';
    final accentColor = isExpense ? AppColors.expense : AppColors.income;
    final categoriesAsync = ref.watch(categoriesProvider);
    final accountsAsync = ref.watch(accountsListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        title: const Text('Nueva transacción'),
        actions: [
          categoriesAsync.when(
            loading: () => const SizedBox(
              width: 60,
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
            error: (_, __) => TextButton(
              onPressed: () => _save([]),
              child: _saving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2))
                  : const Text('Guardar', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            data: (cats) => TextButton(
              onPressed: _saving ? null : () => _save(cats),
              child: _saving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2))
                  : const Text('Guardar', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Tipo
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: ['expense', 'income'].map((t) {
                  final selected = _type == t;
                  final label = t == 'expense' ? 'Gasto' : 'Ingreso';
                  final color = t == 'expense' ? AppColors.expense : AppColors.income;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _type = t;
                        _selectedCategoryId = null;
                      }),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.all(4),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: selected ? color.withAlpha(30) : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          border: selected ? Border.all(color: color.withAlpha(100)) : null,
                        ),
                        child: Center(
                          child: Text(label,
                              style: TextStyle(
                                color: selected ? color : AppColors.textSecondary,
                                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                              )),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // Monto
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Text(
                  _formatDisplay(_amount),
                  style: TextStyle(fontSize: 52, fontWeight: FontWeight.bold, color: accentColor),
                ),
                const SizedBox(height: 4),
                GestureDetector(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _date,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                      builder: (ctx, child) => Theme(
                        data: ThemeData.dark().copyWith(
                          colorScheme: const ColorScheme.dark(primary: AppColors.primary),
                        ),
                        child: child!,
                      ),
                    );
                    if (picked != null) setState(() => _date = picked);
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          color: AppColors.textSecondary, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat('dd MMM yyyy', 'es').format(_date),
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Descripción
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: TextField(
              controller: _descCtrl,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
              decoration: const InputDecoration(
                hintText: 'Descripción (opcional)',
                border: InputBorder.none,
                hintStyle: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          ),

          // Categorías
          categoriesAsync.when(
            loading: () => const SizedBox(height: 60, child: Center(child: CircularProgressIndicator(strokeWidth: 2))),
            error: (_, __) => const SizedBox.shrink(),
            data: (cats) {
              final filtered = cats.where((c) =>
                _type == 'income' ? c.type == 'income' : c.type != 'income'
              ).toList();
              if (filtered.isEmpty) return const SizedBox.shrink();
              return SizedBox(
                height: 72,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: filtered.length,
                  itemBuilder: (ctx, i) {
                    final cat = filtered[i];
                    final selected = _selectedCategoryId == cat.id;
                    final color = _parseColor(cat.color);
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCategoryId = cat.id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected ? color.withAlpha(40) : AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected ? color : Colors.transparent, width: 1.5),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(cat.icon, style: const TextStyle(fontSize: 16)),
                            const SizedBox(width: 6),
                            Text(cat.name,
                                style: TextStyle(
                                  color: selected ? color : AppColors.textSecondary,
                                  fontSize: 13,
                                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                                )),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),

          // Cuenta
          accountsAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
            data: (accounts) {
              if (accounts.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: DropdownButtonFormField<String>(
                  value: _selectedAccountId ?? accounts.first.id,
                  decoration: const InputDecoration(
                    labelText: 'Cuenta',
                    prefixIcon: Icon(Icons.account_balance_outlined, size: 18),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  ),
                  dropdownColor: AppColors.surface,
                  items: accounts
                      .map((a) => DropdownMenuItem(
                            value: a.id,
                            child: Text(a.name),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedAccountId = v),
                ),
              );
            },
          ),

          const Divider(color: AppColors.divider),

          // Teclado numérico
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  ...[
                    ['7', '8', '9'],
                    ['4', '5', '6'],
                    ['1', '2', '3'],
                    ['.', '0', '⌫'],
                  ].map((row) => Expanded(
                    child: Row(
                      children: row.map((key) => Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: GestureDetector(
                            onTap: () => _onKey(key),
                            child: Container(
                              decoration: BoxDecoration(
                                color: key == '⌫' ? AppColors.surfaceLight : AppColors.surface,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Center(
                                child: key == '⌫'
                                    ? const Icon(Icons.backspace_outlined,
                                        color: AppColors.textSecondary, size: 22)
                                    : Text(key,
                                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500)),
                              ),
                            ),
                          ),
                        ),
                      )).toList(),
                    ),
                  )),
                ],
              ),
            ),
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
