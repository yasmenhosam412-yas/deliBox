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
    final nested = json['category'];
    final nestedMap =
        nested is Map ? Map<String, dynamic>.from(nested) : null;

    // Prefer real category id (not pivot row id) when API nests it.
    final idRaw = json['category_id'] ??
        nestedMap?['id'] ??
        json['id'];
    final sortRaw = json['sort_order'] ?? json['sortOrder'] ?? 0;
    final name = (json['name'] ?? nestedMap?['name'] ?? '').toString();
    final iconUrl = (json['image_url'] ??
            json['icon_url'] ??
            nestedMap?['image_url'] ??
            nestedMap?['icon_url'])
        ?.toString();

    return StoreCategoryModel(
      id: idRaw is num
          ? idRaw.toInt()
          : int.tryParse(idRaw?.toString() ?? '') ?? 0,
      name: name,
      iconUrl: iconUrl,
      sortOrder: sortRaw is num
          ? sortRaw.toInt()
          : int.tryParse(sortRaw.toString()) ?? 0,
    );
  }
}