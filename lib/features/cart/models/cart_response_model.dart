class CartResponseModel {
  final bool success;
  final String message;
  final CartDataModel? data;

  CartResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  factory CartResponseModel.fromJson(Map<String, dynamic> json) {
    return CartResponseModel(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? CartDataModel.fromJson(json['data']) : null,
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

  factory CartDataModel.fromJson(Map<String, dynamic> json) {
    var itemsList = json['items'] as List? ?? [];
    List<CartItemModel> parsedItems = itemsList
        .map((item) => CartItemModel.fromJson(item))
        .toList();

    return CartDataModel(
      id: json['id'] ?? 0,
      store: json['store'] != null ? CartStoreModel.fromJson(json['store']) : null,
      itemCount: json['item_count'] ?? 0,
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
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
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

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: json['id'] ?? 0,
      product: json['product'] != null ? CartProductModel.fromJson(json['product']) : null,
      quantity: json['quantity'] ?? 1,
      notes: json['notes'] ?? '',
      optionsJson: json['options_json'] ?? [],
    );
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
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      imageUrl: json['image_url'],
      unitPrice: json['unit_price']?.toString() ?? '0.00',
    );
  }
}