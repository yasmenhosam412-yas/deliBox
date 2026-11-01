class StoreResponseModel {
  final bool success;
  final String message;
  final StoreDetailsModel data;

  StoreResponseModel({
    required this.success,
    required this.message,
    required this.data,
  });

  factory StoreResponseModel.fromJson(Map<String, dynamic> json) {
    return StoreResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: StoreDetailsModel.fromJson(json['data'] ?? {}),
    );
  }
}

class StoreDetailsModel {
  final int id;
  final String name;
  final String? imageUrl;
  final List<StoreCategoryModel> categories;

  StoreDetailsModel({
    required this.id,
    required this.name,
    this.imageUrl,
    required this.categories,
  });

  factory StoreDetailsModel.fromJson(Map<String, dynamic> json) {
    var categoriesList = json['categories'] as List? ?? [];
    List<StoreCategoryModel> parsedCategories = categoriesList
        .map((categoryJson) => StoreCategoryModel.fromJson(categoryJson))
        .toList();

    return StoreDetailsModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      imageUrl: json['image_url'],
      categories: parsedCategories,
    );
  }
}

class StoreCategoryModel {
  final int id;
  final String name;

  StoreCategoryModel({
    required this.id,
    required this.name,
  });

  factory StoreCategoryModel.fromJson(Map<String, dynamic> json) {
    return StoreCategoryModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
    );
  }
}