class BudgetModel {
  final String id;
  final double limit;
  final double spent;
  final String month;
  final String? categoryId;
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryColor;
  final bool alertEnabled;
  final int alertThreshold;

  const BudgetModel({
    required this.id,
    required this.limit,
    required this.spent,
    required this.month,
    this.categoryId,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
    required this.alertEnabled,
    required this.alertThreshold,
  });

  double get remaining => (limit - spent).clamp(0, limit);
  double get progress => limit > 0 ? (spent / limit).clamp(0.0, 1.0) : 0.0;
  double get percentUsed => limit > 0 ? (spent / limit * 100).clamp(0, 999) : 0;
  bool get isOver => spent > limit;
  bool get isWarning => !isOver && percentUsed >= alertThreshold;

  factory BudgetModel.fromJson(Map<String, dynamic> j) {
    final cat = j['category'] as Map<String, dynamic>?;
    return BudgetModel(
      id: j['id']?.toString() ?? '',
      limit: (j['limit'] as num?)?.toDouble() ?? 0.0,
      spent: (j['spent'] as num?)?.toDouble() ?? 0.0,
      month: j['month']?.toString() ?? '',
      categoryId: cat?['id']?.toString(),
      categoryName: cat?['name']?.toString(),
      categoryIcon: cat?['icon']?.toString(),
      categoryColor: cat?['color']?.toString(),
      alertEnabled: j['alertEnabled'] as bool? ?? true,
      alertThreshold: (j['alertThreshold'] as num?)?.toInt() ?? 80,
    );
  }
}
