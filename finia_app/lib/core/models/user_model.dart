class UserModel {
  final String id;
  final String email;
  final String fullName;
  final String avatarUrl;
  final String subscriptionPlan;
  final String defaultCurrency;
  final String locale;

  const UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    required this.avatarUrl,
    required this.subscriptionPlan,
    required this.defaultCurrency,
    required this.locale,
  });

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
        id: j['id']?.toString() ?? '',
        email: j['email']?.toString() ?? '',
        fullName: j['fullName']?.toString() ?? '',
        avatarUrl: j['avatarUrl']?.toString() ?? '',
        subscriptionPlan: j['subscriptionPlan']?.toString() ?? 'free',
        defaultCurrency: j['defaultCurrency']?.toString() ?? 'COP',
        locale: j['locale']?.toString() ?? 'es-CO',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'fullName': fullName,
        'avatarUrl': avatarUrl,
        'subscriptionPlan': subscriptionPlan,
        'defaultCurrency': defaultCurrency,
        'locale': locale,
      };

  String get firstName => fullName.split(' ').first;

  UserModel copyWith({
    String? fullName,
    String? avatarUrl,
    String? defaultCurrency,
    String? locale,
  }) =>
      UserModel(
        id: id,
        email: email,
        fullName: fullName ?? this.fullName,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        subscriptionPlan: subscriptionPlan,
        defaultCurrency: defaultCurrency ?? this.defaultCurrency,
        locale: locale ?? this.locale,
      );
}
