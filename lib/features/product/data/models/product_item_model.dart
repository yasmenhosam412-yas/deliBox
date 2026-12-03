import 'package:delibox/features/product/data/models/product_option_group_model.dart';

class ProductItemModel {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final double basePrice;
  final double? discountPrice;

  /// False when the API sent `base_price: null` (or omitted it).
  final bool listedPriceProvided;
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

  /// True when the product must be opened so the buyer can pick options.
  /// Null on older saved favorites that did not record this.
  final bool? needsOptions;

  ProductItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.basePrice,
    this.discountPrice,
    this.listedPriceProvided = true,
    required this.isAvailable,
    required this.isActive,
    this.isBestSeller = false,
    required this.options,
    this.quantity = '',
    this.serviceId,
    this.storeId,
    this.categoryId,
    this.categoryName,
    this.needsOptions,
  });

  double get price => basePrice;

  static const String choicePriceLabel = 'يعتمد علي اختيارك';

  int get selectableOptionCount {
    var count = 0;
    for (final group in options) {
      final available =
          group.values.where((value) => value.isAvailable).length;
      count += available > 0 ? available : 1;
    }
    return count;
  }

  bool get priceDependsOnChoice =>
      !listedPriceProvided || selectableOptionCount > 1;

  /// First available values in each required group.
  Map<String, List<String>> get defaultRequiredSelection {
    final selected = <String, List<String>>{};
    for (final group in options) {
      if (group.effectiveMin <= 0) continue;
      final ids = <String>[];
      for (final value in group.values) {
        if (!value.isAvailable) continue;
        ids.add(value.id);
        if (ids.length >= group.effectiveMin) break;
      }
      if (ids.isNotEmpty) selected[group.id] = ids;
    }
    return selected;
  }

  /// Required group that carries the product price: the one whose values
  /// cost the most. Other required groups are extras on top of that price.
  String? get priceOptionGroupId {
    String? groupId;
    var highest = 0.0;
    for (final group in options) {
      if (group.effectiveMin <= 0) continue;
      var maxPrice = 0.0;
      for (final value in group.values) {
        if (!value.isAvailable || value.price <= maxPrice) continue;
        maxPrice = value.price;
      }
      if (maxPrice > highest) {
        highest = maxPrice;
        groupId = group.id;
      }
    }
    return groupId;
  }

  /// The price-group selection replaces the listed price. A second required
  /// choice, such as a roast that costs 10, is added. Optional choices add too.
  double unitPriceFor(Map<String, List<String>> selectedByGroup) {
    double? productPrice;
    var extras = 0.0;
    final priceGroupId = priceOptionGroupId;

    for (final group in options) {
      final ids = selectedByGroup[group.id] ?? const <String>[];
      if (ids.isEmpty) continue;
      final isPriceGroup = group.id == priceGroupId;
      for (final value in group.values) {
        if (!ids.contains(value.id)) continue;
        if (isPriceGroup) {
          if (productPrice == null || value.price > productPrice) {
            productPrice = value.price;
          }
        } else {
          extras += value.price;
        }
      }
    }

    final listed = (discountPrice != null && discountPrice! > 0)
        ? discountPrice!
        : (listedPriceProvided ? basePrice : 0);
    return (productPrice ?? listed) + extras;
  }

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
      listedPriceProvided: listedPriceProvided,
      isAvailable: isAvailable,
      isActive: isActive,
      isBestSeller: isBestSeller,
      quantity: quantity,
      options: const [],
      serviceId: serviceId ?? this.serviceId,
      storeId: storeId ?? this.storeId,
      categoryId: categoryId,
      categoryName: categoryName,
      needsOptions: options.isNotEmpty
          ? true
          : (needsOptions == true ? true : null),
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
      'base_price': listedPriceProvided ? basePrice : null,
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
      if (needsOptions != null) 'needs_options': needsOptions,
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

    final rawBase = data['base_price'];
    final listedPriceProvided = rawBase != null &&
        rawBase.toString().trim().isNotEmpty &&
        rawBase.toString().trim().toLowerCase() != 'null';
    final basePriceVal = listedPriceProvided
        ? (double.tryParse(rawBase.toString()) ?? 0.0)
        : 0.0;

    final category = data['category'];
    final categoryMap = category is Map
        ? Map<String, dynamic>.from(category)
        : null;

    final rawOptions = data['options'];
    final parsedOptions = rawOptions is List
        ? (rawOptions
            .whereType<Map>()
            .map((group) => ProductOptionGroup.fromJson(
                  Map<String, dynamic>.from(group),
                ))
            .toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)))
        : <ProductOptionGroup>[];

    final bool? needsOptions;
    if (data.containsKey('needs_options')) {
      needsOptions = data['needs_options'] == true;
    } else if (parsedOptions.isNotEmpty) {
      needsOptions = true;
    } else if (rawOptions is List) {
      needsOptions = false;
    } else {
      needsOptions = null;
    }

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
      listedPriceProvided: listedPriceProvided,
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
      needsOptions: needsOptions,
      options: parsedOptions,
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