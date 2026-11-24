class OptionValueItem {
  final String id;
  final String name;
  final double price;
  final bool isAvailable;

  OptionValueItem({
    required this.id,
    required this.name,
    required this.price,
    required this.isAvailable,
  });

  factory OptionValueItem.fromJson(Map<String, dynamic> json) {
    return OptionValueItem(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
      isAvailable: json['is_available'] ?? true,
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