class StoreResponseModel {
  final int id;
  final String name;
  final String? imageUrl;
  final List<StoreCategoryModel> categories;

  StoreResponseModel({
    required this.id,
    required this.name,
    this.imageUrl,
    required this.categories,
  });

  factory StoreResponseModel.fromJson(Map<String, dynamic> json) {
    // إذا كان الـ JSON مغلفاً بمفتاح 'data'، نأخذ ما بداخله، وإلا فنستخدم الـ json مباشرة
    final data = (json.containsKey('data') && json['data'] is Map)
        ? json['data']
        : json;

    final cats = (data['categories'] as List<dynamic>? ?? []);
    return StoreResponseModel(
      id: data['id'] as int,
      name: data['name'] as String? ?? '',
      imageUrl: data['image_url'] as String?,
      categories: cats
          .map((c) => StoreCategoryModel.fromJson(c as Map<String, dynamic>))
          .toList(),
    );
  }
}

class StoreCategoryModel {
  final int id;
  final String name;
  final String? iconUrl;
  final int sortOrder;

  StoreCategoryModel({
    required this.id,
    required this.name,
    this.iconUrl,
    required this.sortOrder,
  });

  factory StoreCategoryModel.fromJson(Map<String, dynamic> json) {
    return StoreCategoryModel(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      iconUrl: json['image_url'] ?? json['icon_url'] as String?,
      sortOrder: json['sort_order'] as int? ?? 0,
    );
  }
}