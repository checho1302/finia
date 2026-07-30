class TransactionModel {
  final String id;
  final double amount;
  final String type;
  final String description;
  final String? notes;
  final DateTime date;
  final String? categoryId;
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryColor;
  final String? accountId;
  final String? accountName;

  const TransactionModel({
    required this.id,
    required this.amount,
    required this.type,
    required this.description,
    this.notes,
    required this.date,
    this.categoryId,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
    this.accountId,
    this.accountName,
  });

  bool get isIncome => type == 'income';
  bool get isExpense => type == 'expense';

  factory TransactionModel.fromJson(Map<String, dynamic> j) {
    final cat = j['category'] as Map<String, dynamic>?;
    final acc = j['account'] as Map<String, dynamic>?;
    final rawDate = j['transactionDate'] ?? j['date'];
    return TransactionModel(
      id: j['id']?.toString() ?? '',
      amount: (j['amount'] as num?)?.toDouble() ?? 0.0,
      type: j['type']?.toString() ?? 'expense',
      description: j['description']?.toString() ?? '',
      notes: j['notes']?.toString(),
      date: rawDate != null ? DateTime.tryParse(rawDate.toString()) ?? DateTime.now() : DateTime.now(),
      categoryId: cat?['id']?.toString(),
      categoryName: cat?['name']?.toString(),
      categoryIcon: cat?['icon']?.toString(),
      categoryColor: cat?['color']?.toString(),
      accountId: acc?['id']?.toString(),
      accountName: acc?['name']?.toString(),
    );
  }

  String get formattedDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final txDay = DateTime(date.year, date.month, date.day);
    final diff = today.difference(txDay).inDays;
    if (diff == 0) return 'Hoy';
    if (diff == 1) return 'Ayer';
    return '${date.day} ${_monthName(date.month)}';
  }

  String _monthName(int m) {
    const months = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];
    return months[m - 1];
  }
}
