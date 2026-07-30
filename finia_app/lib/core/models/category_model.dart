class CategoryModel {
  final String id;
  final String name;
  final String slug;
  final String icon;
  final String color;
  final String type;
  final bool isSystem;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.icon,
    required this.color,
    required this.type,
    required this.isSystem,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> j) => CategoryModel(
        id: j['id']?.toString() ?? '',
        name: j['name']?.toString() ?? '',
        slug: j['slug']?.toString() ?? '',
        icon: j['icon']?.toString() ?? '💰',
        color: j['color']?.toString() ?? '#6366F1',
        type: j['type']?.toString() ?? 'expense',
        isSystem: j['isSystem'] as bool? ?? true,
      );
}
