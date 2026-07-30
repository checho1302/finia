class AccountModel {
  final String id;
  final String name;
  final String type;
  final double balance;
  final String currency;
  final String color;
  final String icon;
  final bool includeInTotal;

  const AccountModel({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    required this.currency,
    required this.color,
    required this.icon,
    required this.includeInTotal,
  });

  factory AccountModel.fromJson(Map<String, dynamic> j) => AccountModel(
        id: j['id']?.toString() ?? '',
        name: j['name']?.toString() ?? '',
        type: j['type']?.toString() ?? 'checking',
        balance: (j['balance'] as num?)?.toDouble() ?? 0.0,
        currency: j['currency']?.toString() ?? 'COP',
        color: j['color']?.toString() ?? '#6366F1',
        icon: j['icon']?.toString() ?? 'account_balance',
        includeInTotal: j['includeInTotal'] as bool? ?? true,
      );

  String get typeLabel {
    switch (type) {
      case 'checking': return 'Cuenta corriente';
      case 'savings': return 'Ahorros';
      case 'credit': return 'Crédito';
      case 'cash': return 'Efectivo';
      case 'investment': return 'Inversión';
      default: return type;
    }
  }

  String get typeEmoji {
    switch (type) {
      case 'checking': return '🏦';
      case 'savings': return '🐷';
      case 'credit': return '💳';
      case 'cash': return '💵';
      case 'investment': return '📈';
      default: return '💰';
    }
  }
}
