import 'option_value_item_model.dart';

class ProductOptionGroup {
  final String id;
  final String title;
  final String type;
  final bool isRequired;
  final int minSelect;
  final int maxSelect;
  final List<OptionValueItem> values;

  ProductOptionGroup({
    required this.id,
    required this.title,
    required this.type,
    required this.isRequired,
    required this.minSelect,
    required this.maxSelect,
    required this.values,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type,
      'is_required': isRequired,
      'min_select': minSelect,
      'max_select': maxSelect,
      'values': values.map((v) => v.toJson()).toList(),
    };
  }

  factory ProductOptionGroup.fromJson(Map<String, dynamic> json) {
    return ProductOptionGroup(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      type: json['type'] ?? '',
      isRequired: json['is_required'] ?? false,
      minSelect: int.tryParse(json['min_select']?.toString() ?? '0') ?? 0,
      maxSelect: int.tryParse(json['max_select']?.toString() ?? '0') ?? 0,
      values: json['values'] != null
          ? (json['values'] as List)
          .map((val) => OptionValueItem.fromJson(val))
          .toList()
          : [],
    );
  }
}