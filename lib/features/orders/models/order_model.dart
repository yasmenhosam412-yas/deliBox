import 'order_status.dart';

/// A customer order. Parsing is deliberately tolerant because the backend
/// payload shape can vary (`store` vs `store_name`, `total` vs `total_price`...).
class OrderModel {
  final int id;
  final String? number;
  final OrderStatus status;
  final String? storeName;
  final num? total;
  final int itemsCount;
  final DateTime? createdAt;

  const OrderModel({
    required this.id,
    required this.status,
    this.number,
    this.storeName,
    this.total,
    this.itemsCount = 0,
    this.createdAt,
  });

  String get displayNumber => (number != null && number!.isNotEmpty) ? number! : '$id';

  OrderModel copyWith({OrderStatus? status}) => OrderModel(
        id: id,
        number: number,
        status: status ?? this.status,
        storeName: storeName,
        total: total,
        itemsCount: itemsCount,
        createdAt: createdAt,
      );

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final store = json['store'];
    final items = json['items'] ?? json['order_items'];

    return OrderModel(
      id: _toInt(json['id']) ?? 0,
      number: (json['order_number'] ?? json['number'] ?? json['code'])?.toString(),
      status: OrderStatus.parse(json['status']),
      storeName: store is Map
          ? (store['name'] ?? store['title'])?.toString()
          : (json['store_name'] ?? json['store'])?.toString(),
      total: _toNum(json['total'] ?? json['total_price'] ?? json['grand_total']),
      itemsCount: json['items_count'] is num
          ? (json['items_count'] as num).toInt()
          : (items is List ? items.length : 0),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
    );
  }

  static int? _toInt(dynamic v) {
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v?.toString() ?? '');
  }

  static num? _toNum(dynamic v) {
    if (v is num) return v;
    return num.tryParse(v?.toString() ?? '');
  }

  /// Extracts a list of orders from `[...]`, `{data: [...]}` or
  /// `{data: {data: [...]}}` (paginated) responses.
  static List<OrderModel> listFromResponse(dynamic response) {
    dynamic data = response;
    for (var i = 0; i < 3 && data is Map; i++) {
      data = data['data'] ?? data['orders'] ?? data;
      if (data is List) break;
    }
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  /// Extracts a single order from `{...}` or `{data: {...}}`.
  static OrderModel? fromResponse(dynamic response) {
    dynamic data = response;
    if (data is Map && data['data'] is Map) data = data['data'];
    if (data is Map && data['order'] is Map) data = data['order'];
    if (data is! Map) return null;
    return OrderModel.fromJson(Map<String, dynamic>.from(data));
  }
}
