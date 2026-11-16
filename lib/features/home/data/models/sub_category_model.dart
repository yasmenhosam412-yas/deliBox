import 'package:flutter/foundation.dart';

class StoreItemModel {
  final int id;
  final String name;
  final String imagePath;
  final double rating;
  final String deliveryTime;
  final double deliveryPrice;
  final bool hasOffers;
  final String? tag;

  StoreItemModel({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.rating,
    required this.deliveryTime,
    required this.deliveryPrice,
    required this.hasOffers,
    this.tag,
  });

  factory StoreItemModel.fromJson(Map<String, dynamic> json) {
    if (kDebugMode) {
      print('StoreItem Raw JSON: $json');
    }

    final rawId = json['id'] ?? json['store_id'] ?? json['storeId'] ?? json['store_code'];
    final id = rawId is int ? rawId : int.tryParse(rawId?.toString() ?? '') ?? 0;

    return StoreItemModel(
      id: id,
      name: json['name']?.toString() ?? '',
      imagePath: json['image_url'] ?? json['logo_url'] ?? json['image'] ?? '',
      rating: double.tryParse(json['rating']?.toString() ?? '0.0') ?? 0.0,
      deliveryTime: json['delivery_time']?.toString() ?? '20-30 mins',
      deliveryPrice: double.tryParse(json['delivery_price']?.toString() ?? '0.0') ?? 0.0,
      hasOffers: json['has_offers'] ?? false,
      tag: json['tag'],
    );
  }
}

class SubCategoryModel {
  final String catName;
  final List<String> innerCategoryTitles;
  final List<StoreItemModel> storesList;

  SubCategoryModel({
    required this.catName,
    required this.innerCategoryTitles,
    required this.storesList,
  });

  factory SubCategoryModel.fromJson(Map<String, dynamic> json) {
    var innerCategoriesFromJson = json['inner_categories'] as List? ?? [];
    List<String> innerCategoryTitlesList = innerCategoriesFromJson.map((i) => i.toString()).toList();

    var storesFromJson = json['stores'] as List? ?? [];
    List<StoreItemModel> storesListParsed = storesFromJson.map((i) => StoreItemModel.fromJson(i)).toList();

    return SubCategoryModel(
      catName: json['cat_name'] ?? '',
      innerCategoryTitles: innerCategoryTitlesList,
      storesList: storesListParsed,
    );
  }
}