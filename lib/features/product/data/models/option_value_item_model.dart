class OptionValueItem {
  final String id;
  final String name;
  final double priceModifier;
  final bool isAvailable;
  final int sortOrder;

  OptionValueItem({
    required this.id,
    required this.name,
    required this.priceModifier,
    required this.isAvailable,
    required this.sortOrder,
  });

  double get price => priceModifier;

  factory OptionValueItem.fromJson(Map<String, dynamic> json) {
    return OptionValueItem(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      priceModifier: double.tryParse(json['price_modifier']?.toString() ?? '0') ?? 0.0,
      isAvailable: json['is_available'] ?? true,
      sortOrder: int.tryParse(json['sort_order']?.toString() ?? '0') ?? 0,
    );
  }
}