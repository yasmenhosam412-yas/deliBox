import 'option_value_item_model.dart';

class ProductOptionGroup {
  final String id;
  final String title;
  final String type;
  final bool isRequired;
  final int minSelect;
  final int maxSelect;
  final int sortOrder;
  final List<OptionValueItem> values;

  ProductOptionGroup({
    required this.id,
    required this.title,
    required this.type,
    required this.isRequired,
    required this.minSelect,
    required this.maxSelect,
    this.sortOrder = 0,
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

  int get _availableCount => values.where((value) => value.isAvailable).length;

  /// `type: multiple` means the group has several values. How many can be
  /// selected at once comes from `max_select` (`1` is a single choice).
  int get effectiveMax {
    final availableCount = _availableCount;
    if (availableCount == 0) return 0;
    if (maxSelect > 0) {
      return maxSelect > availableCount ? availableCount : maxSelect;
    }
    final kind = type.trim().toLowerCase();
    final unlimited =
        kind.contains('multi') || kind == 'checkbox' || kind == 'checkboxes';
    return unlimited ? availableCount : 1;
  }

  /// Checkbox-style group: more than one value may be selected.
  bool get allowsMultiple => effectiveMax > 1;

  /// Lower bound that must be met before the product can be added.
  int get effectiveMin {
    final max = effectiveMax;
    if (max == 0) return 0;
    var min = minSelect;
    if (isRequired && min < 1) min = 1;
    if (min < 0) min = 0;
    if (min > max) min = max;
    return min;
  }

  String get selectionHint {
    final min = effectiveMin;
    final max = effectiveMax;
    if (max <= 1) {
      return min > 0 ? 'اختر خياراً واحداً' : 'يمكنك اختيار خيار واحد';
    }
    if (min > 0) return 'اختر من $min إلى $max';
    return 'يمكنك اختيار حتى $max';
  }

  factory ProductOptionGroup.fromJson(Map<String, dynamic> json) {
    final rawValues = json['values'] ?? json['option_values'];
    return ProductOptionGroup(
      id: json['id']?.toString() ?? '',
      title: (json['title'] ?? json['name'] ?? '').toString(),
      type: (json['type'] ?? json['selection_type'] ?? '').toString(),
      isRequired: _asBool(
        json['is_required'] ?? json['required'] ?? json['isRequired'],
      ),
      minSelect: _asInt(json['min_select'] ?? json['min']),
      maxSelect: _asInt(json['max_select'] ?? json['max']),
      sortOrder: _asInt(json['sort_order']),
      values: rawValues is List
          ? (rawValues
              .whereType<Map>()
              .map((val) => OptionValueItem.fromJson(
                    Map<String, dynamic>.from(val),
                  ))
              .toList()
            ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)))
          : [],
    );
  }
}

bool _asBool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  final text = value?.toString().trim().toLowerCase();
  return text == '1' || text == 'true' || text == 'yes';
}

int _asInt(dynamic value) {
  if (value is int) return value;
  return int.tryParse(value?.toString() ?? '') ?? 0;
}