// cart_response_model.dart

import 'dart:convert';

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

class CartOptionLine {
  final String label;
  final double price;

  const CartOptionLine({required this.label, required this.price});
}

class CartItemModel {
  final int id;
  final CartProductModel product;
  final int quantity;
  final String? notes;
  final List<dynamic> optionsJson;
  final List<CartOptionLine> optionLines;
  final double unitPriceValue;

  CartItemModel({
    required this.id,
    required this.product,
    required this.quantity,
    this.notes,
    required this.optionsJson,
    this.optionLines = const [],
    double? unitPriceValue,
  }) : unitPriceValue = unitPriceValue ?? product.unitPriceValue;

  List<String> get optionLabels =>
      optionLines.map((line) => line.label).where((label) => label.isNotEmpty).toList();

  // حساب إجمالي السطر يدوياً
  double get lineTotal => roundMoney(unitPriceValue * quantity);

  CartItemModel copyWith({int? quantity}) {
    return CartItemModel(
      id: id,
      product: product,
      quantity: quantity ?? this.quantity,
      notes: notes,
      optionsJson: optionsJson,
      optionLines: optionLines,
      unitPriceValue: unitPriceValue,
    );
  }

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    final productRaw = json['product'];
    final product = CartProductModel.fromJson(
      productRaw is Map ? Map<String, dynamic>.from(productRaw) : const {},
    );
    final options = _readOptionList(
      json['options_json'] ?? json['options'] ?? json['selected_options'],
    );
    final optionLines = _optionLines(options);
    return CartItemModel(
      id: _toInt(json['id']),
      product: product,
      quantity: _toInt(json['quantity'], 1),
      notes: json['notes']?.toString(),
      optionsJson: options,
      optionLines: optionLines,
      unitPriceValue: _lineUnitPrice(json, product, optionLines),
    );
  }
}

List<dynamic> _readOptionList(dynamic raw) {
  if (raw is List) return raw;
  if (raw is String && raw.trim().isNotEmpty) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) return decoded;
      if (decoded is Map) return [decoded];
    } catch (_) {}
  }
  if (raw is Map) return [raw];
  return const [];
}

List<CartOptionLine> _optionLines(List<dynamic> options) {
  final lines = <CartOptionLine>[];
  for (final entry in options) {
    if (entry is! Map) {
      final label = entry.toString().trim();
      if (label.isNotEmpty) {
        lines.add(CartOptionLine(label: label, price: 0));
      }
      continue;
    }
    final map = Map<String, dynamic>.from(entry);
    final groupName =
        (map['name'] ?? map['title'] ?? map['option_name'] ?? '').toString().trim();
    final detailed = map['selected'] ?? map['selected_values'];
    final values = detailed ?? map['values'] ?? map['value'];
    if (values is List && values.isNotEmpty) {
      var pricedValue = false;
      for (final value in values) {
        if (value is Map) {
          final item = Map<String, dynamic>.from(value);
          final name = (item['name'] ?? item['value_name'] ?? item['label'] ?? '')
              .toString()
              .trim();
          final price = _toMoney(
            item['price_modifier'] ?? item['price'] ?? item['unit_price'],
          );
          if (price > 0) pricedValue = true;
          final label = [groupName, name].where((part) => part.isNotEmpty).join(': ');
          if (label.isNotEmpty) {
            lines.add(CartOptionLine(label: label, price: price));
          }
        } else {
          final name = value.toString().trim();
          final label = [groupName, name].where((part) => part.isNotEmpty).join(': ');
          if (label.isNotEmpty) {
            lines.add(CartOptionLine(label: label, price: 0));
          }
        }
      }
      if (!pricedValue) {
        final groupPrice = _toMoney(map['price_modifier'] ?? map['price']);
        if (groupPrice > 0 && lines.isNotEmpty) {
          final last = lines.removeLast();
          lines.add(CartOptionLine(label: last.label, price: groupPrice));
        }
      }
      continue;
    }

    final name = (map['value_name'] ?? map['option_value_name'] ?? map['value'] ?? '')
        .toString()
        .trim();
    final label = [groupName, name].where((part) => part.isNotEmpty).join(': ');
    final price = _toMoney(map['price_modifier'] ?? map['price']);
    if (label.isNotEmpty) {
      lines.add(CartOptionLine(label: label, price: price));
    }
  }
  return lines;
}

double _lineUnitPrice(
  Map<String, dynamic> json,
  CartProductModel product,
  List<CartOptionLine> options,
) {
  final direct = _firstMoney(json, const [
    'unit_price',
    'price',
    'item_price',
    'final_price',
  ]);
  final optionSum = options.fold<double>(0, (sum, line) => sum + line.price);
  if (direct != null && direct > 0) return direct;
  if (product.unitPriceValue > 0 && optionSum > 0) {
    return product.unitPriceValue + optionSum;
  }
  if (product.unitPriceValue > 0) return product.unitPriceValue;
  if (optionSum > 0) return optionSum;

  final total = _firstMoney(json, const ['total', 'total_price', 'line_total']);
  final quantity = _toInt(json['quantity'], 1);
  if (total != null && total > 0 && quantity > 0) return total / quantity;
  return 0;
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
      unitPrice: (_firstMoney(json, const [
                'unit_price',
                'price',
                'base_price',
                'final_price',
              ]) ??
              0)
          .toString(),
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
