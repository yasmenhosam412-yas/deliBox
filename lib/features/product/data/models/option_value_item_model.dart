class OptionValueItem {
  final String id;
  final String name;
  final double price;
  final bool isAvailable;
  final int sortOrder;

  OptionValueItem({
    required this.id,
    required this.name,
    required this.price,
    required this.isAvailable,
    this.sortOrder = 0,
  });

  factory OptionValueItem.fromJson(Map<String, dynamic> json) {
    final rawPrice = json['price_modifier'] ?? json['price'] ?? '0';
    return OptionValueItem(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      price: double.tryParse(rawPrice.toString()) ?? 0.0,
      isAvailable: _asBool(json['is_available'], fallback: true),
      sortOrder: int.tryParse(json['sort_order']?.toString() ?? '') ?? 0,
    );
  }

  // إرسال البيانات كـ Map للحفظ
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'is_available': isAvailable,
    };
  }
}

bool _asBool(dynamic value, {bool fallback = false}) {
  if (value == null) return fallback;
  if (value is bool) return value;
  if (value is num) return value != 0;
  final text = value.toString().trim().toLowerCase();
  if (text == '1' || text == 'true' || text == 'yes') return true;
  if (text == '0' || text == 'false' || text == 'no') return false;
  return fallback;
}