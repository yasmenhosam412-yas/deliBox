// cart_response_model.dart

int _toInt(dynamic value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

/// يحوّل قيمة السعر القادمة من السيرفر إلى double.
/// يدعم الأرقام العربية والفواصل ("١٢٫٥٠" / "1,200.50" / "25 ج.م").
double _toMoney(dynamic value) {
  if (value is num) return value.toDouble();

  var text = value?.toString() ?? '';
  const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
  for (var i = 0; i < arabicDigits.length; i++) {
    text = text.replaceAll(arabicDigits[i], '$i');
  }
  text = text.replaceAll('٫', '.').replaceAll('٬', '').replaceAll(',', '');

  final match = RegExp(r'-?\d+(\.\d+)?').firstMatch(text);
  return double.tryParse(match?.group(0) ?? '') ?? 0.0;
}

/// أول مبلغ موجود في [json] من بين [keys]، أو null إذا لم يُرسله السيرفر.
double? _firstMoney(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value != null && value.toString().trim().isNotEmpty) {
      return _toMoney(value);
    }
  }
  return null;
}

const _deliveryFeeKeys = [
  'delivery_fee',
  'delivery_price',
  'delivery_cost',
  'delivery_fees',
  'shipping_fee',
];

/// تقريب المبالغ لرقمين عشريين لتجنب أخطاء الفاصلة العائمة (0.1 + 0.2).
double roundMoney(double value) => (value * 100).roundToDouble() / 100;

class CartResponseModel {
  final bool success;
  final String message;
  final CartDataModel? data;

  CartResponseModel({required this.success, required this.message, this.data});

  CartResponseModel copyWith({CartDataModel? data}) {
    return CartResponseModel(
      success: success,
      message: message,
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

  /// رسوم التوصيل القادمة من السيرفر (null إذا لم تُرسل).
  final double? deliveryFee;

  CartDataModel({
    required this.id,
    this.store,
    required this.itemCount,
    required this.items,
    this.deliveryFee,
  });

  CartDataModel copyWithItems(List<CartItemModel> newItems) {
    return CartDataModel(
      id: id,
      store: store,
      itemCount: newItems.length,
      items: newItems,
      deliveryFee: deliveryFee,
    );
  }

  factory CartDataModel.fromJson(Map<String, dynamic> json) {
    final list = json['items'] as List? ?? [];
    final parsedItems = list.map((e) => CartItemModel.fromJson(e)).toList();
    final store = json['store'] is Map<String, dynamic>
        ? CartStoreModel.fromJson(json['store'])
        : null;
    return CartDataModel(
      id: _toInt(json['id']),
      store: store,
      itemCount: _toInt(json['item_count'], parsedItems.length),
      items: parsedItems,
      // الرسوم على مستوى السلة أولاً، وإلا من بيانات المتجر.
      deliveryFee: _firstMoney(json, _deliveryFeeKeys) ?? store?.deliveryFee,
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
  double get lineTotal => roundMoney(product.unitPriceValue * quantity);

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
      unitPrice: json['unit_price']?.toString() ?? '0.0',
    );
  }

  double get unitPriceValue => _toMoney(unitPrice);
}

class CartStoreModel {
  final int id;
  final String name;

  final double? deliveryFee;

  CartStoreModel({required this.id, required this.name, this.deliveryFee});

  factory CartStoreModel.fromJson(Map<String, dynamic> json) => CartStoreModel(
    id: _toInt(json['id']),
    name: json['name']?.toString() ?? '',
    deliveryFee: _firstMoney(json, _deliveryFeeKeys),
  );
}
