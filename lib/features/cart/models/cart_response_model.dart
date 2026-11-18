// cart_response_model.dart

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

  CartResponseModel copyWith({CartDataModel? data}) {
    return CartResponseModel(
      success: this.success,
      message: this.message,
      data: data ?? this.data,
    );
  }

  factory CartResponseModel.fromJson(Map<String, dynamic> json) {
    return CartResponseModel(
      success: json['success'] ?? false,
      message: json['message']?.toString() ?? '',
      data: json['data'] is Map<String, dynamic>
          ? CartDataModel.fromJson(json['data'])
          : null,
    );
  }
}

class CartDataModel {
  final int id;
  final CartStoreModel? store;
  final int itemCount;
  final List<CartItemModel> items;

  CartDataModel(
      {required this.id, this.store, required this.itemCount, required this.items});

  CartDataModel copyWithItems(List<CartItemModel> newItems) {
    return CartDataModel(
      id: this.id,
      store: this.store,
      itemCount: newItems.length,
      items: newItems,
    );
  }

  factory CartDataModel.fromJson(Map<String, dynamic> json) {
    final list = json['items'] as List? ?? [];
    final parsedItems = list.map((e) => CartItemModel.fromJson(e)).toList();
    return CartDataModel(
      id: _toInt(json['id']),
      store: json['store'] != null
          ? CartStoreModel.fromJson(json['store'])
          : null,
      itemCount: _toInt(json['item_count'], parsedItems.length),
      items: parsedItems,
    );
  }
}

class CartItemModel {
  final int id;
  final CartProductModel product;
  final int quantity;
  final String? notes;
  final List<dynamic> optionsJson;

  CartItemModel({
    required this.id,
    required this.product,
    required this.quantity,
    this.notes,
    required this.optionsJson,
  });

  // حساب إجمالي السطر يدوياً
  double get lineTotal => product.unitPriceValue * quantity;

  CartItemModel copyWith({int? quantity}) {
    return CartItemModel(
      id: this.id,
      product: this.product,
      quantity: quantity ?? this.quantity,
      notes: this.notes,
      optionsJson: this.optionsJson,
    );
  }

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: _toInt(json['id']),
      product: CartProductModel.fromJson(json['product'] ?? {}),
      quantity: _toInt(json['quantity'], 1),
      notes: json['notes']?.toString(),
      optionsJson: json['options_json'] is List ? json['options_json'] : [],
    );
  }
}

class CartProductModel {
  final int id;
  final String name;
  final String? imageUrl;
  final String unitPrice;

  CartProductModel(
      {required this.id, required this.name, this.imageUrl, required this.unitPrice});

  factory CartProductModel.fromJson(Map<String, dynamic> json) {
    return CartProductModel(
      id: _toInt(json['id']),
      name: json['name']?.toString() ?? '',
      imageUrl: json['image_url']?.toString(),
      unitPrice: json['unit_price']?.toString() ?? '0.0',
    );
  }

  double get unitPriceValue => double.tryParse(unitPrice) ?? 0.0;
}

class CartStoreModel {
  final int id;
  final String name;

  CartStoreModel({required this.id, required this.name});

  factory CartStoreModel.fromJson(Map<String, dynamic> json) =>
      CartStoreModel(
          id: _toInt(json['id']), name: json['name']?.toString() ?? '');
}