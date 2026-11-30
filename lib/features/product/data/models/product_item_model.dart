import 'package:delibox/features/product/data/models/product_option_group_model.dart';

class ProductItemModel {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final double basePrice;
  final double? discountPrice;
  final bool isAvailable;
  final bool isActive;
  final bool isBestSeller;
  bool isFavorite = false;
  final String quantity;
  final List<ProductOptionGroup> options;

  /// Optional context saved with favorites for cart / details navigation.
  final String? serviceId;
  final String? storeId;

  final int? categoryId;
  final String? categoryName;

  ProductItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.basePrice,
    this.discountPrice,
    required this.isAvailable,
    required this.isActive,
    this.isBestSeller = false,
    required this.options,
    this.quantity = '',
    this.serviceId,
    this.storeId,
    this.categoryId,
    this.categoryName,
  });

  double get price => basePrice;

  /// Price of the options selected by default: the first available values
  /// in each required group.
  double get defaultOptionsPrice {
    var total = 0.0;
    for (final group in options) {
      final needed = group.effectiveMin;
      if (needed <= 0) continue;
      var picked = 0;
      for (final value in group.values) {
        if (!value.isAvailable) continue;
        total += value.price;
        picked++;
        if (picked >= needed) break;
      }
    }
    return total;
  }

  /// Cheapest available option price, used when `base_price` is null.
  double get lowestOptionPrice {
    var lowest = 0.0;
    for (final group in options) {
      for (final value in group.values) {
        if (!value.isAvailable || value.price <= 0) continue;
        if (lowest == 0 || value.price < lowest) lowest = value.price;
      }
    }
    return lowest;
  }

  /// Snapshot used when persisting favorites locally.
  ProductItemModel copyForFavorite({
    String? serviceId,
    String? storeId,
  }) {
    return ProductItemModel(
      id: id,
      name: name,
      description: description,
      imageUrl: imageUrl,
      basePrice: basePrice,
      discountPrice: discountPrice,
      isAvailable: isAvailable,
      isActive: isActive,
      isBestSeller: isBestSeller,
      quantity: quantity,
      options: const [],
      serviceId: serviceId ?? this.serviceId,
      storeId: storeId ?? this.storeId,
      categoryId: categoryId,
      categoryName: categoryName,
    )..isFavorite = true;
  }

  /// Compact JSON for local favorites storage.
  Map<String, dynamic> toFavoriteJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'image_url': imageUrl,
      'image': imageUrl,
      'base_price': basePrice,
      'discount_price': discountPrice,
      'is_available': isAvailable,
      'is_active': isActive,
      'is_best_seller': isBestSeller,
      'quantity': quantity,
      'is_favorite': true,
      if (serviceId != null) 'service_id': serviceId,
      if (storeId != null) 'store_id': storeId,
      if (categoryId != null) 'category_id': categoryId,
      if (categoryName != null) 'category_name': categoryName,
    };
  }

  static String _readImageUrl(Map<String, dynamic> data) {
    final raw = data['image_url'] ??
        data['image'] ??
        data['thumbnail'] ??
        data['thumbnail_url'] ??
        data['logo_url'] ??
        data['photo'] ??
        '';
    return raw.toString().trim();
  }

  factory ProductItemModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> data =
        json.containsKey('data') && json['data'] is Map<String, dynamic>
            ? json['data']
            : json;

    final basePriceVal =
        double.tryParse(data['base_price']?.toString() ?? '0') ?? 0.0;

    final category = data['category'];
    final categoryMap = category is Map
        ? Map<String, dynamic>.from(category)
        : null;

    final categoryIdRaw =
        data['category_id'] ?? categoryMap?['id'] ?? data['categoryId'];
    final categoryNameRaw = data['category_name'] ??
        categoryMap?['name'] ??
        (category is String ? category : null) ??
        data['categoryName'];

    return ProductItemModel(
      id: data['id']?.toString() ?? '',
      name: data['name']?.toString() ?? '',
      description: data['description']?.toString() ?? '',
      imageUrl: _readImageUrl(data),
      basePrice: basePriceVal,
      discountPrice: data['discount_price'] != null
          ? double.tryParse(data['discount_price'].toString())
          : null,
      isAvailable: data['is_available'] ?? true,
      isActive: data['is_active'] ?? true,
      isBestSeller:
          data['is_is_best_seller'] ?? data['is_best_seller'] ?? false,
      quantity: data['quantity']?.toString() ?? '',
      serviceId: data['service_id']?.toString(),
      storeId: data['store_id']?.toString(),
      categoryId: categoryIdRaw is int
          ? categoryIdRaw
          : int.tryParse(categoryIdRaw?.toString() ?? ''),
      categoryName: categoryNameRaw?.toString(),
      options: data['options'] is List
          ? ((data['options'] as List)
              .whereType<Map>()
              .map((group) => ProductOptionGroup.fromJson(
                    Map<String, dynamic>.from(group),
                  ))
              .toList()
            ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)))
          : [],
    );
  }

  bool belongsToCategory({int? categoryId, String? categoryName}) {
    if (categoryId != null && this.categoryId != null) {
      return this.categoryId == categoryId;
    }
    if (categoryName != null &&
        categoryName.isNotEmpty &&
        this.categoryName != null) {
      return this.categoryName!.trim().toLowerCase() ==
          categoryName.trim().toLowerCase();
    }
    return false;
  }
}