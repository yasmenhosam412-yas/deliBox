int _toInt(dynamic value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

class CartResponseModel {
  final bool success;
  final String message;
  final CartDataModel? data;

  CartResponseModel({required this.success, required this.message, this.data});

  CartResponseModel copyWith({CartDataModel? data, bool clearData = false}) {
    return CartResponseModel(
      success: success,
      message: message,
      data: clearData ? null : (data ?? this.data),
    );
  }

  factory CartResponseModel.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    return CartResponseModel(
      success: json['success'] ?? false,
      message: json['message']?.toString() ?? '',
      data: rawData is Map<String, dynamic>
          ? CartDataModel.fromJson(rawData)
          : null,
    );
  }
}

class CartDataModel {
  final int id;
  final CartStoreModel? store;
  final int itemCount;
  final List<CartItemModel> items;

  CartDataModel({
    required this.id,
    this.store,
    required this.itemCount,
    required this.items,
  });

  /// Copy with new items; [itemCount] follows the items unless given.
  CartDataModel copyWithItems(List<CartItemModel> newItems) {
    return CartDataModel(
      id: id,
      store: store,
      itemCount: newItems.length,
      items: newItems,
    );
  }

  factory CartDataModel.fromJson(Map<String, dynamic> json) {
    final itemsList = json['items'] is List ? json['items'] as List : const [];
    final parsedItems = itemsList
        .whereType<Map<String, dynamic>>()
        .map(CartItemModel.fromJson)
        .toList();

    return CartDataModel(
      id: _toInt(json['id']),
      store: json['store'] is Map<String, dynamic>
          ? CartStoreModel.fromJson(json['store'])
          : null,
      itemCount: _toInt(json['item_count'], parsedItems.length),
      items: parsedItems,
    );
  }
}

class CartStoreModel {
  final int id;
  final String name;

  CartStoreModel({required this.id, required this.name});

  factory CartStoreModel.fromJson(Map<String, dynamic> json) {
    return CartStoreModel(
      id: _toInt(json['id']),
      name: json['name']?.toString() ?? '',
    );
  }
}

class CartItemModel {
  final int id;
  final CartProductModel? product;
  final int quantity;
  final String notes;
  final List<dynamic> optionsJson;

  CartItemModel({
    required this.id,
    this.product,
    required this.quantity,
    required this.notes,
    required this.optionsJson,
  });

  CartItemModel copyWith({int? quantity}) {
    return CartItemModel(
      id: id,
      product: product,
      quantity: quantity ?? this.quantity,
      notes: notes,
      optionsJson: optionsJson,
    );
  }

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: _toInt(json['id']),
      product: json['product'] is Map<String, dynamic>
          ? CartProductModel.fromJson(json['product'])
          : null,
      quantity: _toInt(json['quantity'], 1),
      notes: json['notes']?.toString() ?? '',
      optionsJson: json['options_json'] is List
          ? json['options_json'] as List
          : const [],
    );
  }

  double get unitPrice => product?.unitPriceValue ?? 0.0;

  double get lineTotal => unitPrice * quantity;

  /// Option groups as `(name, [value names])`, ready for display.
  List<MapEntry<String, List<String>>> get displayOptions {
    final result = <MapEntry<String, List<String>>>[];
    for (final option in optionsJson) {
      if (option is! Map) continue;
      final values = option['values'];
      final names = values is List
          ? values
                .map(
                  (v) => v is Map ? v['name']?.toString() ?? '' : v.toString(),
                )
                .where((n) => n.isNotEmpty)
                .toList()
          : <String>[];
      result.add(MapEntry(option['name']?.toString() ?? '', names));
    }
    return result;
  }

  /// The options in the format the "add to cart" request expects
  /// (`[{option_id, values: [valueId, ...]}]`).
  ///
  /// When the stored options don't carry ids, the stored list is returned
  /// untouched (or `null` if there are none).
  dynamic get requestOptions {
    if (optionsJson.isEmpty) return null;

    final converted = <Map<String, dynamic>>[];
    for (final option in optionsJson) {
      if (option is! Map) return optionsJson;
      final optionId = option['option_id'] ?? option['id'];
      final values = option['values'];
      if (optionId == null || values is! List) return optionsJson;

      final valueIds = <dynamic>[];
      for (final v in values) {
        if (v is Map) {
          final id = v['option_value_id'] ?? v['value_id'] ?? v['id'];
          if (id == null) return optionsJson;
          valueIds.add(id);
        } else {
          valueIds.add(v);
        }
      }
      converted.add({'option_id': optionId, 'values': valueIds});
    }
    return converted;
  }
}

class CartProductModel {
  final int id;
  final String name;
  final String? imageUrl;
  final String unitPrice;

  CartProductModel({
    required this.id,
    required this.name,
    this.imageUrl,
    required this.unitPrice,
  });

  factory CartProductModel.fromJson(Map<String, dynamic> json) {
    return CartProductModel(
      id: _toInt(json['id']),
      name: json['name']?.toString() ?? '',
      imageUrl: json['image_url']?.toString(),
      unitPrice: json['unit_price']?.toString() ?? '0.00',
    );
  }

  double get unitPriceValue => double.tryParse(unitPrice) ?? 0.0;
}
