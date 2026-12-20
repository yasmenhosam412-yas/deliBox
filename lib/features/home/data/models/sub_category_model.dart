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
  final bool isOpen;
  final bool isVerified;
  final String description;
  final String storeType;

  StoreItemModel({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.rating,
    required this.deliveryTime,
    required this.deliveryPrice,
    required this.hasOffers,
    this.tag,
    this.isOpen = true,
    this.isVerified = true,
    this.description = '',
    this.storeType = '',
  });

  factory StoreItemModel.fromJson(Map<String, dynamic> json) {
    if (kDebugMode) {
      print('StoreItem Raw JSON: $json');
    }

    final rawId =
        json['id'] ?? json['store_id'] ?? json['storeId'] ?? json['store_code'];
    final id = rawId is int ? rawId : int.tryParse(rawId?.toString() ?? '') ?? 0;

    final status = (json['status'] ?? json['store_status'] ?? '')
        .toString()
        .toLowerCase();
    final isOpen = json['is_open'] == true ||
        json['is_open'] == 1 ||
        json['open'] == true ||
        status == 'open' ||
        status == 'opened' ||
        // Default to open when the API doesn't send a status.
        (json['is_open'] == null &&
            json['open'] == null &&
            status.isEmpty);

    final isVerified = json['is_verified'] == true ||
        json['is_verified'] == 1 ||
        json['verified'] == true ||
        // Keep the blue check by default so the card matches the design.
        (json['is_verified'] == null && json['verified'] == null);

    final deliveryMinutes = json['delivery_minutes'] ??
        json['estimated_delivery_minutes'] ??
        json['delivery_time_minutes'] ??
        json['avg_prep_time_minutes'];
    String deliveryTime;
    if (deliveryMinutes != null) {
      deliveryTime = 'يصل خلال $deliveryMinutes دقيقة';
    } else {
      final raw = json['delivery_time']?.toString().trim() ?? '';
      deliveryTime = raw.isEmpty ? 'يصل خلال 30 دقيقة' : raw;
      // Normalize English-style times into the Arabic label from the design.
      if (!deliveryTime.contains('يصل')) {
        final digits = RegExp(r'\d+').firstMatch(deliveryTime)?.group(0);
        if (digits != null) {
          deliveryTime = 'يصل خلال $digits دقيقة';
        }
      }
    }

    final ratingRaw =
        json['avg_rating'] ?? json['rating'] ?? json['average_rating'];

    return StoreItemModel(
      id: id,
      name: json['name']?.toString().trim() ?? '',
      imagePath:
          json['image_url'] ?? json['logo_url'] ?? json['image'] ?? '',
      description: json['description']?.toString().trim() ?? '',
      storeType: json['store_type']?.toString().trim() ?? '',
      rating: double.tryParse(ratingRaw?.toString() ?? '0.0') ?? 0.0,
      deliveryTime: deliveryTime,
      deliveryPrice:
          double.tryParse(json['delivery_price']?.toString() ?? '0.0') ?? 0.0,
      hasOffers: json['has_offers'] == true || json['has_offers'] == 1,
      tag: json['tag']?.toString(),
      isOpen: isOpen,
      isVerified: isVerified,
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
    List<String> innerCategoryTitlesList =
        innerCategoriesFromJson.map((i) => i.toString()).toList();

    var storesFromJson = json['stores'] as List? ?? [];
    List<StoreItemModel> storesListParsed = storesFromJson
        .map((i) => StoreItemModel.fromJson(Map<String, dynamic>.from(i)))
        .toList();

    return SubCategoryModel(
      catName: json['cat_name'] ?? '',
      innerCategoryTitles: innerCategoryTitlesList,
      storesList: storesListParsed,
    );
  }
}
