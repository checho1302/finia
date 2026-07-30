class GoalModel {
  final String id;
  final String name;
  final String? description;
  final double targetAmount;
  final double currentAmount;
  final DateTime? targetDate;
  final String icon;
  final String color;
  final String status;

  const GoalModel({
    required this.id,
    required this.name,
    this.description,
    required this.targetAmount,
    required this.currentAmount,
    this.targetDate,
    required this.icon,
    required this.color,
    required this.status,
  });

  double get progress => targetAmount > 0
      ? (currentAmount / targetAmount).clamp(0.0, 1.0)
      : 0.0;
  double get percentComplete => progress * 100;
  double get remaining => (targetAmount - currentAmount).clamp(0, targetAmount);
  bool get isCompleted => status == 'completed' || currentAmount >= targetAmount;

  String? get daysLeft {
    if (targetDate == null) return null;
    final diff = targetDate!.difference(DateTime.now()).inDays;
    if (diff < 0) return 'Vencida';
    if (diff == 0) return 'Hoy';
    if (diff == 1) return '1 día';
    return '$diff días';
  }

  factory GoalModel.fromJson(Map<String, dynamic> j) => GoalModel(
        id: j['id']?.toString() ?? '',
        name: j['name']?.toString() ?? '',
        description: j['description']?.toString(),
        targetAmount: (j['targetAmount'] as num?)?.toDouble() ?? 0.0,
        currentAmount: (j['currentAmount'] as num?)?.toDouble() ?? 0.0,
        targetDate: j['targetDate'] != null
            ? DateTime.parse(j['targetDate'].toString())
            : null,
        icon: j['icon']?.toString() ?? '🎯',
        color: j['color']?.toString() ?? '#6366F1',
        status: j['status']?.toString() ?? 'active',
      );
}
